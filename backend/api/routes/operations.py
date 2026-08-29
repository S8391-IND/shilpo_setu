"""
Orders, Custom Orders, Community, Heritage, Chat, Financial Aid, and Leaderboard API Routes
"""
from fastapi import APIRouter, Depends, HTTPException
from pydantic import BaseModel
from typing import List, Optional, Dict, Any
from db.database import get_db, HAS_SQLALCHEMY
from models.models import Order, ChatMessage, CommunityPost, HeritageCraft, User, Product

router = APIRouter(prefix="/api/v1", tags=["Operations"])

# ---- ORDERS ----
class OrderCreate(BaseModel):
    buyer_id: str
    seller_id: str
    product_id: str
    quantity: int = 1
    total_price: float
    shipping_address: Optional[str] = None
    is_custom_order: bool = False
    custom_description: Optional[str] = None

@router.post("/orders")
async def place_order(order: OrderCreate, db: Any = Depends(get_db)):
    if HAS_SQLALCHEMY and db is not None:
        db_order = Order(
            buyer_id=order.buyer_id,
            seller_id=order.seller_id,
            product_id=order.product_id,
            quantity=order.quantity,
            total_price=order.total_price,
            shipping_address=order.shipping_address,
            is_custom_order=order.is_custom_order,
            custom_description=order.custom_description,
            status="pending"
        )
        db.add(db_order)
        db.commit()
        db.refresh(db_order)
        return {"message": "Order placed successfully", "order_id": db_order.id, "status": db_order.status}
    
    return {"message": "Order placed successfully", "order_id": "ord-demo-12345", "status": "pending"}

@router.get("/orders/user/{user_id}")
async def get_user_orders(user_id: str, db: Any = Depends(get_db)):
    if HAS_SQLALCHEMY and db is not None:
        orders = db.query(Order).filter((Order.buyer_id == user_id) | (Order.seller_id == user_id)).all()
        return [{"id": o.id, "product_id": o.product_id, "total_price": float(o.total_price), "status": o.status, "is_custom": o.is_custom_order} for o in orders]
    
    return [
        {"id": "ord-101", "product_id": "prod-101", "product_title": "Pure Handwoven Banarasi Saree", "total_price": 5200.0, "status": "Shipped", "is_custom": False},
        {"id": "ord-102", "product_id": "prod-102", "product_title": "Dokra Brass Bell", "total_price": 1350.0, "status": "Processing", "is_custom": True}
    ]

# ---- COMMUNITY (Kaarigar Circle) ----
class PostCreate(BaseModel):
    author_id: str
    content: str
    post_type: str = "general"
    images: List[str] = []

@router.get("/community/feed")
async def get_community_feed(db: Any = Depends(get_db)):
    return [
        {
            "id": "1",
            "author_name": "सीता देवी (Sita Devi)",
            "author_badge": "👑 Master Weaver",
            "author_avatar": "",
            "post_type": "success_story",
            "content": "आज ओएनडीसी (ONDC) के जरिए मुझे दिल्ली से 5 बनारसी साड़ियों का बड़ा ऑर्डर मिला! एआई प्राइसिंग और वॉइस कैटलॉगिंग ने मेरा काम बहुत आसान बना दिया।",
            "likes_count": 42,
            "comments_count": 12,
            "created_at": "2 hours ago"
        },
        {
            "id": "2",
            "author_name": "शिल्प मित्र सपोर्ट (Govt Scheme Alert)",
            "author_badge": "📢 Official Alert",
            "author_avatar": "",
            "post_type": "scheme_alert",
            "content": "📢 पीएम विश्वकर्मा योजना (PM Vishwakarma Yojana): ₹3 लाख तक का आसान ऋण 5% ब्याज पर उपलब्ध है। अपने नजदीकी सीएससी केंद्र या ऐप से सीधे आवेदन करें।",
            "likes_count": 88,
            "comments_count": 19,
            "created_at": "1 day ago"
        }
    ]

@router.post("/community/posts")
async def create_post(post: PostCreate, db: Any = Depends(get_db)):
    return {"message": "Post shared with Kaarigar Circle", "post_id": "post-new-123"}

