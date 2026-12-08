from pydantic import BaseModel, Field

class ChatRequest(BaseModel):
    text: str = Field(min_length=1, max_length=4000) # validations for incoming requests

class ChatResponse(BaseModel):
    reply: str