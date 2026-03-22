from typing import Optional

from pydantic import BaseModel

from app.models.education import DegreeType


class EducationBase(BaseModel):
    degree: DegreeType
    university: str
    major: Optional[str] = None
    country: Optional[str] = None
    start_year: Optional[int] = None
    end_year: Optional[int] = None
    is_current: bool = False


class EducationCreate(EducationBase):
    pass


class EducationUpdate(BaseModel):
    degree: Optional[DegreeType] = None
    university: Optional[str] = None
    major: Optional[str] = None
    country: Optional[str] = None
    start_year: Optional[int] = None
    end_year: Optional[int] = None
    is_current: Optional[bool] = None


class EducationResponse(EducationBase):
    id: int
    user_id: int

    class Config:
        from_attributes = True
