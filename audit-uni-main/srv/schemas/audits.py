
from pydantic import BaseModel
from typing import Optional, List
from datetime import datetime

# Update schemas for PATCH/PUT
class AuditUpdate(BaseModel):
    title: Optional[str] = None
    location: Optional[str] = None
    started_at: Optional[datetime] = None
    finished_at: Optional[datetime] = None

class AuditItemUpdate(BaseModel):
    section_id: Optional[str] = None
    question_number: Optional[int] = None
    question_text: Optional[str] = None
    answer: Optional[str] = None
    answer_type: Optional[str] = None
    comments: Optional[str] = None
    is_compliant: Optional[bool] = None

class AuditItem(BaseModel):
    id: str
    audit_id: str
    section_id: str
    question_number: int
    question_text: str
    answer: Optional[str] = None
    answer_type: Optional[str] = None
    comments: Optional[str] = None
    is_compliant: Optional[bool] = None

class AuditItemCreate(BaseModel):
    section_id: str
    question_number: int
    question_text: str
    answer: Optional[str] = None
    answer_type: Optional[str] = None
    comments: Optional[str] = None
    is_compliant: Optional[bool] = None
class AuditListItem(BaseModel):
    id: str
    title: str
    location: Optional[str]
    started_at: datetime
    finished_at: datetime
    items_count: int
    items_completed: int = 0
    progress_percentage: float = 0.0

class AuditHeader(BaseModel):
    id: str
    title: str
    location: Optional[str]
    started_at: datetime
    finished_at: datetime


# Schema for creating a new audit
class AuditCreate(BaseModel):
    title: str
    location: Optional[str] = None
    started_at: datetime
    finished_at: datetime
    template_audit_id: Optional[str] = None

# Section schemas
class AuditSection(BaseModel):
    id: str
    audit_id: str
    section_number: int
    title: str
    description: Optional[str] = None
    is_completed: bool
    tasks_total: int = 0
    tasks_completed: int = 0

class AuditSectionCreate(BaseModel):
    section_number: int
    title: str
    description: Optional[str] = None

class AuditSectionUpdate(BaseModel):
    title: Optional[str] = None
    description: Optional[str] = None
    is_completed: Optional[bool] = None
