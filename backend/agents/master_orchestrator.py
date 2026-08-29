from agents.image_agent import ImageAgent
from agents.catalog_agent import CatalogAgent
from agents.pricing_agent import PricingAgent
from api.schemas.orchestrator_schema import ProductDraft
import base64

class MasterOrchestrator:
    def __init__(self):
        self.image_agent = ImageAgent()
        self.catalog_agent = CatalogAgent()
        self.pricing_agent = PricingAgent()

    async def process_new_product(self, image_bytes: bytes, audio_bytes: bytes, source_language: str, bg_type: str = 'white') -> ProductDraft:
        # 1. Image Agent
        processed_image = await self.image_agent.process(image_bytes, bg_type)
        image_b64 = base64.b64encode(processed_image).decode('utf-8')
        
        # 2. Catalog Agent
        # Mock image description could be extracted using llm_service in a full implementation
        catalog_result = await self.catalog_agent.generate(audio_bytes, source_language, image_description="Beautiful artisan product")
        
        # 3. Pricing Agent
        pricing_result = await self.pricing_agent.suggest_price(
            image_bytes=processed_image,
            listing_text=catalog_result.listing.description_en,
            category=catalog_result.listing.category
        )
        
        # 4. Combine
        return ProductDraft(
            enhanced_images=[image_b64],
            transcription_text=catalog_result.transcription.text,
            transcription_language=catalog_result.transcription.language,
            listing=catalog_result.listing,
            pricing=pricing_result
        )

    async def reprocess_image(self, image_bytes: bytes, bg_type: str) -> bytes:
        return await self.image_agent.process(image_bytes, bg_type)

    async def regenerate_listing(self, audio_bytes: bytes, language: str) -> dict:
        result = await self.catalog_agent.generate(audio_bytes, language)
        return {"transcription": result.transcription, "listing": result.listing}

    async def get_agent_status(self) -> dict:
        return {
            "status": "healthy",
            "active_agents": ["ImageAgent", "CatalogAgent", "PricingAgent", "CommunityAgent"],
            "details": {"system": "Operational"}
        }
