import csv
import io
import string
import random
from typing import Optional, List

from fastapi import APIRouter, Depends, HTTPException, Query, UploadFile, File, status
from sqlalchemy import func
from sqlalchemy.orm import Session, joinedload

from app.database import get_db
from app.models.user import User, UserRole
from app.models.post import Post
from app.models.contact_request import ContactRequest, ContactStatus
from app.models.donation import (
    DonationCampaign, Donation, DonationReport,
    DonationStatus, CampaignStatus,
)
from app.schemas.user import UserResponse, UserCreate, UserBrief
from app.schemas.donation import (
    CampaignResponse, DonationResponse, DonationReportCreate, DonationReportResponse,
)
from app.schemas.post import PostResponse
from app.schemas.contact_request import ContactRequestResponse
from app.schemas.admin import (
    AdminUserUpdate, CampaignAdminUpdate, DonationAdminUpdate,
    DashboardStats, ImportResult, CredentialEntry,
)
from app.utils.deps import get_admin_user
from app.utils.security import hash_password

router = APIRouter()


def _generate_password(length: int = 8) -> str:
    chars = string.ascii_letters + string.digits
    return "".join(random.SystemRandom().choice(chars) for _ in range(length))


# ─── Dashboard ───────────────────────────────────────────────────────────────

@router.get("/stats", response_model=DashboardStats)
def get_stats(
    db: Session = Depends(get_db),
    admin: User = Depends(get_admin_user),
):
    total_users = db.query(func.count(User.id)).scalar()
    active_users = db.query(func.count(User.id)).filter(User.is_active == True).scalar()
    total_posts = db.query(func.count(Post.id)).scalar()
    total_donations_amount = (
        db.query(func.coalesce(func.sum(Donation.amount), 0))
        .filter(Donation.status == DonationStatus.confirmed)
        .scalar()
    )
    total_campaigns = db.query(func.count(DonationCampaign.id)).scalar()
    active_campaigns = (
        db.query(func.count(DonationCampaign.id))
        .filter(DonationCampaign.status == CampaignStatus.active)
        .scalar()
    )
    contacts_pending = (
        db.query(func.count(ContactRequest.id))
        .filter(ContactRequest.status == ContactStatus.pending)
        .scalar()
    )
    return DashboardStats(
        total_users=total_users,
        active_users=active_users,
        total_posts=total_posts,
        total_donations_amount=total_donations_amount,
        total_campaigns=total_campaigns,
        active_campaigns=active_campaigns,
        contacts_pending=contacts_pending,
    )


# ─── Users ───────────────────────────────────────────────────────────────────

@router.get("/users", response_model=dict)
def list_users(
    q: Optional[str] = Query(None),
    graduation_year: Optional[int] = None,
    is_active: Optional[bool] = None,
    skip: int = 0,
    limit: int = Query(20, le=100),
    db: Session = Depends(get_db),
    admin: User = Depends(get_admin_user),
):
    query = db.query(User)

    if q:
        search = f"%{q}%"
        query = query.filter(
            (User.first_name.ilike(search))
            | (User.last_name.ilike(search))
            | (User.iin.ilike(search))
        )
    if graduation_year is not None:
        query = query.filter(User.graduation_year == graduation_year)
    if is_active is not None:
        query = query.filter(User.is_active == is_active)

    total = query.count()
    users = (
        query.options(joinedload(User.educations), joinedload(User.work_experiences))
        .offset(skip)
        .limit(limit)
        .all()
    )
    # deduplicate due to joinedload
    seen = set()
    unique = []
    for u in users:
        if u.id not in seen:
            seen.add(u.id)
            unique.append(u)

    return {
        "items": [UserResponse.model_validate(u) for u in unique],
        "total": total,
        "skip": skip,
        "limit": limit,
    }


@router.get("/users/{user_id}", response_model=UserResponse)
def get_user(
    user_id: int,
    db: Session = Depends(get_db),
    admin: User = Depends(get_admin_user),
):
    user = (
        db.query(User)
        .options(joinedload(User.educations), joinedload(User.work_experiences))
        .filter(User.id == user_id)
        .first()
    )
    if not user:
        raise HTTPException(status_code=status.HTTP_404_NOT_FOUND, detail="User not found")
    return user


@router.patch("/users/{user_id}", response_model=UserResponse)
def update_user(
    user_id: int,
    data: AdminUserUpdate,
    db: Session = Depends(get_db),
    admin: User = Depends(get_admin_user),
):
    user = db.query(User).filter(User.id == user_id).first()
    if not user:
        raise HTTPException(status_code=status.HTTP_404_NOT_FOUND, detail="User not found")

    update_data = data.model_dump(exclude_unset=True)
    for field, value in update_data.items():
        setattr(user, field, value)
    db.commit()
    db.refresh(user)
    return user


