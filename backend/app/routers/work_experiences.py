from fastapi import APIRouter, Depends, HTTPException, status
from sqlalchemy.orm import Session

from app.database import get_db
from app.models.work_experience import WorkExperience
from app.models.user import User
from app.schemas.work_experience import WorkExperienceCreate, WorkExperienceUpdate, WorkExperienceResponse
from app.utils.deps import get_current_active_user

router = APIRouter()


@router.post("", response_model=WorkExperienceResponse, status_code=status.HTTP_201_CREATED)
def create_work_experience(
    data: WorkExperienceCreate,
    db: Session = Depends(get_db),
    current_user: User = Depends(get_current_active_user),
):
    work_exp = WorkExperience(user_id=current_user.id, **data.model_dump())
    db.add(work_exp)
    db.commit()
    db.refresh(work_exp)
    return work_exp


@router.patch("/{work_experience_id}", response_model=WorkExperienceResponse)
def update_work_experience(
    work_experience_id: int,
    data: WorkExperienceUpdate,
    db: Session = Depends(get_db),
    current_user: User = Depends(get_current_active_user),
):
    work_exp = db.query(WorkExperience).filter(
        WorkExperience.id == work_experience_id, WorkExperience.user_id == current_user.id
    ).first()
    if not work_exp:
        raise HTTPException(status_code=status.HTTP_404_NOT_FOUND, detail="Work experience not found")
    for field, value in data.model_dump(exclude_unset=True).items():
        setattr(work_exp, field, value)
    db.commit()
    db.refresh(work_exp)
    return work_exp


@router.delete("/{work_experience_id}", status_code=status.HTTP_204_NO_CONTENT)
def delete_work_experience(
    work_experience_id: int,
    db: Session = Depends(get_db),
    current_user: User = Depends(get_current_active_user),
):
    work_exp = db.query(WorkExperience).filter(
        WorkExperience.id == work_experience_id, WorkExperience.user_id == current_user.id
    ).first()
    if not work_exp:
        raise HTTPException(status_code=status.HTTP_404_NOT_FOUND, detail="Work experience not found")
    db.delete(work_exp)
    db.commit()
