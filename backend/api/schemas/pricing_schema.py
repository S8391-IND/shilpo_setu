from pydantic import BaseModel
from typing import Optional

class CostBreakdown(BaseModel):
    material_cost: float
    labor_cost: float
    platform_fee: float
    packaging_shipping: float
    profit_margin: float

class MarketComparison(BaseModel):
    low: float
    average: float
    high: float
    demand_trend: str

class PriceSuggestionRequest(BaseModel):
    category: str
    material: Optional[str] = None
    region: Optional[str] = None
    listing_text: Optional[str] = None
    image_base64: Optional[str] = None

class PriceSuggestionResponse(BaseModel):
    suggested_price: float
    price_range_min: float
    price_range_max: float
    cost_breakdown: CostBreakdown
    market_comparison: MarketComparison
    confidence_score: float
