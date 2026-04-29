from typing import List
from schemas.attachments import AttachmentUpdate
import hashlib
import psycopg2, psycopg2.extras
from fastapi import HTTPException, UploadFile
from db import get_dsn
from schemas.attachments import AttachmentOut

MAX_BYTES = 10 * 1024 * 1024  # 10 MB
ALLOWED_MIME_PREFIXES = ("image/", "application/pdf")

# PATCH service for updating attachment
def update_attachment_svc(attachment_id: str, patch: AttachmentUpdate, user_id: str):
    fields = []
    values = []
    for field, value in patch.dict(exclude_unset=True).items():
        fields.append(f"{field} = %s")
        values.append(value)
    if not fields:
        return None
    q = f"""
        UPDATE attachment SET {', '.join(fields)}
        WHERE id = %s AND EXISTS (
            SELECT 1 FROM audit_item i JOIN audit a ON i.audit_id = a.id
            WHERE i.id = attachment.item_id AND a.owner_id = %s
        )
        RETURNING id, mime_type, size_bytes, sha256_hex, created_at
    """
    values.extend([attachment_id, user_id])
    import psycopg2, psycopg2.extras
    from db import get_dsn
    conn = psycopg2.connect(get_dsn())
    try:
        with conn.cursor(cursor_factory=psycopg2.extras.DictCursor) as cur:
            cur.execute(q, tuple(values))
            row = cur.fetchone()
            conn.commit()
            from schemas.attachments import AttachmentOut
            return AttachmentOut(**dict(row)) if row else None
    finally:
        conn.close()


def save_attachment_for_item(item_id: str, file: UploadFile, user_id: str) -> AttachmentOut:
    content = file.file.read()
    if not content:
        raise HTTPException(400, "Empty file")
    if len(content) > MAX_BYTES:
        raise HTTPException(413, f"File too large (>{MAX_BYTES} bytes)")

    mime = file.content_type or "application/octet-stream"
    if not mime.startswith(ALLOWED_MIME_PREFIXES):
        raise HTTPException(415, f"Unsupported media type: {mime}")

    size = len(content)
    sha = hashlib.sha256(content).hexdigest()
    filename = file.filename or 'unknown'

    SQL = """
    WITH ins AS (
      INSERT INTO attachment (item_id, mime_type, bytes, size_bytes, sha256_hex, filename)
      SELECT i.id, %s, %s, %s, %s, %s
      FROM audit_item i
      JOIN audit a ON a.id = i.audit_id
      WHERE i.id = %s AND a.owner_id = %s
      ON CONFLICT (item_id, sha256_hex, size_bytes) DO NOTHING
      RETURNING id, mime_type, size_bytes, sha256_hex, filename, created_at
    )
    SELECT * FROM ins
    """

    conn = psycopg2.connect(get_dsn())
    try:
        with conn:
            with conn.cursor(cursor_factory=psycopg2.extras.DictCursor) as cur:
                cur.execute(SQL, (mime, psycopg2.Binary(content), size, sha, filename, item_id, user_id))
                row = cur.fetchone()
                if row:
                    return AttachmentOut(**dict(row))

                # sprawdź czy item jest „mój”
                cur.execute("""
                  SELECT 1
                  FROM audit_item i JOIN audit a ON a.id = i.audit_id
                  WHERE i.id = %s AND a.owner_id = %s
                """, (item_id, user_id))
                if not cur.fetchone():
                    raise HTTPException(404, "Item not found or not owned by user")

                raise HTTPException(409, "Duplicate attachment for this item")
    finally:
        conn.close()

def get_attachments_for_item(item_id: str, user_id: str) -> List[AttachmentOut]:
    """Get list of attachments for an audit item"""
    SQL = """
    SELECT a.id, a.mime_type, a.size_bytes, a.sha256_hex, a.filename, a.created_at
    FROM attachment a
    JOIN audit_item i ON a.item_id = i.id
    JOIN audit au ON i.audit_id = au.id
    WHERE i.id = %s AND au.owner_id = %s
    ORDER BY a.created_at DESC
    """
    
    conn = psycopg2.connect(get_dsn())
    try:
        with conn.cursor(cursor_factory=psycopg2.extras.DictCursor) as cur:
            cur.execute(SQL, (item_id, user_id))
            rows = cur.fetchall()
            return [AttachmentOut(**dict(row)) for row in rows]
    finally:
        conn.close()

def get_attachment_file(attachment_id: str, user_id: str) -> dict:
    """Get attachment file data for download"""
    SQL = """
    SELECT a.mime_type, a.bytes, a.size_bytes
    FROM attachment a
    JOIN audit_item i ON a.item_id = i.id
    JOIN audit au ON i.audit_id = au.id
    WHERE a.id = %s AND au.owner_id = %s
    """
    
    conn = psycopg2.connect(get_dsn())
    try:
        with conn.cursor(cursor_factory=psycopg2.extras.DictCursor) as cur:
            cur.execute(SQL, (attachment_id, user_id))
            row = cur.fetchone()
            if not row:
                raise HTTPException(404, "Attachment not found or access denied")
            return dict(row)
    finally:
        conn.close()
