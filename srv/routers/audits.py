
from fastapi import APIRouter, Query, HTTPException, Depends
from auth.deps import get_current_user
from typing import List, Optional
from datetime import datetime
from schemas.audits import AuditListItem, AuditHeader, AuditCreate, AuditItem, AuditItemCreate, AuditUpdate, AuditItemUpdate
from services.audits import list_audits_svc, get_audit_svc, create_audit_svc, list_audit_items_svc, get_audit_item_svc, create_audit_item_svc, update_audit_svc, update_audit_item_svc

router = APIRouter(prefix="/audits", tags=["audits"])

# Update an audit
@router.patch("/{audit_id}", response_model=AuditHeader)
def update_audit(audit_id: str, audit: AuditUpdate, user_id: str = Depends(get_current_user)):
    updated = update_audit_svc(audit_id, audit, user_id)
    if not updated:
        raise HTTPException(404, "Not found")
    return updated

# Update an audit item
@router.patch("/{audit_id}/items/{item_id}", response_model=AuditItem)
def update_audit_item(audit_id: str, item_id: str, item: AuditItemUpdate, user_id: str = Depends(get_current_user)):
    updated = update_audit_item_svc(audit_id, item_id, item, user_id)
    if not updated:
        raise HTTPException(404, "Not found")
    return updated

# List all items for an audit
@router.get("/{audit_id}/items", response_model=List[AuditItem])
def list_audit_items(audit_id: str, user_id: str = Depends(get_current_user)):
    return list_audit_items_svc(audit_id, user_id)

# Get a single audit item
@router.get("/{audit_id}/items/{item_id}", response_model=AuditItem)
def get_audit_item(audit_id: str, item_id: str, user_id: str = Depends(get_current_user)):
    res = get_audit_item_svc(audit_id, item_id, user_id)
    if not res:
        raise HTTPException(404, "Not found")
    return res

# Create a new audit item
@router.post("/{audit_id}/items", response_model=str)
def create_audit_item(audit_id: str, item: AuditItemCreate, user_id: str = Depends(get_current_user)):
    new_id = create_audit_item_svc(audit_id, item, user_id)
    return new_id


@router.get("", response_model=List[AuditListItem])
def list_audits(
    search: Optional[str] = None,
    date_from: Optional[datetime] = None,
    date_to: Optional[datetime] = None,
    limit: int = Query(20, ge=1, le=100),
    offset: int = Query(0, ge=0),
    user_id: str = Depends(get_current_user),
):
    return list_audits_svc(user_id, search, date_from, date_to, limit, offset)

@router.get("/{audit_id}", response_model=AuditHeader)
def get_audit(audit_id: str, user_id: str = Depends(get_current_user)):
    res = get_audit_svc(audit_id, user_id)
    if not res:
        raise HTTPException(404, "Not found")
    return res


# POST endpoint to create a new audit
@router.post("", response_model=str)
def create_audit(audit: AuditCreate, user_id: str = Depends(get_current_user)):
    new_id = create_audit_svc(audit, user_id)
    return new_id
