from fastapi import APIRouter, UploadFile, File, Form, HTTPException
from typing import Optional
from api.schemas.image_schema import BackgroundType, ImageProcessResponse, ImageVariant
from services import image_service, storage_service
import base64
import uuid

router = APIRouter()

@router.post("/process", response_model=ImageProcessResponse)
async def process_image(
    file: UploadFile = File(...),
    bg_type: BackgroundType = Form(BackgroundType.WHITE)
):
    try:
        image_bytes = await file.read()
        orig_bytes, final_bytes = image_service.process_product_image(image_bytes, bg_type.value)
        
        final_b64 = base64.b64encode(final_bytes).decode("utf-8")
        
        # Optional: upload to cloud
        # public_id = str(uuid.uuid4())
        # cloud_res = storage_service.upload_image(final_bytes, "processed", public_id)
        # url = cloud_res.get("secure_url", "")
        
        return ImageProcessResponse(
            message="Image processed successfully",
            processed_image_base64=final_b64,
            variants=[]
        )
    except Exception as e:
        raise HTTPException(status_code=500, detail=str(e))

@router.post("/remove-background")
async def remove_background(file: UploadFile = File(...)):
    try:
        image_bytes = await file.read()
        transparent_img = image_service.remove_background(image_bytes)
        
        import io
        buffer = io.BytesIO()
        transparent_img.save(buffer, format="PNG")
        b64 = base64.b64encode(buffer.getvalue()).decode("utf-8")
        
        return {"processed_image_base64": b64}
    except Exception as e:
        raise HTTPException(status_code=500, detail=str(e))

@router.post("/enhance")
async def enhance_image(file: UploadFile = File(...)):
    try:
        import io
        from PIL import Image
        image_bytes = await file.read()
        img = Image.open(io.BytesIO(image_bytes)).convert("RGB")
        
        lit = image_service.correct_lighting(img)
        enhanced = image_service.enhance_quality(lit)
        
        buffer = io.BytesIO()
        enhanced.save(buffer, format="JPEG")
        b64 = base64.b64encode(buffer.getvalue()).decode("utf-8")
        
        return {"processed_image_base64": b64}
    except Exception as e:
        raise HTTPException(status_code=500, detail=str(e))

@router.post("/variants")
async def get_variants(file: UploadFile = File(...)):
    try:
        image_bytes = await file.read()
        variants_data = image_service.generate_multiple_variants(image_bytes)
        
        variants = []
        for bg, b_bytes in variants_data:
            variants.append({
                "background_type": bg,
                "image_base64": base64.b64encode(b_bytes).decode("utf-8")
            })
            
        return {"variants": variants}
    except Exception as e:
        raise HTTPException(status_code=500, detail=str(e))

@router.get("/{image_id}")
async def get_image(image_id: str):
    return {"message": "Get image details not implemented yet"}
