from fastapi import APIRouter, UploadFile, File, Depends, HTTPException
from auth.deps import get_current_user
from schemas.attachments import AttachmentOut, AttachmentUpdate
from services.attachments import save_attachment_for_item, update_attachment_svc

router = APIRouter(prefix="/items", tags=["attachments"])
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
