from schemas.audits import AuditUpdate, AuditItemUpdate
import psycopg2, psycopg2.extras
from typing import List, Optional
from datetime import datetime
from schemas.audits import AuditListItem, AuditHeader, AuditCreate, AuditItem, AuditItemCreate, AuditSectionCreate, AuditSectionUpdate
from db import get_dsn, get_connection, fix_utf8_data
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
        RETURNING id, title, location, started_at, finished_at
    """
    values.extend([audit_id, user_id])
    conn = get_connection()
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
        RETURNING id, audit_id, section_id, question_number, question_text, answer, answer_type, comments, is_compliant
    """
    values.extend([item_id, audit_id, audit_id, user_id])
    conn = get_connection()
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
    SELECT i.id, i.audit_id, i.section_id, i.question_number, i.question_text, i.answer, i.answer_type, i.comments, i.is_compliant
    FROM audit_item i
    JOIN audit a ON a.id = i.audit_id
    WHERE i.audit_id = %s AND a.owner_id = %s
    ORDER BY i.question_number ASC, i.id ASC
    '''
    conn = get_connection()
    try:
        with conn.cursor(cursor_factory=psycopg2.extras.DictCursor) as cur:
            cur.execute(q, (audit_id, user_id))
            return [AuditItem(**dict(r)) for r in cur.fetchall()]
    finally:
        conn.close()

# Get a single audit item
def get_audit_item_svc(audit_id: str, item_id: str, user_id: str):
    q = '''
    SELECT i.id, i.audit_id, i.section_id, i.question_number, i.question_text, i.answer, i.answer_type, i.comments, i.is_compliant
    FROM audit_item i
    JOIN audit a ON a.id = i.audit_id
    WHERE i.id = %s AND i.audit_id = %s AND a.owner_id = %s
    '''
    conn = get_connection()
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
    INSERT INTO audit_item (audit_id, section_id, question_number, question_text, answer, answer_type, comments, is_compliant)
    VALUES (%s, %s, %s, %s, %s, %s, %s, %s)
    RETURNING id
    '''
    conn = get_connection()
    try:
        with conn.cursor() as cur:
            cur.execute(q_check, (audit_id, user_id))
            if not cur.fetchone():
                raise Exception('Audit not found or not owned by user')
            cur.execute(q_insert, (
                audit_id,
                item.section_id,
                item.question_number,
                item.question_text,
                item.answer,
                item.answer_type,
                item.comments,
                item.is_compliant
            ))
            new_id = cur.fetchone()[0]
            conn.commit()
            return new_id
    finally:
        conn.close()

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
           COALESCE(cnt.items_count,0) as items_count,
           COALESCE(comp.items_completed,0) as items_completed,
           CASE 
               WHEN COALESCE(cnt.items_count,0) = 0 THEN 0.0
               ELSE (COALESCE(comp.items_completed,0)::float / cnt.items_count::float) * 100
           END as progress_percentage
    FROM audit a
    LEFT JOIN (
      SELECT audit_id, COUNT(*) as items_count
      FROM audit_item GROUP BY audit_id
    ) cnt ON cnt.audit_id = a.id
    LEFT JOIN (
      SELECT audit_id, COUNT(*) as items_completed
      FROM audit_item 
      WHERE answer IS NOT NULL AND answer != ''
      GROUP BY audit_id
    ) comp ON comp.audit_id = a.id
    WHERE a.owner_id = %s
      AND (%s IS NULL OR a.title ILIKE '%%' || %s || '%%'
                       OR a.location ILIKE '%%' || %s || '%%')
      AND (%s IS NULL OR a.started_at >= %s)
      AND (%s IS NULL OR a.started_at < %s)
    ORDER BY a.started_at DESC
    LIMIT %s OFFSET %s
    """
    conn = get_connection()
    try:
        with conn.cursor(cursor_factory=psycopg2.extras.DictCursor) as cur:
            cur.execute(q, (user_id, search, search, search, date_from, date_from, date_to, date_to, limit, offset))
            return [AuditListItem(**dict(r)) for r in cur.fetchall()]
    finally:
        conn.close()

def get_audit_svc(audit_id: str, user_id: str) -> Optional[AuditHeader]:
    q = """SELECT id, title, location, started_at, finished_at
           FROM audit WHERE id = %s AND owner_id = %s"""
    conn = get_connection()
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
    INSERT INTO audit (title, location, started_at, finished_at, owner_id)
    VALUES (%s, %s, %s, %s, %s)
    RETURNING id
    """
    conn = get_connection()
    try:
        with conn.cursor() as cur:
            cur.execute(q, (
                audit.title,
                audit.location,
                audit.started_at,
                audit.finished_at,
                user_id
            ))
            new_id = cur.fetchone()[0]
            conn.commit()
            return new_id
    finally:
        conn.close()

