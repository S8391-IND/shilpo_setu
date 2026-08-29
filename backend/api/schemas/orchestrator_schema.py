from pydantic import BaseModel
from typing import List, Optional, Dict
from api.schemas.catalog_schema import ListingGenerated
from api.schemas.pricing_schema import PriceSuggestionResponse

class FullProductProcessRequest(BaseModel):
    source_language: str
    bg_type: str = 'white'
    # audio and image are expected via multipart/form-data for endpoints, 
    # but having this as a reference or if base64 encoded.

class ProductDraft(BaseModel):
    enhanced_images: List[str]  # URLs or base64
    transcription_text: str
    transcription_language: str
    listing: ListingGenerated
    pricing: PriceSuggestionResponse

class AgentStatusResponse(BaseModel):
    status: str
    active_agents: List[str]
    details: Dict[str, str]
