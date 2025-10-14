import psycopg2, psycopg2.extras
from typing import List, Optional
from datetime import datetime
from ..schemas.audits import AuditListItem, AuditHeader
from ..db import get_dsn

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
