from schemas.audits import AuditUpdate, AuditItemUpdate
import psycopg2, psycopg2.extras
from typing import List, Optional
from datetime import datetime
from schemas.audits import AuditListItem, AuditHeader, AuditCreate, AuditItem, AuditItemCreate
# Update an audit
def update_audit_svc(audit_id: str, audit: AuditUpdate, user_id: str):
    fields = []
    values = []
    for field, value in audit.dict(exclude_unset=True).items():
        fields.append(f"{field} = %s")
        values.append(value)
    if not fields:
        return None
    q = f"""
        UPDATE audit SET {', '.join(fields)}
        WHERE id = %s AND owner_id = %s
        RETURNING id, title, location, started_at, finished_at, notes
    """
    values.extend([audit_id, user_id])
    conn = psycopg2.connect(get_dsn())
    try:
        with conn.cursor(cursor_factory=psycopg2.extras.DictCursor) as cur:
            cur.execute(q, tuple(values))
            row = cur.fetchone()
            conn.commit()
            from schemas.audits import AuditHeader
            return AuditHeader(**dict(row)) if row else None
    finally:
        conn.close()

# Update an audit item
def update_audit_item_svc(audit_id: str, item_id: str, item: AuditItemUpdate, user_id: str):
    fields = []
    values = []
    for field, value in item.dict(exclude_unset=True).items():
        fields.append(f"{field} = %s")
        values.append(value)
    if not fields:
        return None
    q = f"""
        UPDATE audit_item SET {', '.join(fields)}
        WHERE id = %s AND audit_id = %s AND EXISTS (
            SELECT 1 FROM audit WHERE id = %s AND owner_id = %s
        )
        RETURNING id, audit_id, page, room_name, question, answer
    """
    values.extend([item_id, audit_id, audit_id, user_id])
    conn = psycopg2.connect(get_dsn())
    try:
        with conn.cursor(cursor_factory=psycopg2.extras.DictCursor) as cur:
            cur.execute(q, tuple(values))
            row = cur.fetchone()
            conn.commit()
            from schemas.audits import AuditItem
            return AuditItem(**dict(row)) if row else None
    finally:
        conn.close()

# List audit items for an audit
def list_audit_items_svc(audit_id: str, user_id: str):
    q = '''
    SELECT i.id, i.audit_id, i.page, i.room_name, i.question, i.answer
    FROM audit_item i
    JOIN audit a ON a.id = i.audit_id
    WHERE i.audit_id = %s AND a.owner_id = %s
    ORDER BY i.page ASC, i.id ASC
    '''
    conn = psycopg2.connect(get_dsn())
    try:
        with conn.cursor(cursor_factory=psycopg2.extras.DictCursor) as cur:
            cur.execute(q, (audit_id, user_id))
            return [AuditItem(**dict(r)) for r in cur.fetchall()]
    finally:
        conn.close()

# Get a single audit item
def get_audit_item_svc(audit_id: str, item_id: str, user_id: str):
    q = '''
    SELECT i.id, i.audit_id, i.page, i.room_name, i.question, i.answer
    FROM audit_item i
    JOIN audit a ON a.id = i.audit_id
    WHERE i.id = %s AND i.audit_id = %s AND a.owner_id = %s
    '''
    conn = psycopg2.connect(get_dsn())
    try:
        with conn.cursor(cursor_factory=psycopg2.extras.DictCursor) as cur:
            cur.execute(q, (item_id, audit_id, user_id))
            row = cur.fetchone()
            return AuditItem(**dict(row)) if row else None
    finally:
        conn.close()

# Create a new audit item
def create_audit_item_svc(audit_id: str, item: AuditItemCreate, user_id: str) -> str:
    # Ensure audit belongs to user
    q_check = 'SELECT 1 FROM audit WHERE id = %s AND owner_id = %s'
    q_insert = '''
    INSERT INTO audit_item (audit_id, page, room_name, question, answer)
    VALUES (%s, %s, %s, %s, %s)
    RETURNING id
    '''
    conn = psycopg2.connect(get_dsn())
    try:
        with conn.cursor() as cur:
            cur.execute(q_check, (audit_id, user_id))
            if not cur.fetchone():
                raise Exception('Audit not found or not owned by user')
            cur.execute(q_insert, (
                audit_id,
                item.page,
                item.room_name,
                item.question,
                item.answer
            ))
            new_id = cur.fetchone()[0]
            conn.commit()
            return new_id
    finally:
        conn.close()
from db import get_dsn

def list_audits_svc(
    user_id: str,
    search: Optional[str],
    date_from: Optional[datetime],
    date_to: Optional[datetime],
    limit: int,
    offset: int
) -> List[AuditListItem]:
    q = """
    SELECT a.id, a.title, a.location, a.started_at, a.finished_at,
           COALESCE(cnt.items_count,0) as items_count
    FROM audit a
    LEFT JOIN (
      SELECT audit_id, COUNT(*) as items_count
      FROM audit_item GROUP BY audit_id
    ) cnt ON cnt.audit_id = a.id
    WHERE a.owner_id = %s
      AND (%s IS NULL OR a.title ILIKE '%%' || %s || '%%'
                       OR a.location ILIKE '%%' || %s || '%%')
      AND (%s IS NULL OR a.started_at >= %s)
      AND (%s IS NULL OR a.started_at < %s)
    ORDER BY a.started_at DESC
    LIMIT %s OFFSET %s
    """
    conn = psycopg2.connect(get_dsn())
    try:
        with conn.cursor(cursor_factory=psycopg2.extras.DictCursor) as cur:
            cur.execute(q, (user_id, search, search, search, date_from, date_from, date_to, date_to, limit, offset))
            return [AuditListItem(**dict(r)) for r in cur.fetchall()]
    finally:
        conn.close()

def get_audit_svc(audit_id: str, user_id: str) -> Optional[AuditHeader]:
    q = """SELECT id, title, location, started_at, finished_at, notes
           FROM audit WHERE id = %s AND owner_id = %s"""
    conn = psycopg2.connect(get_dsn())
    try:
        with conn.cursor(cursor_factory=psycopg2.extras.DictCursor) as cur:
            cur.execute(q, (audit_id, user_id))
            row = cur.fetchone()
            return AuditHeader(**dict(row)) if row else None
    finally:
        conn.close()


# Service to create a new audit
def create_audit_svc(audit: AuditCreate, user_id: str) -> str:
    q = """
    INSERT INTO audit (title, location, started_at, finished_at, notes, owner_id)
    VALUES (%s, %s, %s, %s, %s, %s)
    RETURNING id
    """
    conn = psycopg2.connect(get_dsn())
    try:
        with conn.cursor() as cur:
            cur.execute(q, (
                audit.title,
                audit.location,
                audit.started_at,
                audit.finished_at,
                audit.notes,
                user_id
            ))
            new_id = cur.fetchone()[0]
            conn.commit()
            return new_id
    finally:
        conn.close()
