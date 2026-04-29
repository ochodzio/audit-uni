from fastapi import Depends, HTTPException, Header
from typing import Optional
from auth.security import decode_token

def get_current_user(authorization: Optional[str] = Header(None)) -> str:
    # oczekuje "Authorization: Bearer <token>"
    if not authorization or not authorization.lower().startswith("bearer "):
        raise HTTPException(401, "Missing bearer token")
    token = authorization.split(" ", 1)[1].strip()
    try:
        payload = decode_token(token)
        if payload.get("type") != "access":
            raise HTTPException(401, "Invalid token type")
        return payload["sub"]  # user_id
    except Exception:
        raise HTTPException(401, "Invalid or expired token")
