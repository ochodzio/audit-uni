import psycopg2, psycopg2.extras
from typing import Dict, List, Any
from datetime import datetime
from db import get_connection, fix_utf8_data

def generate_audit_report_svc(audit_id: str, user_id: str) -> Dict[str, Any]:
    """Generate a comprehensive audit report with answers summary"""
    
    # Get audit basic info
    audit_query = """
    SELECT id, title, location, started_at, finished_at, created_at
    FROM audit 
    WHERE id = %s AND owner_id = %s
    """
    
    # Get sections with progress
    sections_query = """
    SELECT 
        s.id,
        s.section_number,
        s.title,
        s.description,
        s.is_completed,
        COUNT(i.*) as total_questions,
        COUNT(CASE WHEN i.answer IS NOT NULL AND i.answer != '' THEN 1 END) as answered_questions,
        COUNT(CASE WHEN i.answer = 'Tak' THEN 1 END) as yes_answers,
        COUNT(CASE WHEN i.answer = 'Nie' THEN 1 END) as no_answers
    FROM audit_section s
    LEFT JOIN audit_item i ON s.id = i.section_id
    WHERE s.audit_id = %s
    GROUP BY s.id, s.section_number, s.title, s.description, s.is_completed
    ORDER BY s.section_number
    """
    
    # Get detailed answers
    answers_query = """
    SELECT 
        s.section_number,
        s.title as section_title,
        i.question_text,
        i.answer,
        i.comments
    FROM audit_item i
    JOIN audit_section s ON i.section_id = s.id
    WHERE i.audit_id = %s AND i.answer IS NOT NULL AND i.answer != ''
    ORDER BY s.section_number, i.id
    """
    
    conn = get_connection()
    try:
        with conn.cursor(cursor_factory=psycopg2.extras.DictCursor) as cur:
            # Get audit info
            cur.execute(audit_query, (audit_id, user_id))
            audit_row = cur.fetchone()
            
            if not audit_row:
                raise Exception("Audit not found or access denied")
            
            try:
                audit_dict = dict(audit_row)
                audit_info = fix_utf8_data(audit_dict)
            except Exception as e:
                raise Exception(f"Error processing audit data: {e}")
            
            # Convert datetime to string
            if audit_info.get('started_at'):
                audit_info['started_at'] = audit_info['started_at'].isoformat()
            if audit_info.get('finished_at'):
                audit_info['finished_at'] = audit_info['finished_at'].isoformat()
            if audit_info.get('created_at'):
                audit_info['created_at'] = audit_info['created_at'].isoformat()
            
            # Get sections summary
            cur.execute(sections_query, (audit_id,))
            sections_rows = cur.fetchall()
            sections_summary = [fix_utf8_data(dict(row)) for row in sections_rows]
            
            # Get detailed answers
            cur.execute(answers_query, (audit_id,))
            answers_rows = cur.fetchall()
            detailed_answers = [fix_utf8_data(dict(row)) for row in answers_rows]
            
            # Calculate overall statistics
            total_questions = sum(s['total_questions'] for s in sections_summary)
            total_answered = sum(s['answered_questions'] for s in sections_summary)
            total_yes = sum(s['yes_answers'] for s in sections_summary)
            total_no = sum(s['no_answers'] for s in sections_summary)
            
            completion_percentage = (total_answered / total_questions * 100) if total_questions > 0 else 0
            compliance_percentage = (total_yes / total_answered * 100) if total_answered > 0 else 0
            
            report = {
                'audit_info': audit_info,
                'statistics': {
                    'total_questions': total_questions,
                    'answered_questions': total_answered,
                    'unanswered_questions': total_questions - total_answered,
                    'yes_answers': total_yes,
                    'no_answers': total_no,
                    'completion_percentage': round(completion_percentage, 1),
                    'compliance_percentage': round(compliance_percentage, 1)
                },
                'sections_summary': sections_summary,
                'detailed_answers': detailed_answers,
                'generated_at': datetime.now().isoformat()
            }
            
            return report
            
    finally:
        conn.close()