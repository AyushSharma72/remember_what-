from fastapi import Depends, FastAPI
from sqlalchemy import func, select
from sqlalchemy.orm import Session

from db import get_db
from models import User

app = FastAPI()


@app.get("/health")
def health():
    return {"status": "ok"}


@app.get("/db-check")
def db_check(db: Session = Depends(get_db)):
    count = db.scalar(select(func.count()).select_from(User))
    return {"users": count}