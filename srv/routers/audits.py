from fastapi import APIRouter, Query, HTTPException, Depends
from ..auth.deps import get_current_user
from fastapi import APIRouter, Query, HTTPException
from typing import List, Optional
from datetime import datetime
from ..schemas.audits import AuditListItem, AuditHeader
from ..services.audits import list_audits_svc, get_audit_svc

router = APIRouter(prefix="/audits", tags=["audits"])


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