# Section service functions
def list_audit_sections_svc(audit_id: str, user_id: str):
    q = """
    SELECT 
        s.id, 
        s.audit_id, 
        s.section_number, 
        s.title, 
        s.description, 
        s.is_completed,
        COALESCE(task_counts.total_tasks, 0) as tasks_total,
        COALESCE(task_counts.completed_tasks, 0) as tasks_completed
    FROM audit_section s
    JOIN audit a ON s.audit_id = a.id
    LEFT JOIN (
        SELECT 
            section_id,
            COUNT(*) as total_tasks,
            COUNT(CASE WHEN answer IS NOT NULL AND answer != '' THEN 1 END) as completed_tasks
        FROM audit_item
        GROUP BY section_id
    ) task_counts ON task_counts.section_id = s.id
    WHERE s.audit_id = %s AND a.owner_id = %s
    ORDER BY s.section_number
    """
    conn = get_connection()
    try:
        with conn.cursor(cursor_factory=psycopg2.extras.DictCursor) as cur:
            cur.execute(q, (audit_id, user_id))
            rows = cur.fetchall()
            from schemas.audits import AuditSection
            # Fix UTF-8 encoding for each row
            fixed_rows = [fix_utf8_data(dict(row)) for row in rows]
            return [AuditSection(**row) for row in fixed_rows]
    finally:
        conn.close()

def create_audit_section_svc(audit_id: str, section: "AuditSectionCreate", user_id: str) -> str:
    # Verify audit ownership first
    audit_check_q = "SELECT 1 FROM audit WHERE id = %s AND owner_id = %s"
    q = """
    INSERT INTO audit_section (audit_id, section_number, title, description)
    VALUES (%s, %s, %s, %s)
    RETURNING id
    """
    conn = get_connection()
    try:
        with conn.cursor() as cur:
            # Check audit ownership
            cur.execute(audit_check_q, (audit_id, user_id))
            if not cur.fetchone():
                raise ValueError("Audit not found or access denied")
            
            cur.execute(q, (
                audit_id,
                section.section_number,
                section.title,
                section.description
            ))
            new_id = cur.fetchone()[0]
            conn.commit()
            return new_id
    finally:
        conn.close()

def update_audit_section_svc(audit_id: str, section_id: str, section: "AuditSectionUpdate", user_id: str):
    fields = []
    values = []
    for field, value in section.dict(exclude_unset=True).items():
        fields.append(f"{field} = %s")
        values.append(value)
    
    if not fields:
        return None
        
    q = f"""
        UPDATE audit_section SET {', '.join(fields)}
        WHERE id = %s AND audit_id = %s AND EXISTS (
            SELECT 1 FROM audit WHERE id = %s AND owner_id = %s
        )
        RETURNING id, audit_id, section_number, title, description, is_completed
    """
    values.extend([section_id, audit_id, audit_id, user_id])
    conn = get_connection()
    try:
        with conn.cursor(cursor_factory=psycopg2.extras.DictCursor) as cur:
            cur.execute(q, tuple(values))
            row = cur.fetchone()
            conn.commit()
            from schemas.audits import AuditSection
            return AuditSection(**dict(row)) if row else None
    finally:
        conn.close()

