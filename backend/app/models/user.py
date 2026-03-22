import enum
from datetime import datetime

from sqlalchemy import (
    Column, Integer, String, Boolean, Text, DateTime, Enum, ForeignKey,
)
from sqlalchemy.orm import relationship

from app.database import Base


class UserRole(str, enum.Enum):
    alumni = "alumni"
    admin = "admin"


class User(Base):
    __tablename__ = "users"

    id = Column(Integer, primary_key=True, autoincrement=True)
    iin = Column(String(12), unique=True, nullable=False, index=True)
    password_hash = Column(String(255), nullable=False)
    must_change_password = Column(Boolean, nullable=False, default=True)
    first_name = Column(String(100), nullable=False)
    last_name = Column(String(100), nullable=False)
    middle_name = Column(String(100), nullable=True)
    graduation_year = Column(Integer, nullable=False)
    class_letter = Column(String(5), nullable=True)
    school_id = Column(Integer, ForeignKey("schools.id"), nullable=True)
    email = Column(String(255), nullable=True)
    phone = Column(String(20), nullable=True)
    whatsapp = Column(String(20), nullable=True)
    avatar_url = Column(String(500), nullable=True)
    current_city = Column(String(100), nullable=True)
    current_country = Column(String(100), nullable=True)
    bio = Column(Text, nullable=True)
    salary_range_min = Column(Integer, nullable=True)
    salary_range_max = Column(Integer, nullable=True)
    linkedin_url = Column(String(500), nullable=True)
    telegram = Column(String(100), nullable=True)
    instagram = Column(String(100), nullable=True)
    qr_token = Column(String(255), nullable=True)
    qr_expires_at = Column(DateTime, nullable=True)
    role = Column(Enum(UserRole, native_enum=False), nullable=False, default=UserRole.alumni)
    is_active = Column(Boolean, nullable=False, default=True)
    created_at = Column(DateTime, nullable=False, default=datetime.utcnow)
    updated_at = Column(
        DateTime, nullable=False, default=datetime.utcnow, onupdate=datetime.utcnow
    )

    educations = relationship("Education", back_populates="user", cascade="all, delete-orphan")
    work_experiences = relationship("WorkExperience", back_populates="user", cascade="all, delete-orphan")
    posts = relationship("Post", back_populates="user", cascade="all, delete-orphan")
