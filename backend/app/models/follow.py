from datetime import datetime

from sqlalchemy import Column, Integer, DateTime, ForeignKey

from app.database import Base


class Follow(Base):
    __tablename__ = "follows"

    follower_id = Column(Integer, ForeignKey("users.id"), primary_key=True)
    following_id = Column(Integer, ForeignKey("users.id"), primary_key=True)
    created_at = Column(DateTime, nullable=False, default=datetime.utcnow)
