from fastapi import APIRouter, Depends, HTTPException, Query, status
from sqlalchemy.orm import Session

from app.database import get_db
from app.models.follow import Follow
from app.models.user import User
from app.schemas.follow import FollowStatus, FollowUserResponse, FollowListResponse
from app.schemas.user import UserBrief
from app.utils.deps import get_current_active_user

router = APIRouter()


@router.post("/users/{user_id}/follow", status_code=status.HTTP_201_CREATED)
def follow_user(
    user_id: int,
    db: Session = Depends(get_db),
    current_user: User = Depends(get_current_active_user),
):
    if user_id == current_user.id:
        raise HTTPException(status_code=400, detail="Cannot follow yourself")

    target = db.query(User).filter(User.id == user_id, User.is_active.is_(True)).first()
    if not target:
        raise HTTPException(status_code=404, detail="User not found")

    existing = (
        db.query(Follow)
        .filter(Follow.follower_id == current_user.id, Follow.following_id == user_id)
        .first()
    )
    if existing:
        raise HTTPException(status_code=409, detail="Already following this user")

    follow = Follow(follower_id=current_user.id, following_id=user_id)
    db.add(follow)
    db.commit()
    return {"detail": "Followed successfully"}


@router.delete("/users/{user_id}/follow", status_code=status.HTTP_204_NO_CONTENT)
def unfollow_user(
    user_id: int,
    db: Session = Depends(get_db),
    current_user: User = Depends(get_current_active_user),
):
    follow = (
        db.query(Follow)
        .filter(Follow.follower_id == current_user.id, Follow.following_id == user_id)
        .first()
    )
    if not follow:
        raise HTTPException(status_code=404, detail="Not following this user")
    db.delete(follow)
    db.commit()


@router.get("/users/{user_id}/followers", response_model=FollowListResponse)
def get_followers(
    user_id: int,
    skip: int = Query(0, ge=0),
    limit: int = Query(20, ge=1, le=100),
    db: Session = Depends(get_db),
    current_user: User = Depends(get_current_active_user),
):
    total = db.query(Follow).filter(Follow.following_id == user_id).count()
    follows = (
        db.query(Follow)
        .filter(Follow.following_id == user_id)
        .order_by(Follow.created_at.desc())
        .offset(skip)
        .limit(limit)
        .all()
    )
    items = []
    for f in follows:
        user = db.query(User).filter(User.id == f.follower_id).first()
        if user:
            items.append(FollowUserResponse(
                user=UserBrief.model_validate(user),
                followed_at=f.created_at,
            ))
    return FollowListResponse(items=items, total=total)


@router.get("/users/{user_id}/following", response_model=FollowListResponse)
def get_following(
    user_id: int,
    skip: int = Query(0, ge=0),
    limit: int = Query(20, ge=1, le=100),
    db: Session = Depends(get_db),
    current_user: User = Depends(get_current_active_user),
):
    total = db.query(Follow).filter(Follow.follower_id == user_id).count()
    follows = (
        db.query(Follow)
        .filter(Follow.follower_id == user_id)
        .order_by(Follow.created_at.desc())
        .offset(skip)
        .limit(limit)
        .all()
    )
    items = []
    for f in follows:
        user = db.query(User).filter(User.id == f.following_id).first()
        if user:
            items.append(FollowUserResponse(
                user=UserBrief.model_validate(user),
                followed_at=f.created_at,
            ))
    return FollowListResponse(items=items, total=total)


@router.get("/users/{user_id}/follow-status", response_model=FollowStatus)
def get_follow_status(
    user_id: int,
    db: Session = Depends(get_db),
    current_user: User = Depends(get_current_active_user),
):
    exists = (
        db.query(Follow)
        .filter(Follow.follower_id == current_user.id, Follow.following_id == user_id)
        .first()
    )
    return FollowStatus(is_following=exists is not None)
