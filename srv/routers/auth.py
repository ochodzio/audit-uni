
from fastapi import APIRouter, HTTPException
from ..schemas.auth import RegisterIn, LoginIn, TokenPair
from ..services.users import create_user, get_user_by_email, check_credentials
from ..auth.security import make_tokens

router = APIRouter(prefix="/auth", tags=["auth"])

@router.post("/register", response_model=TokenPair)
def register(body: RegisterIn):
    # unikalny email
    if get_user_by_email(body.email):
        raise HTTPException(409, "Email already registered")
    user_id = create_user(body.email, body.password)
    access, refresh = make_tokens(user_id, body.email)
    return TokenPair(access_token=access, refresh_token=refresh)

@router.post("/login", response_model=TokenPair)
def login(body: LoginIn):
    user_id = check_credentials(body.email, body.password)
    if not user_id:
        raise HTTPException(401, "Invalid credentials")
    access, refresh = make_tokens(user_id, body.email)
    return TokenPair(access_token=access, refresh_token=refresh)

@router.post("/refresh", response_model=TokenPair)
def refresh(refresh_token: str):
    # prosty refresh bez rotacji listy odwołań
    from ..auth.security import decode_token
    try:
        payload = decode_token(refresh_token)
        if payload.get("type") != "refresh":
            raise HTTPException(401, "Invalid token type")
        user_id = payload["sub"]
        # email w access nie jest konieczny, ale przydatny:
        access, new_refresh = make_tokens(user_id, "")
        return TokenPair(access_token=access, refresh_token=new_refresh)
    except Exception:
        raise HTTPException(401, "Invalid or expired refresh token")
