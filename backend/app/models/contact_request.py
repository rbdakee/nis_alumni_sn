import enum
from datetime import datetime

from sqlalchemy import Column, Integer, String, Text, DateTime, Enum, ForeignKey
from sqlalchemy.orm import relationship

from app.database import Base


class ContactCategory(str, enum.Enum):
    career = "career"
    project = "project"
    mentoring = "mentoring"
    school = "school"
    investment = "investment"
    other = "other"


class ContactStatus(str, enum.Enum):
    pending = "pending"
    accepted = "accepted"
    declined = "declined"


class ContactRequest(Base):
    __tablename__ = "contact_requests"

    id = Column(Integer, primary_key=True, autoincrement=True)
    from_user_id = Column(Integer, ForeignKey("users.id"), nullable=False)
    to_user_id = Column(Integer, ForeignKey("users.id"), nullable=True)
    to_school_id = Column(Integer, ForeignKey("schools.id"), nullable=True)
    category = Column(Enum(ContactCategory, native_enum=False), nullable=False)
    subject = Column(String(255), nullable=False)
    message = Column(Text, nullable=False)
    status = Column(Enum(ContactStatus, native_enum=False), nullable=False, default=ContactStatus.pending)
    created_at = Column(DateTime, nullable=False, default=datetime.utcnow)

    sender = relationship("User", foreign_keys=[from_user_id], lazy="joined")
    recipient = relationship("User", foreign_keys=[to_user_id], lazy="joined")
