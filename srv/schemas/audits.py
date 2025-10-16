
from pydantic import BaseModel
from typing import Optional, List
from datetime import datetime

# Update schemas for PATCH/PUT
class AuditUpdate(BaseModel):
    title: Optional[str] = None
    location: Optional[str] = None
    started_at: Optional[datetime] = None
    finished_at: Optional[datetime] = None
    notes: Optional[str] = None

class AuditItemUpdate(BaseModel):
    page: Optional[int] = None
    room_name: Optional[str] = None
    question: Optional[str] = None
    answer: Optional[str] = None

class AuditItem(BaseModel):
    id: str
    audit_id: str
    page: int
    room_name: Optional[str] = None
    question: str
    answer: Optional[str] = None

class AuditItemCreate(BaseModel):
    page: int
    room_name: Optional[str] = None
    question: str
    answer: Optional[str] = None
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


# Schema for creating a new audit
class AuditCreate(BaseModel):
    title: str
    location: Optional[str] = None
    started_at: datetime
    finished_at: datetime
    notes: Optional[str] = None
