from fastapi import APIRouter, Depends, HTTPException, status
from sqlalchemy.orm import Session

from app.database import get_db
from app.models.education import Education
from app.models.user import User
from app.schemas.education import EducationCreate, EducationUpdate, EducationResponse
from app.utils.deps import get_current_active_user

router = APIRouter()


@router.post("", response_model=EducationResponse, status_code=status.HTTP_201_CREATED)
def create_education(
    data: EducationCreate,
    db: Session = Depends(get_db),
    current_user: User = Depends(get_current_active_user),
):
    education = Education(user_id=current_user.id, **data.model_dump())
    db.add(education)
    db.commit()
    db.refresh(education)
    return education


@router.patch("/{education_id}", response_model=EducationResponse)
def update_education(
    education_id: int,
    data: EducationUpdate,
    db: Session = Depends(get_db),
    current_user: User = Depends(get_current_active_user),
):
    education = db.query(Education).filter(
        Education.id == education_id, Education.user_id == current_user.id
    ).first()
    if not education:
        raise HTTPException(status_code=status.HTTP_404_NOT_FOUND, detail="Education not found")
    for field, value in data.model_dump(exclude_unset=True).items():
        setattr(education, field, value)
    db.commit()
    db.refresh(education)
    return education


@router.delete("/{education_id}", status_code=status.HTTP_204_NO_CONTENT)
def delete_education(
    education_id: int,
    db: Session = Depends(get_db),
    current_user: User = Depends(get_current_active_user),
):
    education = db.query(Education).filter(
        Education.id == education_id, Education.user_id == current_user.id
    ).first()
    if not education:
        raise HTTPException(status_code=status.HTTP_404_NOT_FOUND, detail="Education not found")
    db.delete(education)
    db.commit()
