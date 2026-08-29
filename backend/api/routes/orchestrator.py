from fastapi import APIRouter, UploadFile, File, Form, HTTPException
from typing import Optional
from agents.master_orchestrator import MasterOrchestrator
from api.schemas.orchestrator_schema import ProductDraft, AgentStatusResponse

router = APIRouter(prefix="/api/v1/product", tags=["Orchestrator"])
orchestrator = MasterOrchestrator()

@router.post("/process-full", response_model=ProductDraft)
async def process_full_product(
    image: UploadFile = File(...),
    audio: UploadFile = File(...),
    source_language: str = Form(...),
    bg_type: str = Form("white")
):
    try:
        image_bytes = await image.read()
        audio_bytes = await audio.read()
        
        draft = await orchestrator.process_new_product(
            image_bytes=image_bytes,
            audio_bytes=audio_bytes,
            source_language=source_language,
            bg_type=bg_type
        )
        return draft
    except Exception as e:
        raise HTTPException(status_code=500, detail=str(e))

@router.get("/status", response_model=AgentStatusResponse)
async def get_system_status():
    status = await orchestrator.get_agent_status()
    return AgentStatusResponse(**status)
