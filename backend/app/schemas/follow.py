from typing import List, Optional
from datetime import datetime

from pydantic import BaseModel

from app.schemas.user import UserBrief


class FollowStatus(BaseModel):
    is_following: bool


class FollowUserResponse(BaseModel):
    user: UserBrief
    followed_at: datetime

    class Config:
        from_attributes = True


class FollowListResponse(BaseModel):
    items: List[FollowUserResponse]
    total: int
