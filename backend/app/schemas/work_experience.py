from typing import Optional
from datetime import date

from pydantic import BaseModel


class WorkExperienceBase(BaseModel):
    company: str
    job_title: str
    country: Optional[str] = None
    start_date: Optional[date] = None
    end_date: Optional[date] = None
    is_current: bool = False


class WorkExperienceCreate(WorkExperienceBase):
    pass


class WorkExperienceUpdate(BaseModel):
    company: Optional[str] = None
    job_title: Optional[str] = None
    country: Optional[str] = None
    start_date: Optional[date] = None
    end_date: Optional[date] = None
    is_current: Optional[bool] = None


class WorkExperienceResponse(WorkExperienceBase):
    id: int
    user_id: int

    class Config:
        from_attributes = True
