from fastapi import FastAPI
from fastapi.middleware.cors import CORSMiddleware

from app.routers.auth import router as auth_router
from app.routers.users import router as users_router
from app.routers.educations import router as educations_router
from app.routers.work_experiences import router as work_experiences_router
from app.routers.qr import router as qr_router
from app.routers.posts import router as posts_router
from app.routers.follows import router as follows_router
from app.routers.contacts import router as contacts_router
from app.routers.donations import router as donations_router
from app.routers.admin import router as admin_router

app = FastAPI(title="NIS Alumni API", version="1.0.0")

app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"],
    allow_credentials=True,
    allow_methods=["*"],
    allow_headers=["*"],
)


app.include_router(auth_router, prefix="/auth", tags=["auth"])
app.include_router(users_router, prefix="/users", tags=["users"])
app.include_router(educations_router, prefix="/users/me/educations", tags=["educations"])
app.include_router(work_experiences_router, prefix="/users/me/work-experiences", tags=["work-experiences"])
app.include_router(qr_router, prefix="/qr", tags=["qr"])
app.include_router(posts_router, prefix="/posts", tags=["posts"])
app.include_router(follows_router, prefix="", tags=["follows"])
app.include_router(contacts_router, prefix="/contacts", tags=["contacts"])
app.include_router(donations_router, prefix="/donations", tags=["donations"])
app.include_router(admin_router, prefix="/admin", tags=["admin"])


@app.get("/")
def health_check():
    return {"status": "ok"}
