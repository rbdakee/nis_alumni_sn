from typing import Optional, List
from pydantic import BaseModel, EmailStr

from app.models.user import UserRole
from app.models.donation import CampaignStatus, DonationStatus


class AdminUserUpdate(BaseModel):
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
    is_active: Optional[bool] = None
    role: Optional[UserRole] = None
    graduation_year: Optional[int] = None
    school_id: Optional[int] = None


class CampaignAdminUpdate(BaseModel):
    status: Optional[CampaignStatus] = None
    title: Optional[str] = None
    description: Optional[str] = None
    goal_amount: Optional[int] = None


class DonationAdminUpdate(BaseModel):
    status: Optional[DonationStatus] = None


class DashboardStats(BaseModel):
    total_users: int
    active_users: int
    total_posts: int
    total_donations_amount: int
    total_campaigns: int
    active_campaigns: int
    contacts_pending: int


class CredentialEntry(BaseModel):
    iin: str
    password: str
    first_name: str
    last_name: str


class ImportResult(BaseModel):
    created: int
    skipped: int
    errors: List[str]
    credentials: List[CredentialEntry]
