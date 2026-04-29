from fastapi import APIRouter, UploadFile, File, Depends, HTTPException
from fastapi.responses import Response
from typing import List
from auth.deps import get_current_user
from schemas.attachments import AttachmentOut, AttachmentUpdate
from services.attachments import save_attachment_for_item, update_attachment_svc, get_attachments_for_item, get_attachment_file

router = APIRouter(prefix="/items", tags=["attachments"])

# GET endpoint to list attachments for an item
@router.get("/{item_id}/attachments", response_model=List[AttachmentOut])
def get_item_attachments(item_id: str, user_id: str = Depends(get_current_user)):
    return get_attachments_for_item(item_id, user_id)

# GET endpoint to download attachment file
@router.get("/attachments/{attachment_id}")
def download_attachment(attachment_id: str, user_id: str = Depends(get_current_user)):
    attachment_data = get_attachment_file(attachment_id, user_id)
    return Response(
        content=attachment_data['bytes'],
        media_type=attachment_data['mime_type'],
        headers={
            "Content-Disposition": f"attachment; filename=attachment_{attachment_id[:8]}.{_get_extension(attachment_data['mime_type'])}"
        }
    )

def _get_extension(mime_type: str) -> str:
    """Get file extension from MIME type"""
    if mime_type == 'image/jpeg':
        return 'jpg'
    elif mime_type == 'image/png':
        return 'png'
    elif mime_type == 'image/gif':
        return 'gif'
    elif mime_type == 'application/pdf':
        return 'pdf'
    else:
        return 'bin'
# PATCH endpoint to update attachment
@router.patch("/attachments/{attachment_id}", response_model=AttachmentOut)
def update_attachment(attachment_id: str, patch: AttachmentUpdate, user_id: str = Depends(get_current_user)):
    updated = update_attachment_svc(attachment_id, patch, user_id)
    if not updated:
        raise HTTPException(404, "Not found")
    return updated



@router.post("/{item_id}/attachments", response_model=AttachmentOut)
def upload_attachment(
    item_id: str,
    file: UploadFile = File(...),
    user_id: str = Depends(get_current_user),
):
    return save_attachment_for_item(item_id=item_id, file=file, user_id=user_id)
