# Update schema for PATCH
from typing import Optional

class AttachmentUpdate(BaseModel):
    mime_type: Optional[str] = None
from pydantic import BaseModel
from datetime import datetime

class AttachmentOut(BaseModel):
    id: str
    mime_type: str
    size_bytes: int
    sha256_hex: str
    created_at: datetime
