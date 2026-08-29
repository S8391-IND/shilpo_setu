from pydantic import BaseModel, Field
from typing import List, Optional

class TranscriptionResult(BaseModel):
    text: str
    language: str

class ListingGenerated(BaseModel):
    title_en: str
    description_en: str
    description_native: str
    tags: List[str]
    category: str
    subcategory: str
    heritage_context: str

class CatalogResponse(BaseModel):
    transcription: TranscriptionResult
    listing: ListingGenerated

class TTSRequest(BaseModel):
    text: str
    language: str
    gender: Optional[str] = 'female'

class TTSResponse(BaseModel):
    audio_base64: str
    content_type: str = "audio/wav"
