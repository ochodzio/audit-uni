import psycopg2, psycopg2.extras
from typing import Optional
from db import get_dsn, get_connection, fix_utf8_data
from auth.security import hash_password, verify_password

def create_user(email: str, password: str, first_name: str = None, last_name: str = None, 
                company: str = None, position: str = None, phone: str = None) -> str:
    pw = hash_password(password)
    q = """INSERT INTO app_user (email, password_hash, first_name, last_name, company, position, phone) 
           VALUES (%s, %s, %s, %s, %s, %s, %s) RETURNING id"""
    conn = get_connection()
    try:
        with conn:
            with conn.cursor() as cur:
                cur.execute(q, (email, pw, first_name, last_name, company, position, phone))
                return str(cur.fetchone()[0])
    finally:
        conn.close()

def get_user_by_email(email: str):
    q = "SELECT id, email, password_hash, is_active FROM app_user WHERE email = %s"
    conn = get_connection()
    try:
        with conn.cursor(cursor_factory=psycopg2.extras.DictCursor) as cur:
            cur.execute(q, (email,))
            row = cur.fetchone()
            if row:
                return fix_utf8_data(dict(row))
            return None
    finally:
        conn.close()

def get_user_profile(user_id: str):
    q = """SELECT id, email, first_name, last_name, company, position, phone, created_at 
           FROM app_user WHERE id = %s AND is_active = true"""
    conn = get_connection()
    try:
        with conn.cursor(cursor_factory=psycopg2.extras.DictCursor) as cur:
            cur.execute(q, (user_id,))
            row = cur.fetchone()
            if row:
                # Fix UTF-8 encoding for user profile data
                profile_data = fix_utf8_data(dict(row))
                # Convert datetime to string
                if profile_data.get('created_at'):
                    profile_data['created_at'] = profile_data['created_at'].isoformat()
                return profile_data
            return None
    finally:
        conn.close()

def check_credentials(email: str, password: str) -> Optional[str]:
    row = get_user_by_email(email)
    if not row or not row["is_active"]:
        return None
    if not verify_password(password, row["password_hash"]):
        return None
    return str(row["id"])

def update_user_profile(user_id: str, profile_update: dict):
    """Update user profile with provided fields"""
    # Build dynamic query based on provided fields
    update_fields = []
    values = []
    
    for field, value in profile_update.items():
        if value is not None:
            update_fields.append(f"{field} = %s")
            values.append(value)
    
    if not update_fields:
        return get_user_profile(user_id)  # Return current profile if no updates
    
    values.append(user_id)  # Add user_id for WHERE clause
    
    query = f"""
        UPDATE app_user 
        SET {', '.join(update_fields)}
        WHERE id = %s AND is_active = true
        RETURNING id
    """
    
    conn = get_connection()
    try:
        with conn:
            with conn.cursor() as cur:
                cur.execute(query, values)
                if cur.fetchone():
                    return get_user_profile(user_id)
                return None
    finally:
        conn.close()