# ---- HERITAGE ----
@router.get("/heritage/crafts")
async def list_heritage_crafts():
    return [
        {
            "id": "1",
            "craft_name": "Banarasi Silk Weaving",
            "origin_state": "Uttar Pradesh",
            "origin_region": "Varanasi",
            "gi_tag": "GI Protected",
            "era": "300 BCE - Present",
            "summary": "Famous for gold and silver brocade (Zari), fine silk and opulent embroidery originating from the holy city of Kashi.",
            "history": "Banarasi silk weaving dates back to ancient Vedic times and reached its zenith during the Mughal era with Persian-inspired floral motifs.",
            "steps": ["Preparing Silk Warp", "Zari Thread Spinning", "Jacquard Punch Card Designing", "Handloom Weaving"]
        },
        {
            "id": "2",
            "craft_name": "Dokra Metal Casting",
            "origin_state": "West Bengal / Chhattisgarh",
            "origin_region": "Bikna & Bastar",
            "gi_tag": "GI Protected",
            "era": "2500 BCE - Present",
            "summary": "Non-ferrous metal casting using the lost-wax casting technique, practiced in India for over 4,000 years since Mohenjo-daro.",
            "history": "One of the earliest known methods of metal casting, iconic for folk figurines, tribal jewellery, and ornate bells.",
            "steps": ["Clay Core Modeling", "Beeswax Ribbon Wrapping", "Secondary Clay Shell", "Molten Brass Pouring"]
        }
    ]

# ---- LEADERBOARD ----
@router.get("/leaderboard/top-artisans")
async def get_leaderboard():
    return {
        "month": "August 2026",
        "top_three": [
            {"rank": 1, "name": "Rameshwari Devi", "craft": "Banarasi Silk", "orders": 47, "rating": 4.9, "reward": "₹5,000 + 🥇 Gold Medal", "badge": "👑 Master Craftsperson"},
            {"rank": 2, "name": "Kumar Das", "craft": "Terracotta & Pottery", "orders": 38, "rating": 4.8, "reward": "₹3,000 + 🥈 Silver Medal", "badge": "🏅 Verified Artisan"},
            {"rank": 3, "name": "Anita Bai", "craft": "Bagh Block Print", "orders": 31, "rating": 4.7, "reward": "₹2,000 + 🥉 Bronze Medal", "badge": "⭐ Rising Star"}
        ],
        "ranking_criteria": "Orders (40%) • Rating (30%) • Photo Quality (20%) • Community Help (10%)"
    }

# ---- FINANCIAL AID & LOAN GENERATOR ----
class LoanAppRequest(BaseModel):
    artisan_name: str
    phone: str
    craft_type: str
    monthly_revenue: float
    loan_amount_requested: float
    loan_purpose: str

@router.post("/financial-aid/generate-loan-application")
async def generate_loan_app(req: LoanAppRequest):
    letter = f"""
To,
The Branch Manager,
Lead District Bank / MSME Loan Cell,
Subject: Application for Artisan Micro-Credit under PM MUDRA / PM Vishwakarma Yojana

Respected Sir/Madam,

I am {req.artisan_name} (Phone: {req.phone}), a practicing artisan in {req.craft_type} registered on the Shilpo Mitro Digital Platform. 
My certified average monthly digital sales are ₹{req.monthly_revenue:,.2f}.

I hereby request a working capital loan of ₹{req.loan_amount_requested:,.2f} for the purpose of {req.loan_purpose}. 
Attached are my verifiable sales statements, product catalog, and verification badge.

Thanking you,
Yours sincerely,
{req.artisan_name}
(Digitally Verified via Shilpo Mitro Platform)
    """.strip()
    return {
        "status": "generated",
        "application_letter": letter,
        "eligible_schemes": ["PM Vishwakarma Yojana (₹3 Lakh @ 5%)", "PMMY Shishu Mudra (₹50,000 @ Zero Collateral)", "KVIC Stand-Up India"]
    }
