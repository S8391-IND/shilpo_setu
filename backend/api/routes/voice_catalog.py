from fastapi import APIRouter, UploadFile, File, Form, HTTPException
from typing import Optional
import base64
from agents.catalog_agent import CatalogAgent
from api.schemas.catalog_schema import CatalogResponse, TTSRequest, TTSResponse, TranscriptionResult

router = APIRouter(prefix="/api/v1/catalog", tags=["Voice Catalog"])
catalog_agent = CatalogAgent()

@router.post("/process", response_model=CatalogResponse)
async def process_catalog(
    audio: UploadFile = File(...),
    source_language: str = Form(...),
    image_id: Optional[str] = Form(None)
):
    try:
        audio_bytes = await audio.read()
        result = await catalog_agent.generate(audio_bytes, source_language)
        return CatalogResponse(
            transcription=result.transcription,
            listing=result.listing
        )
    except Exception as e:
        raise HTTPException(status_code=500, detail=str(e))

@router.post("/transcribe", response_model=TranscriptionResult)
async def transcribe_only(
    audio: UploadFile = File(...),
    source_language: str = Form(...)
):
    audio_bytes = await audio.read()
    text = await catalog_agent.bhashini_service.speech_to_text(audio_bytes, source_language)
    return TranscriptionResult(text=text, language=source_language)

@router.post("/translate")
async def translate_text(text: str = Form(...), source_lang: str = Form(...), target_lang: str = Form(...)):
    result = await catalog_agent.bhashini_service.translate_text(text, source_lang, target_lang)
    return {"translated_text": result}

@router.post("/tts", response_model=TTSResponse)
async def generate_tts(request: TTSRequest):
    audio_bytes = await catalog_agent.read_back(request.text, request.language)
    b64_audio = base64.b64encode(audio_bytes).decode('utf-8')
    return TTSResponse(audio_base64=b64_audio)

@router.post("/regenerate")
async def regenerate_listing(text: str = Form(...), language: str = Form(...)):
    # Assuming text is the transcript
    from services.llm_service import LLMService
    llm = LLMService()
    listing_dict = await llm.generate_product_listing(text, language)
    return listing_dict
