from typing import Optional, List
from datetime import datetime

from pydantic import BaseModel

from app.models.post import PostScope
from app.schemas.user import UserBrief


class PostBase(BaseModel):
    content: str
    image_url: Optional[str] = None
    scope: PostScope


class PostCreate(PostBase):
    pass


class PostResponse(PostBase):
    id: int
    user_id: int
    created_at: datetime
    author: UserBrief

    class Config:
        from_attributes = True


class PostListResponse(BaseModel):
    items: List[PostResponse]
    next_cursor: Optional[int] = None