@router.delete("/users/{user_id}", response_model=UserResponse)
def deactivate_user(
    user_id: int,
    db: Session = Depends(get_db),
    admin: User = Depends(get_admin_user),
):
    user = db.query(User).filter(User.id == user_id).first()
    if not user:
        raise HTTPException(status_code=status.HTTP_404_NOT_FOUND, detail="User not found")
    user.is_active = False
    db.commit()
    db.refresh(user)
    return user


@router.post("/users", response_model=UserResponse, status_code=status.HTTP_201_CREATED)
def create_user(
    data: UserCreate,
    db: Session = Depends(get_db),
    admin: User = Depends(get_admin_user),
):
    existing = db.query(User).filter(User.iin == data.iin).first()
    if existing:
        raise HTTPException(status_code=status.HTTP_409_CONFLICT, detail="User with this IIN already exists")

    user = User(
        iin=data.iin,
        password_hash=hash_password(data.password),
        must_change_password=True,
        first_name=data.first_name,
        last_name=data.last_name,
        graduation_year=data.graduation_year,
        role=data.role,
        is_active=True,
    )
    db.add(user)
    db.commit()
    db.refresh(user)
    return user


# ─── CSV Import ──────────────────────────────────────────────────────────────

@router.post("/import-csv", response_model=ImportResult)
async def import_csv(
    file: UploadFile = File(...),
    db: Session = Depends(get_db),
    admin: User = Depends(get_admin_user),
):
    content = await file.read()
    try:
        text = content.decode("utf-8-sig")
    except UnicodeDecodeError:
        text = content.decode("latin-1")

    reader = csv.DictReader(io.StringIO(text))

    created = 0
    skipped = 0
    errors: List[str] = []
    credentials: List[CredentialEntry] = []

    for row_num, row in enumerate(reader, start=2):
        iin = (row.get("iin") or "").strip()
        first_name = (row.get("first_name") or "").strip()
        last_name = (row.get("last_name") or "").strip()
        grad_year_str = (row.get("graduation_year") or "").strip()

        if not iin or not first_name or not last_name or not grad_year_str:
            errors.append(f"Row {row_num}: missing required fields (iin, first_name, last_name, graduation_year)")
            continue

        if len(iin) != 12 or not iin.isdigit():
            errors.append(f"Row {row_num}: invalid IIN '{iin}'")
            continue

        try:
            grad_year = int(grad_year_str)
        except ValueError:
            errors.append(f"Row {row_num}: invalid graduation_year '{grad_year_str}'")
            continue

        existing = db.query(User).filter(User.iin == iin).first()
        if existing:
            skipped += 1
            continue

        password = _generate_password()
        user = User(
            iin=iin,
            password_hash=hash_password(password),
            must_change_password=True,
            first_name=first_name,
            last_name=last_name,
            graduation_year=grad_year,
            class_letter=(row.get("class_letter") or "").strip() or None,
            email=(row.get("email") or "").strip() or None,
            phone=(row.get("phone") or "").strip() or None,
            role=UserRole.alumni,
            is_active=True,
        )
        db.add(user)
        credentials.append(CredentialEntry(
            iin=iin,
            password=password,
            first_name=first_name,
            last_name=last_name,
        ))
        created += 1

    db.commit()

    return ImportResult(
        created=created,
        skipped=skipped,
        errors=errors,
        credentials=credentials,
    )


# ─── Posts moderation ────────────────────────────────────────────────────────

@router.get("/posts", response_model=dict)
def list_posts(
    skip: int = 0,
    limit: int = Query(20, le=100),
    db: Session = Depends(get_db),
    admin: User = Depends(get_admin_user),
):
    total = db.query(func.count(Post.id)).scalar()
    posts = (
        db.query(Post)
        .options(joinedload(Post.user))
        .order_by(Post.created_at.desc())
        .offset(skip)
        .limit(limit)
        .all()
    )
    def _post_resp(p: Post) -> PostResponse:
        return PostResponse(
            id=p.id, content=p.content, image_url=p.image_url,
            scope=p.scope, user_id=p.user_id, created_at=p.created_at,
            author=UserBrief.model_validate(p.user),
        )

    return {
        "items": [_post_resp(p) for p in posts],
        "total": total,
        "skip": skip,
        "limit": limit,
    }


