
import os, time, hmac, base64
from datetime import datetime, timedelta
from typing import Optional, Tuple
import jwt  # PyJWT
from argon2 import PasswordHasher

JWT_SECRET = os.getenv("JWT_SECRET", "devsecret")
ACCESS_MIN  = int(os.getenv("ACCESS_TOKEN_MIN", "15"))
REFRESH_DAYS= int(os.getenv("REFRESH_TOKEN_DAYS", "7"))

ph = PasswordHasher()  # Argon2id z sensownymi domyślnymi parametrami

def hash_password(password: str) -> str:
    return ph.hash(password)

def verify_password(password: str, password_hash: str) -> bool:
    try:
        ph.verify(password_hash, password)
        return True
    except Exception:
        return False

def now_ts() -> int:
    return int(time.time())

def make_tokens(user_id: str, email: str) -> Tuple[str, str]:
    iat = now_ts()
    access = jwt.encode(
        {"sub": user_id, "email": email, "type": "access", "iat": iat, "exp": iat + ACCESS_MIN*60},
        JWT_SECRET, algorithm="HS256"
    )
    refresh = jwt.encode(
        {"sub": user_id, "type": "refresh", "iat": iat,
         "exp": iat + REFRESH_DAYS*24*3600},
        JWT_SECRET, algorithm="HS256"
    )
    return access, refresh

def decode_token(token: str) -> dict:
    return jwt.decode(token, JWT_SECRET, algorithms=["HS256"])
