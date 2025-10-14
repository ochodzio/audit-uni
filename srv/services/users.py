import psycopg2, psycopg2.extras
from typing import Optional
from ..db import get_dsn
from ..auth.security import hash_password, verify_password

def create_user(email: str, password: str) -> str:
    pw = hash_password(password)
    q = "INSERT INTO app_user (email, password_hash) VALUES (%s, %s) RETURNING id"
    conn = psycopg2.connect(get_dsn())
    try:
        with conn:
            with conn.cursor() as cur:
                cur.execute(q, (email, pw))
                return str(cur.fetchone()[0])
    finally:
        conn.close()

def get_user_by_email(email: str):
    q = "SELECT id, email, password_hash, is_active FROM app_user WHERE email = %s"
    conn = psycopg2.connect(get_dsn())
    try:
        with conn.cursor(cursor_factory=psycopg2.extras.DictCursor) as cur:
            cur.execute(q, (email,))
            return cur.fetchone()
    finally:
        conn.close()

def check_credentials(email: str, password: str) -> Optional[str]:
    row = get_user_by_email(email)
    if not row or not row["is_active"]:
        return None
    if not verify_password(password, row["password_hash"]):
        return None
    return str(row["id"])