# Delete an audit and all related data
def delete_audit_svc(audit_id: str, user_id: str) -> bool:
    # First check if audit exists and belongs to user
    check_query = "SELECT id, title, owner_id FROM audit WHERE id = %s"
    
    conn = get_connection()
    try:
        with conn.cursor(cursor_factory=psycopg2.extras.DictCursor) as cur:
            # Check audit existence
            cur.execute(check_query, (audit_id,))
            audit_row = cur.fetchone()
            
            if not audit_row:
                return False
                
            if audit_row['owner_id'] != user_id:
                return False
            
            # Delete in correct order to maintain foreign key constraints
            queries = [
                # First delete all audit items
                "DELETE FROM audit_item WHERE audit_id = %s",
                # Then delete all audit sections  
                "DELETE FROM audit_section WHERE audit_id = %s",
                # Finally delete the audit itself
                "DELETE FROM audit WHERE id = %s AND owner_id = %s"
            ]
            
            audit_deleted = False
            # Execute all deletes in a transaction
            for i, query in enumerate(queries):
                if i < 2:  # First two queries need 1 parameter
                    cur.execute(query, (audit_id,))
                else:  # Last query needs 2 parameters
                    cur.execute(query, (audit_id, user_id))
                    audit_deleted = cur.rowcount > 0
            
            conn.commit()
            return audit_deleted
            
    except Exception as e:
        conn.rollback()
        return False
    finally:
        conn.close()

def get_templates_svc() -> List[AuditListItem]:
    """Get all available audit templates (titles containing 'Template' or specific template patterns)"""
    q = """
    SELECT a.id, a.title, a.location, a.started_at, a.finished_at,
           COALESCE(cnt.items_count,0) as items_count,
           COALESCE(comp.items_completed,0) as items_completed,
           CASE 
               WHEN COALESCE(cnt.items_count,0) = 0 THEN 0.0
               ELSE (COALESCE(comp.items_completed,0)::float / cnt.items_count::float) * 100
           END as progress_percentage
    FROM audit a
    LEFT JOIN (
      SELECT audit_id, COUNT(*) as items_count
      FROM audit_item GROUP BY audit_id
    ) cnt ON cnt.audit_id = a.id
    LEFT JOIN (
      SELECT audit_id, COUNT(*) as items_completed
      FROM audit_item 
      WHERE answer IS NOT NULL AND answer != ''
      GROUP BY audit_id
    ) comp ON comp.audit_id = a.id
    WHERE a.title ILIKE '%Template%' OR a.title ILIKE '%ISO%'
    ORDER BY a.title
    """
    
    conn = get_connection()
    try:
        with conn.cursor(cursor_factory=psycopg2.extras.DictCursor) as cur:
            cur.execute(q)
            rows = cur.fetchall()
            from schemas.audits import AuditListItem
            return [AuditListItem(**fix_utf8_data(dict(row))) for row in rows]
    finally:
        conn.close()

# Template-specific functions (no ownership checks)
def list_template_sections_svc(template_id: str):
    """Get sections for a template without ownership check"""
    q = """
    SELECT 
        s.id, 
        s.audit_id, 
        s.section_number, 
        s.title, 
        s.description, 
        s.is_completed,
        COALESCE(task_counts.total_tasks, 0) as tasks_total,
        COALESCE(task_counts.completed_tasks, 0) as tasks_completed
    FROM audit_section s
    LEFT JOIN (
        SELECT 
            section_id,
            COUNT(*) as total_tasks,
            COUNT(CASE WHEN answer IS NOT NULL AND answer != '' THEN 1 END) as completed_tasks
        FROM audit_item
        GROUP BY section_id
    ) task_counts ON task_counts.section_id = s.id
    WHERE s.audit_id = %s
    ORDER BY s.section_number
    """
    conn = get_connection()
    try:
        with conn.cursor(cursor_factory=psycopg2.extras.DictCursor) as cur:
            cur.execute(q, (template_id,))
            rows = cur.fetchall()
            from schemas.audits import AuditSection
            # Fix UTF-8 encoding for each row
            fixed_rows = [fix_utf8_data(dict(row)) for row in rows]
            return [AuditSection(**row) for row in fixed_rows]
    finally:
        conn.close()

def list_template_items_svc(template_id: str):
    """Get items for a template without ownership check"""
    q = '''
    SELECT i.id, i.audit_id, i.section_id, i.question_number, i.question_text, i.answer, i.answer_type, i.comments, i.is_compliant
    FROM audit_item i
    WHERE i.audit_id = %s
    ORDER BY i.question_number ASC, i.id ASC
    '''
    conn = get_connection()
    try:
        with conn.cursor(cursor_factory=psycopg2.extras.DictCursor) as cur:
            cur.execute(q, (template_id,))
            return [AuditItem(**dict(r)) for r in cur.fetchall()]
    finally:
        conn.close()
