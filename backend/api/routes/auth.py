"""
Authentication API routes for Shilpo Mitro backend
"""
from fastapi import APIRouter, Depends, HTTPException
from pydantic import BaseModel
from typing import Optional, Any
from db.database import get_db, Base, engine, HAS_SQLALCHEMY
from models.models import User

# In-memory store fallback
_users_db = {}

router = APIRouter(prefix="/api/v1/auth", tags=["Authentication"])

class SendOTPRequest(BaseModel):
    phone: str
    role: str = "seller"

class VerifyOTPRequest(BaseModel):
    phone: str
    otp: str
    role: str = "seller"
    name: Optional[str] = None
    craft_type: Optional[str] = None
    region: Optional[str] = None
    state: Optional[str] = None

class AuthResponse(BaseModel):
    token: str
    user_id: str
    name: str
    role: str
    phone: str
    badge: Optional[str] = None
    is_verified: bool = False

@router.post("/send-otp")
async def send_otp(req: SendOTPRequest):
    """Simulates sending a 6-digit OTP to the artisan/buyer's phone."""
    return {
        "message": f"OTP sent successfully to {req.phone}",
        "otp_debug": "123456",
        "expires_in_seconds": 300
    }

@router.post("/verify-otp", response_model=AuthResponse)
async def verify_otp(req: VerifyOTPRequest, db: Any = Depends(get_db)):
    """Verifies OTP and logs in or creates user account."""
    if req.otp != "123456" and len(req.otp) != 6:
        raise HTTPException(status_code=400, detail="Invalid OTP code.")
    
    if HAS_SQLALCHEMY and db is not None:
        user = db.query(User).filter(User.phone == req.phone).first()
        if not user:
            user = User(
                name=req.name or ("कारीगर (Artisan)" if req.role == "seller" else "क्रेता (Buyer)"),
                phone=req.phone,
                role=req.role,
                craft_type=req.craft_type or ("Weaving" if req.role == "seller" else None),
                region=req.region or "Varanasi",
                state=req.state or "Uttar Pradesh",
                badge="🌱 New Artisan" if req.role == "seller" else "Customer"
            )
            db.add(user)
            db.commit()
            db.refresh(user)
    else:
        if req.phone in _users_db:
            user = _users_db[req.phone]
        else:
            user = User(
                name=req.name or ("कारीगर (Artisan)" if req.role == "seller" else "क्रेता (Buyer)"),
                phone=req.phone,
                role=req.role,
                craft_type=req.craft_type or "Weaving",
                region=req.region or "Varanasi",
                state=req.state or "Uttar Pradesh",
                badge="🌱 New Artisan"
            )
            _users_db[req.phone] = user

    return AuthResponse(
        token=f"shilpo_token_{user.id}",
        user_id=user.id,
        name=user.name,
        role=user.role,
        phone=user.phone,
        badge=user.badge,
        is_verified=getattr(user, 'is_verified', False)
    )
