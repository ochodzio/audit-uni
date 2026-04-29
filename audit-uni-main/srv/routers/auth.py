
from fastapi import APIRouter, HTTPException, Depends
from schemas.auth import RegisterIn, LoginIn, RefreshIn, TokenPair, UserProfile, UserProfileUpdate
from services.users import create_user, get_user_by_email, check_credentials, get_user_profile, update_user_profile
from auth.security import make_tokens, decode_token
from auth.deps import get_current_user

router = APIRouter(prefix="/auth", tags=["auth"])

@router.post("/register", response_model=TokenPair)
def register(body: RegisterIn):
    # unikalny email
    if get_user_by_email(body.email):
        raise HTTPException(409, "Email already registered")
    user_id = create_user(
        body.email, 
        body.password, 
        body.first_name, 
        body.last_name, 
        body.company, 
        body.position, 
        body.phone
    )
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
def refresh(body: RefreshIn):
    # prosty refresh bez rotacji listy odwołań
    try:
        payload = decode_token(body.refresh_token)
        if payload.get("type") != "refresh":
            raise HTTPException(401, "Invalid token type")
        user_id = payload["sub"]
        # email w access nie jest konieczny, ale przydatny:
        access, new_refresh = make_tokens(user_id, "")
        return TokenPair(access_token=access, refresh_token=new_refresh)
    except Exception:
        raise HTTPException(401, "Invalid or expired refresh token")

@router.get("/profile", response_model=UserProfile)
def get_profile(user_id: str = Depends(get_current_user)):
    res = get_user_profile(user_id)
    if not res:
        raise HTTPException(404, "User not found")
    return res

@router.patch("/profile", response_model=UserProfile)
def update_profile(profile_update: UserProfileUpdate, user_id: str = Depends(get_current_user)):
    # Convert Pydantic model to dict, excluding None values
    update_data = profile_update.dict(exclude_none=True)
    
    updated_profile = update_user_profile(user_id, update_data)
    if not updated_profile:
        raise HTTPException(404, "User not found")
    return updated_profile

@router.get("/me")
def get_current_user_id(user_id: str = Depends(get_current_user)):
    """Debug endpoint to check current user_id"""
    return {"user_id": user_id}
