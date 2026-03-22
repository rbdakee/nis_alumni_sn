from typing import Optional

from fastapi import APIRouter, Depends, HTTPException, Query, status
from sqlalchemy.orm import Session, joinedload

from app.database import get_db
from app.models.post import Post, PostScope
from app.models.follow import Follow
from app.models.user import User
from app.schemas.post import PostCreate, PostResponse, PostListResponse
from app.schemas.user import UserBrief
from app.utils.deps import get_current_active_user

router = APIRouter()


def _post_to_response(post: Post) -> PostResponse:
    return PostResponse(
        id=post.id,
        content=post.content,
        image_url=post.image_url,
        scope=post.scope,
        user_id=post.user_id,
        created_at=post.created_at,
        author=UserBrief.model_validate(post.user),
    )


@router.post("", response_model=PostResponse, status_code=status.HTTP_201_CREATED)
def create_post(
    data: PostCreate,
    db: Session = Depends(get_db),
    current_user: User = Depends(get_current_active_user),
):
    post = Post(
        user_id=current_user.id,
        content=data.content,
        image_url=data.image_url,
        scope=data.scope,
    )
    db.add(post)
    db.commit()
    db.refresh(post)
    return _post_to_response(post)


@router.get("", response_model=PostListResponse)
def get_posts(
    feed: str = Query("network", regex="^(subscriptions|school|network)$"),
    before: Optional[int] = Query(None, description="Cursor: post ID to fetch before"),
    limit: int = Query(20, ge=1, le=100),
    db: Session = Depends(get_db),
    current_user: User = Depends(get_current_active_user),
):
    query = db.query(Post).options(joinedload(Post.user))

    if feed == "subscriptions":
        following_ids = (
            db.query(Follow.following_id)
            .filter(Follow.follower_id == current_user.id)
            .subquery()
        )
        query = query.filter(Post.user_id.in_(following_ids))
    elif feed == "school":
        if current_user.school_id is not None:
            school_user_ids = (
                db.query(User.id)
                .filter(User.school_id == current_user.school_id)
                .subquery()
            )
            query = query.filter(Post.user_id.in_(school_user_ids))
        else:
            # No school assigned — return empty
            return PostListResponse(items=[], next_cursor=None)
    # feed == "network": no filter

    if before is not None:
        query = query.filter(Post.id < before)

    query = query.order_by(Post.id.desc())
    posts = query.limit(limit + 1).all()

    has_more = len(posts) > limit
    posts = posts[:limit]

    next_cursor = posts[-1].id if has_more and posts else None
    items = [_post_to_response(p) for p in posts]

    return PostListResponse(items=items, next_cursor=next_cursor)


@router.delete("/{post_id}", status_code=status.HTTP_204_NO_CONTENT)
def delete_post(
    post_id: int,
    db: Session = Depends(get_db),
    current_user: User = Depends(get_current_active_user),
):
    post = db.query(Post).filter(Post.id == post_id).first()
    if not post:
        raise HTTPException(status_code=404, detail="Post not found")
    if post.user_id != current_user.id:
        raise HTTPException(status_code=403, detail="Cannot delete another user's post")
    db.delete(post)
    db.commit()
