import uuid
from sqlalchemy.orm import Session
from core.config import settings
from models import Message
from schemas.chat import ChatResponse


def handle_message(db: Session, text: str) -> ChatResponse:
    user_id = uuid.UUID(settings.test_user_id)

    # 1. Save the user's message
    db.add(Message(user_id=user_id, role="user", content=text))
    db.commit()

    # Later steps go here: intent -> extract -> embed -> store
    reply = f"(stub) You said: {text}"

    # 2. Save the assistant's reply (separate commit so created_at differs)
    db.add(Message(user_id=user_id, role="assistant", content=reply))
    db.commit()

    return ChatResponse(reply=reply)