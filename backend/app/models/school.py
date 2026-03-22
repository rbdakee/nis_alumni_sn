from sqlalchemy import Column, Integer, String

from app.database import Base


class School(Base):
    __tablename__ = "schools"

    id = Column(Integer, primary_key=True, autoincrement=True)
    name = Column(String(255), nullable=False)
    city = Column(String(100), nullable=False)
    code = Column(String(20), nullable=False)
