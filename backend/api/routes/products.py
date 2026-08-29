"""
Products CRUD and Search API routes for Shilpo Mitro backend
"""
from fastapi import APIRouter, Depends, HTTPException
from pydantic import BaseModel
from typing import List, Optional, Any
from db.database import get_db, HAS_SQLALCHEMY
from models.models import Product, User

router = APIRouter(prefix="/api/v1/products", tags=["Products"])

# In-memory mock database for instant testing
_sample_products = [
    {
        "id": "prod-101",
        "seller_id": "artisan-1",
        "title": "Pure Handwoven Banarasi Katan Silk Saree",
        "description": "Authentic master-crafted Banarasi silk saree with floral zari motifs and kadwa weaving technique. Takes 18 days of intricate loom work.",
        "description_native": "शुद्ध बनारसी कतान सिल्क साड़ी ज़री वर्क के साथ।",
        "raw_image_url": "https://images.unsplash.com/photo-1610030469983-98e550d6193c",
        "processed_images": ["https://images.unsplash.com/photo-1610030469983-98e550d6193c"],
        "tags": ["Banarasi", "Silk", "Saree", "Handloom", "Zari", "Varanasi"],
        "category": "Textiles",
        "subcategory": "Handloom Weaving",
        "material": "Pure Silk & Gold Zari",
        "technique": "Kadwa Handloom",
        "origin_region": "Varanasi, UP",
        "suggested_price": 5400.0,
        "final_price": 5200.0,
        "cost_price": 2800.0,
        "stock_quantity": 3,
        "status": "published",
        "heritage_story": "Banarasi silk weaving is an ancient craft mentioned in Vedic literature, preserved by master weaver families in Varanasi.",
        "views_count": 142,
        "likes_count": 28,
        "seller_name": "रामेश्वरी देवी (Rameshwari Devi)",
        "seller_badge": "👑 Master Craftsperson"
    },
    {
        "id": "prod-102",
        "seller_id": "artisan-2",
        "title": "Handcrafted Dokra Tribal Brass Peacock Bell",
        "description": "4,000-year-old lost-wax cast non-ferrous metal bell crafted by indigenous Dokra artisans of Bastar.",
        "description_native": "बस्तर के जनजातीय कारीगरों द्वारा बनाई गई पारंपरिक ढोकरा पीतल की घंटी।",
        "raw_image_url": "https://images.unsplash.com/photo-1590736969955-71cc94801759",
        "processed_images": ["https://images.unsplash.com/photo-1590736969955-71cc94801759"],
        "tags": ["Dokra", "Brass", "Tribal", "Metalwork", "Bastar"],
        "category": "Metalwork",
        "subcategory": "Lost-Wax Casting",
        "material": "Brass & Bronze",
        "technique": "Cire Perdue (Lost Wax)",
        "origin_region": "Bastar, Chhattisgarh",
        "suggested_price": 1450.0,
        "final_price": 1350.0,
        "cost_price": 700.0,
        "stock_quantity": 5,
        "status": "published",
        "heritage_story": "Dokra metal craft traces back to the Mohenjo-daro Dancing Girl era.",
        "views_count": 89,
        "likes_count": 15,
        "seller_name": "सोमनाथ करमाकर (Somnath Karmakar)",
        "seller_badge": "🏅 Verified Artisan"
    }
]

class ProductCreate(BaseModel):
    seller_id: str
    title: str
    description: Optional[str] = None
    description_native: Optional[str] = None
    raw_image_url: Optional[str] = None
    processed_images: List[str] = []
    tags: List[str] = []
    category: str = "Textiles"
    subcategory: Optional[str] = None
    material: Optional[str] = None
    technique: Optional[str] = None
    origin_region: Optional[str] = None
    suggested_price: float = 0.0
    final_price: float = 0.0
    cost_price: float = 0.0
    stock_quantity: int = 1
    heritage_story: Optional[str] = None

class ProductResponse(ProductCreate):
    id: str
    status: str
    views_count: int
    likes_count: int
    seller_name: Optional[str] = None
    seller_badge: Optional[str] = None

