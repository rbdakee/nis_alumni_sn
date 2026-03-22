from typing import Optional

from fastapi import APIRouter, Depends, HTTPException, Query, status
from sqlalchemy.orm import Session

from app.database import get_db
from app.models.contact_request import ContactRequest, ContactStatus
from app.models.user import User
from app.schemas.contact_request import (
    ContactRequestCreate,
    ContactRequestUpdate,
    ContactRequestResponse,
    ContactRequestListResponse,
)
from app.utils.deps import get_current_active_user

router = APIRouter()


def _cr_to_response(cr: ContactRequest) -> ContactRequestResponse:
    return ContactRequestResponse.model_validate(cr)


@router.post("", response_model=ContactRequestResponse, status_code=status.HTTP_201_CREATED)
def create_contact_request(
    data: ContactRequestCreate,
    db: Session = Depends(get_db),
    current_user: User = Depends(get_current_active_user),
):
    cr = ContactRequest(
        from_user_id=current_user.id,
        to_user_id=data.to_user_id,
        to_school_id=data.to_school_id,
        category=data.category,
        subject=data.subject,
        message=data.message,
        status=ContactStatus.pending,
    )
    db.add(cr)
    db.commit()
    db.refresh(cr)
    return _cr_to_response(cr)


@router.get("/inbox", response_model=ContactRequestListResponse)
def get_inbox(
    skip: int = Query(0, ge=0),
    limit: int = Query(20, ge=1, le=100),
    db: Session = Depends(get_db),
    current_user: User = Depends(get_current_active_user),
):
    query = db.query(ContactRequest).filter(ContactRequest.to_user_id == current_user.id)
    total = query.count()
    items = query.order_by(ContactRequest.created_at.desc()).offset(skip).limit(limit).all()
    return ContactRequestListResponse(
        items=[_cr_to_response(cr) for cr in items],
        total=total,
        offset=skip,
        limit=limit,
    )


@router.get("/sent", response_model=ContactRequestListResponse)
def get_sent(
    skip: int = Query(0, ge=0),
    limit: int = Query(20, ge=1, le=100),
    db: Session = Depends(get_db),
    current_user: User = Depends(get_current_active_user),
):
    query = db.query(ContactRequest).filter(ContactRequest.from_user_id == current_user.id)
    total = query.count()
    items = query.order_by(ContactRequest.created_at.desc()).offset(skip).limit(limit).all()
    return ContactRequestListResponse(
        items=[_cr_to_response(cr) for cr in items],
        total=total,
        offset=skip,
        limit=limit,
    )


@router.patch("/{id}", response_model=ContactRequestResponse)
def update_contact_request(
    id: int,
    data: ContactRequestUpdate,
    db: Session = Depends(get_db),
    current_user: User = Depends(get_current_active_user),
):
    cr = db.query(ContactRequest).filter(ContactRequest.id == id).first()
    if not cr:
        raise HTTPException(status_code=404, detail="Contact request not found")
    if cr.to_user_id != current_user.id:
        raise HTTPException(status_code=403, detail="Only the recipient can update this request")
    cr.status = data.status
    db.commit()
    db.refresh(cr)
    return _cr_to_response(cr)
