from typing import Optional, List
from datetime import datetime

from pydantic import BaseModel

from app.models.contact_request import ContactCategory, ContactStatus
from app.schemas.user import UserBrief


class ContactRequestBase(BaseModel):
    to_user_id: Optional[int] = None
    to_school_id: Optional[int] = None
    category: ContactCategory
    subject: str
    message: str


class ContactRequestCreate(ContactRequestBase):
    pass


class ContactRequestUpdate(BaseModel):
    status: ContactStatus


class ContactRequestResponse(ContactRequestBase):
    id: int
    from_user_id: int
    status: ContactStatus
    created_at: datetime
    sender: UserBrief
    recipient: Optional[UserBrief] = None

    class Config:
        from_attributes = True


class ContactRequestListResponse(BaseModel):
    items: List[ContactRequestResponse]
    total: int
    offset: int
    limit: int
