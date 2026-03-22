from pydantic import BaseModel


class SchoolBase(BaseModel):
    name: str
    city: str
    code: str


class SchoolCreate(SchoolBase):
    pass


class SchoolResponse(SchoolBase):
    id: int

    class Config:
        from_attributes = True
