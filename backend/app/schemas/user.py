from typing import Optional, List
from datetime import datetime

from pydantic import BaseModel, EmailStr

from app.models.user import UserRole
from app.schemas.education import EducationResponse
from app.schemas.work_experience import WorkExperienceResponse


class UserBase(BaseModel):
    first_name: str
    last_name: str
    middle_name: Optional[str] = None
    graduation_year: int
    class_letter: Optional[str] = None
    school_id: Optional[int] = None
    email: Optional[EmailStr] = None
    phone: Optional[str] = None
    whatsapp: Optional[str] = None
    current_city: Optional[str] = None
    current_country: Optional[str] = None
    bio: Optional[str] = None
    salary_range_min: Optional[int] = None
    salary_range_max: Optional[int] = None
    linkedin_url: Optional[str] = None
    telegram: Optional[str] = None
    instagram: Optional[str] = None


class UserCreate(BaseModel):
    iin: str
    password: str
    first_name: str
    last_name: str
    graduation_year: int
    role: UserRole = UserRole.alumni


class UserUpdate(BaseModel):
    first_name: Optional[str] = None
    last_name: Optional[str] = None
    middle_name: Optional[str] = None
    class_letter: Optional[str] = None
    email: Optional[EmailStr] = None
    phone: Optional[str] = None
    whatsapp: Optional[str] = None
    avatar_url: Optional[str] = None
    current_city: Optional[str] = None
    current_country: Optional[str] = None
    bio: Optional[str] = None
    salary_range_min: Optional[int] = None
    salary_range_max: Optional[int] = None
    linkedin_url: Optional[str] = None
    telegram: Optional[str] = None
    instagram: Optional[str] = None


class UserResponse(UserBase):
    id: int
    iin: str
    avatar_url: Optional[str] = None
    role: UserRole
    is_active: bool
    must_change_password: bool
    created_at: datetime
    updated_at: datetime
    educations: List[EducationResponse] = []
    work_experiences: List[WorkExperienceResponse] = []

    class Config:
        from_attributes = True


class UserBrief(BaseModel):
    id: int
    first_name: str
    last_name: str
    graduation_year: int
    avatar_url: Optional[str] = None
    current_city: Optional[str] = None
    current_country: Optional[str] = None

    class Config:
        from_attributes = True
