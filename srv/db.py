import os
from dotenv import load_dotenv
load_dotenv()

def get_dsn() -> str:
    return os.getenv("DATABASE_URL", "postgresql://api:api_pass@db:5432/audit")
