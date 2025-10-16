from fastapi import APIRouter
import psycopg2
from db import get_dsn


router = APIRouter(tags=["health"])


@router.get("/health", summary="Liveness probe")
def health() -> dict:
    return {"status": "ok"}


@router.get("/readiness", summary="Readiness probe (checks DB)")
def readiness() -> dict:
    db_status = "down"
    try:
        conn = psycopg2.connect(get_dsn(), connect_timeout=1)
        try:
            with conn.cursor() as cur:
                cur.execute("SELECT 1")
                cur.fetchone()
            db_status = "ok"
        finally:
            conn.close()
    except Exception:
        db_status = "down"

    overall = "ok" if db_status == "ok" else "degraded"
    return {"status": overall, "db": db_status}

