import enum

from sqlalchemy import Column, Integer, String, Boolean, Enum, ForeignKey
from sqlalchemy.orm import relationship

from app.database import Base


class DegreeType(str, enum.Enum):
    bachelor = "bachelor"
    master = "master"
    phd = "phd"
    other = "other"


class Education(Base):
    __tablename__ = "educations"

    id = Column(Integer, primary_key=True, autoincrement=True)
    user_id = Column(Integer, ForeignKey("users.id"), nullable=False)
    degree = Column(Enum(DegreeType, native_enum=False), nullable=False)
    university = Column(String(255), nullable=False)
    major = Column(String(255), nullable=True)
    country = Column(String(100), nullable=True)
    start_year = Column(Integer, nullable=True)
    end_year = Column(Integer, nullable=True)
    is_current = Column(Boolean, nullable=False, default=False)

    user = relationship("User", back_populates="educations")
