from dataclasses import dataclass
from services.bhashini_service import BhashiniService
from services.llm_service import LLMService
from api.schemas.catalog_schema import CatalogResponse, TranscriptionResult, ListingGenerated
from typing import Optional

@dataclass
class CatalogResult:
    transcription: TranscriptionResult
    listing: ListingGenerated

class CatalogAgent:
    def __init__(self):
        self.bhashini_service = BhashiniService()
        self.llm_service = LLMService()

    async def generate(self, audio_bytes: bytes, source_language: str, image_description: Optional[str] = None) -> CatalogResult:
        # 1. Bhashini ASR
        transcription_text = await self.bhashini_service.speech_to_text(audio_bytes, source_language)
        
        # 2. Bhashini Translation (Source -> English)
        english_transcript = await self.bhashini_service.translate_text(transcription_text, source_language, "en")
        
        # 3. Gemini LLM Generation
        llm_output = await self.llm_service.generate_product_listing(english_transcript, source_language, image_description)
        
        # Parsing the LLM dictionary into the schema
        # In case the LLM returned a direct dict or a string, we assume the dict is well-formed.
        listing_model = ListingGenerated(
            title_en=llm_output.get("title_en", "Untitled Craft"),
            description_en=llm_output.get("description_en", "Beautiful crafted item."),
            description_native=llm_output.get("description_native", "Native desc"),
            tags=llm_output.get("tags", []),
            category=llm_output.get("category", "Uncategorized"),
            subcategory=llm_output.get("subcategory", "Uncategorized"),
            heritage_context=llm_output.get("heritage_context", "")
        )
        
        transcription_result = TranscriptionResult(text=transcription_text, language=source_language)
        return CatalogResult(transcription=transcription_result, listing=listing_model)

    async def read_back(self, text: str, language: str) -> bytes:
        """Generate TTS audio for seller confirmation."""
        return await self.bhashini_service.text_to_speech(text, language)
