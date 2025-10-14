from fastapi import APIRouter, UploadFile, File, Depends
from ..auth.deps import get_current_user
from ..schemas.attachments import AttachmentOut
from ..services.attachments import save_attachment_for_item

router = APIRouter(prefix="/items", tags=["attachments"])

@router.post("/{item_id}/attachments", response_model=AttachmentOut)
def upload_attachment(
    item_id: str,
    file: UploadFile = File(...),
    user_id: str = Depends(get_current_user),
):
    return save_attachment_for_item(item_id=item_id, file=file, user_id=user_id)
