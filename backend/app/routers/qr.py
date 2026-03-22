from datetime import datetime, timedelta

from fastapi import APIRouter, Depends, HTTPException, status
from jose import JWTError, jwt
from pydantic import BaseModel
from sqlalchemy.orm import Session
from typing import Optional

from app.config import settings
from app.database import get_db
from app.models.user import User
from app.schemas.user import UserResponse
from app.utils.deps import get_current_active_user

router = APIRouter()

QR_TOKEN_EXPIRE_MINUTES = 5


class QRResponse(BaseModel):
    qr_token: str
    expires_at: datetime


class QRVerifyRequest(BaseModel):
    qr_token: str


class QRVerifyResponse(BaseModel):
    valid: bool
    user: Optional[UserResponse] = None


@router.get("/my", response_model=QRResponse)
def get_my_qr(
    db: Session = Depends(get_db),
    current_user: User = Depends(get_current_active_user),
):
    expires_at = datetime.utcnow() + timedelta(minutes=QR_TOKEN_EXPIRE_MINUTES)
    token = jwt.encode(
        {"sub": str(current_user.id), "exp": expires_at, "type": "qr"},
        settings.SECRET_KEY,
        algorithm=settings.ALGORITHM,
    )
    current_user.qr_token = token
    current_user.qr_expires_at = expires_at
    db.commit()
    return QRResponse(qr_token=token, expires_at=expires_at)


@router.post("/verify", response_model=QRVerifyResponse)
def verify_qr(
    data: QRVerifyRequest,
    db: Session = Depends(get_db),
):
    try:
        payload = jwt.decode(data.qr_token, settings.SECRET_KEY, algorithms=[settings.ALGORITHM])
    except JWTError:
        return QRVerifyResponse(valid=False)

    if payload.get("type") != "qr":
        return QRVerifyResponse(valid=False)

    user_id = payload.get("sub")
    if not user_id:
        return QRVerifyResponse(valid=False)

    user = db.query(User).filter(User.id == int(user_id), User.is_active == True).first()
    if not user:
        return QRVerifyResponse(valid=False)

    return QRVerifyResponse(valid=True, user=UserResponse.model_validate(user))
