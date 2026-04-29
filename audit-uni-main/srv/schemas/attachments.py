# Update schema for PATCH
from typing import Optional
from pydantic import BaseModel
from datetime import datetime

class AttachmentUpdate(BaseModel):
    mime_type: Optional[str] = None

class AttachmentOut(BaseModel):
    id: str
    mime_type: str
    size_bytes: int
    sha256_hex: str
    filename: str
    created_at: datetime
