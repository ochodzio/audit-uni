
from fastapi import APIRouter, Query, HTTPException, Depends
from auth.deps import get_current_user
from typing import List, Optional, Dict, Any
from datetime import datetime
from schemas.audits import AuditListItem, AuditHeader, AuditCreate, AuditItem, AuditItemCreate, AuditUpdate, AuditItemUpdate, AuditSection, AuditSectionCreate, AuditSectionUpdate
from services.audits import list_audits_svc, get_audit_svc, create_audit_svc, list_audit_items_svc, get_audit_item_svc, create_audit_item_svc, update_audit_svc, update_audit_item_svc, list_audit_sections_svc, create_audit_section_svc, update_audit_section_svc, delete_audit_svc, get_templates_svc, list_template_sections_svc, list_template_items_svc
from services.reports import generate_audit_report_svc

router = APIRouter(prefix="/audits", tags=["audits"])

# Get available templates (public templates) - MUST BE FIRST!
@router.get("/templates", response_model=List[AuditListItem])
def get_templates(user_id: str = Depends(get_current_user)):
    """Get all available audit templates"""
    return get_templates_svc()

# Get template sections (no ownership check)
@router.get("/templates/{template_id}/sections", response_model=List[AuditSection])
def get_template_sections(template_id: str, user_id: str = Depends(get_current_user)):
    """Get sections for a template"""
    return list_template_sections_svc(template_id)

# Get template items (no ownership check)  
@router.get("/templates/{template_id}/items", response_model=List[AuditItem])
def get_template_items(template_id: str, user_id: str = Depends(get_current_user)):
    """Get items for a template"""
    return list_template_items_svc(template_id)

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

# DELETE endpoint to delete an audit
@router.delete("/{audit_id}")
def delete_audit(audit_id: str, user_id: str = Depends(get_current_user)):
    deleted = delete_audit_svc(audit_id, user_id)
    if not deleted:
        raise HTTPException(404, "Audit not found or you don't have permission to delete it")
    return {"message": "Audit deleted successfully"}


# POST endpoint to create a new audit
@router.post("", response_model=str)
def create_audit(audit: AuditCreate, user_id: str = Depends(get_current_user)):
    new_id = create_audit_svc(audit, user_id)
    return new_id

# Section endpoints
@router.get("/{audit_id}/sections", response_model=List[AuditSection])
def list_audit_sections(audit_id: str, user_id: str = Depends(get_current_user)):
    return list_audit_sections_svc(audit_id, user_id)

# Test endpoint for UTF-8 encoding (temporary)
@router.get("/test/utf8")
def test_utf8_encoding():
    return {
        "message": "Test polskich znaków: ąćęłńóśźż",
        "sections": [
            "Kontekst organizacji",
            "Przywództwo", 
            "Planowanie",
            "Działanie",
            "Ocena działania"
        ],
        "question": "Czy organizacja określiła zainteresowane strony istotne dla SZBI?"
    }

@router.post("/{audit_id}/sections", response_model=str)
def create_audit_section(audit_id: str, section: AuditSectionCreate, user_id: str = Depends(get_current_user)):
    new_id = create_audit_section_svc(audit_id, section, user_id)
    return new_id

@router.patch("/{audit_id}/sections/{section_id}", response_model=AuditSection)
def update_audit_section(audit_id: str, section_id: str, section: AuditSectionUpdate, user_id: str = Depends(get_current_user)):
    updated = update_audit_section_svc(audit_id, section_id, section, user_id)
    if not updated:
        raise HTTPException(404, "Not found")
    return updated

# Generate audit report
@router.get("/{audit_id}/report", response_model=Dict[str, Any])
def generate_audit_report(audit_id: str, user_id: str = Depends(get_current_user)):
    """Generate comprehensive audit report with answers summary"""
    try:
        report = generate_audit_report_svc(audit_id, user_id)
        return report
    except Exception as e:
        raise HTTPException(404, f"Failed to generate report: {str(e)}")
