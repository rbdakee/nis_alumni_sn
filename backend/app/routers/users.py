from typing import Optional, List

from fastapi import APIRouter, Depends, HTTPException, Query, status
from sqlalchemy.orm import Session, joinedload

from app.database import get_db
from app.models.user import User
from app.models.education import Education
from app.models.work_experience import WorkExperience
from app.schemas.user import UserResponse, UserUpdate, UserBrief
from app.utils.deps import get_current_active_user

router = APIRouter()


@router.get("/me", response_model=UserResponse)
def get_me(current_user: User = Depends(get_current_active_user)):
    return current_user


@router.patch("/me", response_model=UserResponse)
def update_me(
    data: UserUpdate,
    db: Session = Depends(get_db),
    current_user: User = Depends(get_current_active_user),
):
    update_data = data.model_dump(exclude_unset=True)
    for field, value in update_data.items():
        setattr(current_user, field, value)
    db.commit()
    db.refresh(current_user)
    return current_user


@router.get("/search", response_model=List[UserBrief])
def search_users(
    q: Optional[str] = Query(None, description="Search by name"),
    graduation_year: Optional[int] = None,
    current_city: Optional[str] = None,
    current_country: Optional[str] = None,
    university: Optional[str] = None,
    company: Optional[str] = None,
    skip: int = 0,
    limit: int = Query(20, le=100),
    db: Session = Depends(get_db),
    current_user: User = Depends(get_current_active_user),
):
    query = db.query(User).filter(User.is_active == True)

    if q:
        search = f"%{q}%"
        query = query.filter(
            (User.first_name.ilike(search)) | (User.last_name.ilike(search))
        )
    if graduation_year:
        query = query.filter(User.graduation_year == graduation_year)
    if current_city:
        query = query.filter(User.current_city.ilike(f"%{current_city}%"))
    if current_country:
        query = query.filter(User.current_country.ilike(f"%{current_country}%"))
    if university:
        query = query.join(User.educations).filter(
            Education.university.ilike(f"%{university}%")
        )
    if company:
        query = query.join(User.work_experiences).filter(
            WorkExperience.company.ilike(f"%{company}%")
        )

    query = query.distinct()
    users = query.offset(skip).limit(limit).all()
    return users


@router.get("/{user_id}", response_model=UserResponse)
def get_user(
    user_id: int,
    db: Session = Depends(get_db),
    current_user: User = Depends(get_current_active_user),
):
    user = (
        db.query(User)
        .options(joinedload(User.educations), joinedload(User.work_experiences))
        .filter(User.id == user_id, User.is_active == True)
        .first()
    )
    if not user:
        raise HTTPException(status_code=status.HTTP_404_NOT_FOUND, detail="User not found")
    return user
