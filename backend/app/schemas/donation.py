from typing import Optional, List
from datetime import datetime

from pydantic import BaseModel

from app.models.donation import CampaignType, CampaignStatus, DonationStatus
from app.schemas.user import UserBrief


# --- Campaign ---

class CampaignBase(BaseModel):
    type: CampaignType
    title: str
    description: str
    goal_amount: int
    school_id: Optional[int] = None
    kaspi_qr_url: Optional[str] = None
    bank_requisites: Optional[str] = None


class CampaignCreate(CampaignBase):
    pass


class CampaignResponse(CampaignBase):
    id: int
    author_id: Optional[int] = None
    collected_amount: int
    status: CampaignStatus
    created_at: datetime
    author: Optional[UserBrief] = None

    class Config:
        from_attributes = True


class CampaignListResponse(BaseModel):
    items: List[CampaignResponse]
    total: int
    offset: int
    limit: int


# --- Donation ---

class DonationBase(BaseModel):
    campaign_id: int
    amount: int
    receipt_url: Optional[str] = None


class DonationCreate(DonationBase):
    pass


class DonationResponse(DonationBase):
    id: int
    user_id: int
    status: DonationStatus
    created_at: datetime
    donor: Optional[UserBrief] = None

    class Config:
        from_attributes = True


class DonationListResponse(BaseModel):
    items: List[DonationResponse]
    total: int
    offset: int
    limit: int


# --- Donation Report ---

class DonationReportBase(BaseModel):
    campaign_id: int
    title: str
    amount: int
    description: Optional[str] = None
    receipt_url: Optional[str] = None


class DonationReportCreate(DonationReportBase):
    pass


class DonationReportResponse(DonationReportBase):
    id: int
    created_at: datetime

    class Config:
        from_attributes = True


class DonationReportListResponse(BaseModel):
    items: List[DonationReportResponse]
