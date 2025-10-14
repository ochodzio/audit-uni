from pydantic import BaseModel
from typing import Optional
from datetime import datetime

class AuditListItem(BaseModel):
    id: str
    title: str
    location: Optional[str]
    started_at: datetime
    finished_at: datetime
    items_count: int

class AuditHeader(BaseModel):
    id: str
    title: str
    location: Optional[str]
    started_at: datetime
    finished_at: datetime
    notes: Optional[str]