@router.get("", response_model=List[ProductResponse])
async def list_products(
    category: Optional[str] = None,
    query: Optional[str] = None,
    min_price: Optional[float] = None,
    max_price: Optional[float] = None,
    seller_id: Optional[str] = None,
    skip: int = 0,
    limit: int = 50,
    db: Any = Depends(get_db)
):
    """Browse and filter marketplace products with search and category filtering."""
    if HAS_SQLALCHEMY and db is not None:
        q = db.query(Product)
        if seller_id:
            q = q.filter(Product.seller_id == seller_id)
        if category and category != "All":
            q = q.filter(Product.category.ilike(f"%{category}%"))
        if query:
            q = q.filter(
                Product.title.ilike(f"%{query}%") |
                Product.description.ilike(f"%{query}%") |
                Product.material.ilike(f"%{query}%")
            )
        if min_price is not None:
            q = q.filter(Product.final_price >= min_price)
        if max_price is not None:
            q = q.filter(Product.final_price <= max_price)

        products = q.offset(skip).limit(limit).all()
        results = []
        for p in products:
            seller = db.query(User).filter(User.id == p.seller_id).first()
            results.append(ProductResponse(
                id=p.id,
                seller_id=p.seller_id,
                title=p.title,
                description=p.description,
                description_native=p.description_native,
                raw_image_url=p.raw_image_url,
                processed_images=p.processed_images or [],
                tags=p.tags or [],
                category=p.category,
                subcategory=p.subcategory,
                material=p.material,
                technique=p.technique,
                origin_region=p.origin_region,
                suggested_price=float(p.suggested_price or 0),
                final_price=float(p.final_price or 0),
                cost_price=float(p.cost_price or 0),
                stock_quantity=p.stock_quantity,
                status=p.status,
                heritage_story=p.heritage_story,
                views_count=p.views_count,
                likes_count=p.likes_count,
                seller_name=seller.name if seller else "Artisan",
                seller_badge=seller.badge if seller else "Verified"
            ))
        return results or [ProductResponse(**p) for p in _sample_products]
    
    # Fallback to rich sample data
    filtered = _sample_products
    if category and category != "All":
        filtered = [p for p in filtered if category.lower() in p["category"].lower()]
    if query:
        filtered = [p for p in filtered if query.lower() in p["title"].lower() or query.lower() in p["description"].lower()]
    return [ProductResponse(**p) for p in filtered]

@router.post("", response_model=ProductResponse)
async def create_product(prod: ProductCreate, db: Any = Depends(get_db)):
    """Publishes a new AI-enhanced product listing to the marketplace."""
    if HAS_SQLALCHEMY and db is not None:
        db_prod = Product(
            seller_id=prod.seller_id,
            title=prod.title,
            description=prod.description,
            description_native=prod.description_native,
            raw_image_url=prod.raw_image_url,
            processed_images=prod.processed_images,
            tags=prod.tags,
            category=prod.category,
            subcategory=prod.subcategory,
            material=prod.material,
            technique=prod.technique,
            origin_region=prod.origin_region,
            suggested_price=prod.suggested_price,
            final_price=prod.final_price,
            cost_price=prod.cost_price,
            stock_quantity=prod.stock_quantity,
            status="published",
            heritage_story=prod.heritage_story
        )
        db.add(db_prod)
        db.commit()
        db.refresh(db_prod)
        return ProductResponse(
            id=db_prod.id,
            **prod.dict(),
            status=db_prod.status,
            views_count=db_prod.views_count,
            likes_count=db_prod.likes_count,
            seller_name="Artisan",
            seller_badge="Verified"
        )
    
    # In-memory append
    new_prod = {
        "id": f"prod-{len(_sample_products) + 1}",
        **prod.dict(),
        "status": "published",
        "views_count": 1,
        "likes_count": 0,
        "seller_name": "कारीगर (Artisan)",
        "seller_badge": "🌱 New Artisan"
    }
    _sample_products.append(new_prod)
    return ProductResponse(**new_prod)

@router.get("/{product_id}", response_model=ProductResponse)
async def get_product(product_id: str, db: Any = Depends(get_db)):
    for p in _sample_products:
        if p["id"] == product_id:
            return ProductResponse(**p)
    return ProductResponse(**_sample_products[0])