@router.delete("/posts/{post_id}", status_code=status.HTTP_204_NO_CONTENT)
def delete_post(
    post_id: int,
    db: Session = Depends(get_db),
    admin: User = Depends(get_admin_user),
):
    post = db.query(Post).filter(Post.id == post_id).first()
    if not post:
        raise HTTPException(status_code=status.HTTP_404_NOT_FOUND, detail="Post not found")
    db.delete(post)
    db.commit()


# ─── Campaigns ───────────────────────────────────────────────────────────────

@router.get("/campaigns", response_model=dict)
def list_campaigns(
    skip: int = 0,
    limit: int = Query(20, le=100),
    db: Session = Depends(get_db),
    admin: User = Depends(get_admin_user),
):
    total = db.query(func.count(DonationCampaign.id)).scalar()
    campaigns = (
        db.query(DonationCampaign)
        .order_by(DonationCampaign.created_at.desc())
        .offset(skip)
        .limit(limit)
        .all()
    )
    return {
        "items": [CampaignResponse.model_validate(c) for c in campaigns],
        "total": total,
        "skip": skip,
        "limit": limit,
    }


@router.patch("/campaigns/{campaign_id}", response_model=CampaignResponse)
def update_campaign(
    campaign_id: int,
    data: CampaignAdminUpdate,
    db: Session = Depends(get_db),
    admin: User = Depends(get_admin_user),
):
    campaign = db.query(DonationCampaign).filter(DonationCampaign.id == campaign_id).first()
    if not campaign:
        raise HTTPException(status_code=status.HTTP_404_NOT_FOUND, detail="Campaign not found")

    update_data = data.model_dump(exclude_unset=True)
    for field, value in update_data.items():
        setattr(campaign, field, value)
    db.commit()
    db.refresh(campaign)
    return campaign


@router.post("/campaigns/{campaign_id}/reports", response_model=DonationReportResponse, status_code=status.HTTP_201_CREATED)
def add_campaign_report(
    campaign_id: int,
    data: DonationReportCreate,
    db: Session = Depends(get_db),
    admin: User = Depends(get_admin_user),
):
    campaign = db.query(DonationCampaign).filter(DonationCampaign.id == campaign_id).first()
    if not campaign:
        raise HTTPException(status_code=status.HTTP_404_NOT_FOUND, detail="Campaign not found")

    report = DonationReport(
        campaign_id=campaign_id,  # use path param, not body
        title=data.title,
        amount=data.amount,
        description=data.description,
        receipt_url=data.receipt_url,
    )
    db.add(report)
    db.commit()
    db.refresh(report)
    return report


# ─── Donations ───────────────────────────────────────────────────────────────

@router.get("/donations", response_model=dict)
def list_donations(
    skip: int = 0,
    limit: int = Query(20, le=100),
    db: Session = Depends(get_db),
    admin: User = Depends(get_admin_user),
):
    total = db.query(func.count(Donation.id)).scalar()
    donations = (
        db.query(Donation)
        .order_by(Donation.created_at.desc())
        .offset(skip)
        .limit(limit)
        .all()
    )
    return {
        "items": [DonationResponse.model_validate(d) for d in donations],
        "total": total,
        "skip": skip,
        "limit": limit,
    }


@router.patch("/donations/{donation_id}", response_model=DonationResponse)
def update_donation(
    donation_id: int,
    data: DonationAdminUpdate,
    db: Session = Depends(get_db),
    admin: User = Depends(get_admin_user),
):
    donation = db.query(Donation).filter(Donation.id == donation_id).first()
    if not donation:
        raise HTTPException(status_code=status.HTTP_404_NOT_FOUND, detail="Donation not found")

    update_data = data.model_dump(exclude_unset=True)
    for field, value in update_data.items():
        setattr(donation, field, value)
    db.commit()
    db.refresh(donation)
    return donation


# ─── Contacts ────────────────────────────────────────────────────────────────

@router.get("/contacts", response_model=dict)
def list_school_contacts(
    skip: int = 0,
    limit: int = Query(20, le=100),
    db: Session = Depends(get_db),
    admin: User = Depends(get_admin_user),
):
    query = db.query(ContactRequest).filter(ContactRequest.to_school_id.isnot(None))
    total = query.count()
    contacts = (
        query.order_by(ContactRequest.created_at.desc())
        .offset(skip)
        .limit(limit)
        .all()
    )
    return {
        "items": [ContactRequestResponse.model_validate(c) for c in contacts],
        "total": total,
        "skip": skip,
        "limit": limit,
    }
