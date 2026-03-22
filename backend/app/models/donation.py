import enum
from datetime import datetime

from sqlalchemy import Column, Integer, String, Text, DateTime, Enum, ForeignKey
from sqlalchemy.orm import relationship

from app.database import Base


class CampaignType(str, enum.Enum):
    school = "school"
    startup = "startup"
    project = "project"


class CampaignStatus(str, enum.Enum):
    pending = "pending"
    active = "active"
    completed = "completed"
    rejected = "rejected"


class DonationStatus(str, enum.Enum):
    pending = "pending"
    confirmed = "confirmed"
    rejected = "rejected"


class DonationCampaign(Base):
    __tablename__ = "donation_campaigns"

    id = Column(Integer, primary_key=True, autoincrement=True)
    type = Column(Enum(CampaignType, native_enum=False), nullable=False)
    author_id = Column(Integer, ForeignKey("users.id"), nullable=True)
    school_id = Column(Integer, ForeignKey("schools.id"), nullable=True)
    title = Column(String(255), nullable=False)
    description = Column(Text, nullable=False)
    goal_amount = Column(Integer, nullable=False)
    collected_amount = Column(Integer, nullable=False, default=0)
    kaspi_qr_url = Column(String(500), nullable=True)
    bank_requisites = Column(Text, nullable=True)
    status = Column(Enum(CampaignStatus, native_enum=False), nullable=False, default=CampaignStatus.pending)
    created_at = Column(DateTime, nullable=False, default=datetime.utcnow)

    author = relationship("User", foreign_keys=[author_id], lazy="joined")
    reports = relationship("DonationReport", back_populates="campaign", lazy="select")
    donations = relationship("Donation", back_populates="campaign", lazy="select")


class Donation(Base):
    __tablename__ = "donations"

    id = Column(Integer, primary_key=True, autoincrement=True)
    user_id = Column(Integer, ForeignKey("users.id"), nullable=False)
    campaign_id = Column(Integer, ForeignKey("donation_campaigns.id"), nullable=False)
    amount = Column(Integer, nullable=False)
    receipt_url = Column(String(500), nullable=True)
    status = Column(Enum(DonationStatus, native_enum=False), nullable=False, default=DonationStatus.pending)
    created_at = Column(DateTime, nullable=False, default=datetime.utcnow)

    donor = relationship("User", foreign_keys=[user_id], lazy="joined")
    campaign = relationship("DonationCampaign", back_populates="donations", lazy="select")


class DonationReport(Base):
    __tablename__ = "donation_reports"

    id = Column(Integer, primary_key=True, autoincrement=True)
    campaign_id = Column(Integer, ForeignKey("donation_campaigns.id"), nullable=False)
    title = Column(String(255), nullable=False)
    amount = Column(Integer, nullable=False)
    description = Column(Text, nullable=True)
    receipt_url = Column(String(500), nullable=True)
    created_at = Column(DateTime, nullable=False, default=datetime.utcnow)

    campaign = relationship("DonationCampaign", back_populates="reports", lazy="select")
