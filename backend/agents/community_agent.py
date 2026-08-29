from typing import Optional, Dict, Any
from services.llm_service import LLMService
from services.bhashini_service import BhashiniService

class CommunityAgent:
    def __init__(self):
        self.llm_service = LLMService()
        self.bhashini = BhashiniService()

    async def moderate_post(self, text: str, images: Optional[list] = None) -> bool:
        """Check for inappropriate content using LLM."""
        return await self.llm_service.moderate_content(text)

    async def translate_post(self, text: str, source_lang: str, target_lang: str) -> str:
        """Translate community posts using Bhashini."""
        return await self.bhashini.translate_text(text, source_lang, target_lang)

    async def generate_scheme_alert(self, scheme_data: Dict[str, Any]) -> str:
        """Format govt scheme info into user-friendly alert."""
        # Simple template-based formatting for now
        name = scheme_data.get("name", "Government Scheme")
        desc = scheme_data.get("description", "Details not available.")
        link = scheme_data.get("link", "#")
        return f"🚨 New Scheme Alert: {name} 🚨\n\n{desc}\n\nApply here: {link}"
