import os
import psycopg2, psycopg2.extras
from dotenv import load_dotenv
load_dotenv()

def get_dsn() -> str:
    # Add proper UTF-8 encoding parameters
    base_url = os.getenv("DATABASE_URL", "postgresql://app:app_pass@db:5432/audit")
    if "?" in base_url:
        return f"{base_url}&client_encoding=utf8&connect_timeout=10"
    else:
        return f"{base_url}?client_encoding=utf8&connect_timeout=10"

def get_connection():
    """Get a PostgreSQL connection with UTF-8 encoding configured"""
    conn = psycopg2.connect(get_dsn())
    conn.set_client_encoding('UTF8')
    return conn

def fix_utf8_string(s):
    """Fix UTF-8 strings that were read as latin-1"""
    if isinstance(s, str):
        try:
            # Try to encode as latin-1 and then decode as utf-8
            return s.encode('latin-1').decode('utf-8')
        except (UnicodeEncodeError, UnicodeDecodeError):
            # If that fails, return the original string
            return s
    return s

def fix_utf8_data(data):
    """Recursively fix UTF-8 strings in data structures"""
    if isinstance(data, dict):
        return {k: fix_utf8_data(v) for k, v in data.items()}
    elif isinstance(data, list):
        return [fix_utf8_data(item) for item in data]
    elif isinstance(data, tuple):
        return tuple(fix_utf8_data(item) for item in data)
    else:
        return fix_utf8_string(data)
