from fastapi import APIRouter, HTTPException
from agents.pricing_agent import PricingAgent
from api.schemas.pricing_schema import PriceSuggestionRequest, PriceSuggestionResponse, MarketComparison, CostBreakdown

router = APIRouter(prefix="/api/v1/pricing", tags=["Pricing"])
pricing_agent = PricingAgent()

@router.post("/suggest", response_model=PriceSuggestionResponse)
async def suggest_price(request: PriceSuggestionRequest):
    try:
        # Pass None for image bytes since we are handling base64 in request
        img_bytes = None
        if request.image_base64:
            import base64
            img_bytes = base64.b64decode(request.image_base64)
            
        result = await pricing_agent.suggest_price(
            image_bytes=img_bytes,
            listing_text=request.listing_text or "",
            category=request.category,
            material=request.material,
            region=request.region
        )
        return result
    except Exception as e:
        raise HTTPException(status_code=500, detail=str(e))

@router.get("/market/{category}", response_model=MarketComparison)
async def get_market_data(category: str, region: str = None):
    return pricing_agent.get_market_comparison(category, region)

@router.post("/breakdown", response_model=CostBreakdown)
async def get_breakdown(request: PriceSuggestionRequest):
    result = await pricing_agent.suggest_price(None, "", request.category, request.material, request.region)
    return result.cost_breakdown
