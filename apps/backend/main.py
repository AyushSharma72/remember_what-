from fastapi import FastAPI
from fastapi.middleware.cors import CORSMiddleware
from core.config import settings
from router import chat

app = FastAPI(title="Remember What? API")

app.add_middleware(
    CORSMiddleware,
    allow_origins=[settings.frontend_origin],
    allow_methods=["*"],
    allow_headers=["*"],
)

app.include_router(chat.router)


@app.get("/health")
def health():
    return {"status": "ok"}