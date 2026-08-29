from typing import Optional
from api.schemas.pricing_schema import PriceSuggestionResponse, CostBreakdown, MarketComparison

class PricingAgent:
    def __init__(self):
        # Realistic Indian craft price data mock
        self.market_data = {
            "Textiles": {"low": 500, "average": 5000, "high": 25000},
            "Pottery": {"low": 200, "average": 1000, "high": 5000},
            "Jewelry": {"low": 300, "average": 3000, "high": 15000},
            "Woodwork": {"low": 400, "average": 2500, "high": 10000},
            "Metalwork": {"low": 500, "average": 4000, "high": 20000},
            "Painting": {"low": 300, "average": 5000, "high": 50000},
        }

    async def suggest_price(self, image_bytes: Optional[bytes], listing_text: str, category: str, material: Optional[str] = None, region: Optional[str] = None) -> PriceSuggestionResponse:
        """Heuristic-based pricing suggestion pipeline."""
        base_cat = "Textiles"  # Default fallback
        for key in self.market_data.keys():
            if key.lower() in category.lower():
                base_cat = key
                break
        
        market = self.get_market_comparison(base_cat, region)
        
        # Calculate heuristics
        base_price = market.average * 0.8
        material_cost = base_price * 0.3
        labor_cost = base_price * 0.4
        packaging = base_price * 0.05
        platform_fee = base_price * 0.05
        profit = base_price * 0.2
        
        breakdown = CostBreakdown(
            material_cost=material_cost,
            labor_cost=labor_cost,
            platform_fee=platform_fee,
            packaging_shipping=packaging,
            profit_margin=profit
        )
        
        return PriceSuggestionResponse(
            suggested_price=base_price,
            price_range_min=market.low,
            price_range_max=market.high,
            cost_breakdown=breakdown,
            market_comparison=market,
            confidence_score=0.85
        )

    def get_market_comparison(self, category: str, region: Optional[str]) -> MarketComparison:
        data = self.market_data.get(category, {"low": 100, "average": 1000, "high": 5000})
        # Add slight regional variance if provided
        multiplier = 1.1 if region and region.lower() == "urban" else 1.0
        return MarketComparison(
            low=data["low"] * multiplier,
            average=data["average"] * multiplier,
            high=data["high"] * multiplier,
            demand_trend="High"
        )
