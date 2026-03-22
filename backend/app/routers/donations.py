from typing import Optional

from fastapi import APIRouter, Depends, HTTPException, Query, status
from sqlalchemy import func
from sqlalchemy.orm import Session, joinedload

from app.database import get_db
from app.models.donation import (
    DonationCampaign,
    CampaignType,
    CampaignStatus,
    Donation,
    DonationStatus,
    DonationReport,
)
from app.models.user import User
from app.schemas.donation import (
    CampaignCreate,
    CampaignResponse,
    CampaignListResponse,
    DonationCreate,
    DonationResponse,
    DonationListResponse,
    DonationReportResponse,
    DonationReportListResponse,
)
from app.utils.deps import get_current_active_user

router = APIRouter()


@router.get("/campaigns", response_model=CampaignListResponse)
def list_campaigns(
    type: Optional[CampaignType] = Query(None),
    skip: int = Query(0, ge=0),
    limit: int = Query(20, ge=1, le=100),
    db: Session = Depends(get_db),
    current_user: User = Depends(get_current_active_user),
):
    query = (
        db.query(DonationCampaign)
        .options(joinedload(DonationCampaign.author))
        .filter(DonationCampaign.status == CampaignStatus.active)
    )
    if type is not None:
        query = query.filter(DonationCampaign.type == type)
    total = query.count()
    items = query.order_by(DonationCampaign.created_at.desc()).offset(skip).limit(limit).all()
    return CampaignListResponse(
        items=[CampaignResponse.model_validate(c) for c in items],
        total=total,
        offset=skip,
        limit=limit,
    )


@router.post("/campaigns", response_model=CampaignResponse, status_code=status.HTTP_201_CREATED)
def create_campaign(
    data: CampaignCreate,
    db: Session = Depends(get_db),
    current_user: User = Depends(get_current_active_user),
):
    campaign_status = CampaignStatus.active if data.type == CampaignType.school else CampaignStatus.pending
    campaign = DonationCampaign(
        type=data.type,
        author_id=current_user.id,
        school_id=data.school_id,
        title=data.title,
        description=data.description,
        goal_amount=data.goal_amount,
        collected_amount=0,
        kaspi_qr_url=data.kaspi_qr_url,
        bank_requisites=data.bank_requisites,
        status=campaign_status,
    )
    db.add(campaign)
    db.commit()
    db.refresh(campaign)
    return CampaignResponse.model_validate(campaign)


@router.get("/campaigns/{id}", response_model=CampaignResponse)
def get_campaign(
    id: int,
    db: Session = Depends(get_db),
    current_user: User = Depends(get_current_active_user),
):
    campaign = (
        db.query(DonationCampaign)
        .options(joinedload(DonationCampaign.author))
        .filter(DonationCampaign.id == id)
        .first()
    )
    if not campaign:
        raise HTTPException(status_code=404, detail="Campaign not found")
    return CampaignResponse.model_validate(campaign)


@router.get("/campaigns/{id}/stats")
def get_campaign_stats(
    id: int,
    db: Session = Depends(get_db),
    current_user: User = Depends(get_current_active_user),
):
    campaign = db.query(DonationCampaign).filter(DonationCampaign.id == id).first()
    if not campaign:
        raise HTTPException(status_code=404, detail="Campaign not found")

    stats = (
        db.query(
            func.coalesce(func.sum(Donation.amount), 0).label("total_donated"),
            func.count(Donation.id).label("donor_count"),
        )
        .filter(Donation.campaign_id == id, Donation.status == DonationStatus.confirmed)
        .first()
    )

    reports = db.query(DonationReport).filter(DonationReport.campaign_id == id).all()

    return {
        "campaign_id": id,
        "total_donated": stats.total_donated,
        "donor_count": stats.donor_count,
        "reports": [DonationReportResponse.model_validate(r) for r in reports],
    }


@router.post("", response_model=DonationResponse, status_code=status.HTTP_201_CREATED)
def create_donation(
    data: DonationCreate,
    db: Session = Depends(get_db),
    current_user: User = Depends(get_current_active_user),
):
    campaign = db.query(DonationCampaign).filter(DonationCampaign.id == data.campaign_id).first()
    if not campaign:
        raise HTTPException(status_code=404, detail="Campaign not found")

    donation = Donation(
        user_id=current_user.id,
        campaign_id=data.campaign_id,
        amount=data.amount,
        receipt_url=data.receipt_url,
        status=DonationStatus.pending,
    )
    db.add(donation)
    db.commit()
    db.refresh(donation)
    return DonationResponse.model_validate(donation)


@router.get("/my", response_model=DonationListResponse)
def get_my_donations(
    skip: int = Query(0, ge=0),
    limit: int = Query(20, ge=1, le=100),
    db: Session = Depends(get_db),
    current_user: User = Depends(get_current_active_user),
):
    query = (
        db.query(Donation)
        .options(joinedload(Donation.donor))
        .filter(Donation.user_id == current_user.id)
    )
    total = query.count()
    items = query.order_by(Donation.created_at.desc()).offset(skip).limit(limit).all()
    return DonationListResponse(
        items=[DonationResponse.model_validate(d) for d in items],
        total=total,
        offset=skip,
        limit=limit,
    )
