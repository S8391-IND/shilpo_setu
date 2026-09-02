"""
=============================================================================
SHILPO MITRO — STANDALONE IMAGE PROCESSING API SERVICE  (fixed)
=============================================================================
FastAPI Microservice specifically for handicraft image enhancement.
Endpoints:
  - POST /api/v1/process-image       (Full enhancement pipeline + variants)
  - POST /api/v1/validate-capture    (Check blur/lighting before upload)
  - POST /api/v1/remove-background   (Extract transparent PNG)
  - POST /api/v1/comparison-slider   (Generate side-by-side graphic)
  - GET  /health                     (Service health & engine diagnostics)

Fixes applied vs. the original file:
  - Added the missing `Union` import (the original referenced
    Dict[str, Union[str, int, float, bool]] without importing Union,
    which raised a NameError on startup).
  - Implemented POST /api/v1/comparison-slider, which was documented
    in the module docstring but never actually defined as a route.
=============================================================================
"""

import base64
import io
import logging
from typing import Dict, Union
from fastapi import FastAPI, File, Form, UploadFile, HTTPException
from fastapi.middleware.cors import CORSMiddleware
from fastapi.responses import Response, JSONResponse
from pydantic import BaseModel

import sys
import os

# Add directory and image_processing_pipeline to sys.path
current_dir = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, current_dir)
sys.path.insert(0, os.path.join(current_dir, "image_processing_pipeline"))

try:
    from pipeline import CraftImagePipeline
except ImportError:
    from .pipeline import CraftImagePipeline

try:
    from capture_guide import CameraQualityValidator
except ImportError:
    try:
        from image_processing_pipeline.capture_guide import CameraQualityValidator
    except ImportError:
        from .capture_guide import CameraQualityValidator

logger = logging.getLogger("ImageAPI")
app = FastAPI(
    title="Shilpo Mitro Image Processing API",
    description="High-Definition AI Studio Enhancement Pipeline for Indian Handicrafts",
    version="1.0.1",
)

app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"],
    allow_credentials=True,
    allow_methods=["*"],
    allow_headers=["*"],
)

pipeline = CraftImagePipeline()


class ProcessResponse(BaseModel):
    status: str
    original_base64: str
    enhanced_base64: str
    transparent_png_base64: str
    comparison_slider_base64: str
    backdrop: str
    variants: Dict[str, str]
    metadata: Dict[str, Union[str, int, float, bool]]


@app.get("/health")
def health_check():
    return {
        "status": "online",
        "service": "Shilpo Mitro Image Processing Engine",
        "supported_backdrops": list(CraftImagePipeline.BACKDROP_PRESETS.keys()),
    }


@app.post("/api/v1/process-image")
async def process_image(
    file: UploadFile = File(...),
    backdrop: str = Form("white"),
    generate_variants: bool = Form(True),
):
    """
    Process raw artisan photo through the complete 8-stage pipeline.
    """
    try:
        raw_bytes = await file.read()
        if not raw_bytes:
            raise HTTPException(status_code=400, detail="Empty image file received.")

        result = pipeline.process_pipeline(
            image_input=raw_bytes,
            default_backdrop=backdrop,
            generate_all_variants=generate_variants,
        )

        variants_b64 = {
            k: base64.b64encode(v).decode("utf-8") for k, v in result.backdrop_variants.items()
        }

        return JSONResponse(
            content={
                "status": "success",
                "original_base64": base64.b64encode(result.original_bytes).decode("utf-8"),
                "enhanced_base64": base64.b64encode(result.enhanced_bytes).decode("utf-8"),
                "transparent_png_base64": base64.b64encode(result.transparent_png_bytes).decode("utf-8"),
                "comparison_slider_base64": base64.b64encode(result.comparison_slider_bytes).decode("utf-8"),
                "backdrop": backdrop,
                "variants": variants_b64,
                "metadata": result.metadata,
            }
        )
    except HTTPException:
        raise
    except Exception as e:
        logger.error(f"Error processing image: {e}")
        raise HTTPException(status_code=500, detail=str(e))


@app.post("/api/v1/validate-capture")
async def validate_capture(
    file: UploadFile = File(...),
    craft_category: str = Form("pottery"),
):
    """
    Audit photo sharpness and lighting before sending to full pipeline.
    """
    raw_bytes = await file.read()
    if not raw_bytes:
        raise HTTPException(status_code=400, detail="Empty image file received.")
    audit = CameraQualityValidator.generate_capture_audit(raw_bytes, craft_category)
    return audit


@app.post("/api/v1/remove-background")
async def remove_bg_only(file: UploadFile = File(...)):
    """
    Extracts transparent PNG with alpha channel.
    """
    try:
        raw_bytes = await file.read()
        if not raw_bytes:
            raise HTTPException(status_code=400, detail="Empty image file received.")

        raw_img = pipeline.load_and_normalize(raw_bytes)
        segmented = pipeline.remove_background(raw_img)
        framed = pipeline.auto_crop_and_center(segmented)

        buf = io.BytesIO()
        framed.save(buf, format="PNG")
        return Response(content=buf.getvalue(), media_type="image/png")
    except HTTPException:
        raise
    except Exception as e:
        logger.error(f"Error removing background: {e}")
        raise HTTPException(status_code=500, detail=str(e))


@app.post("/api/v1/comparison-slider")
async def comparison_slider(
    file: UploadFile = File(...),
    backdrop: str = Form("white"),
):
    """
    Runs the full enhancement pipeline (without generating all backdrop
    variants, for speed) and returns just the before/after comparison
    graphic as a JPEG. Documented in the module header but previously
    missing from the route table.
    """
    try:
        raw_bytes = await file.read()
        if not raw_bytes:
            raise HTTPException(status_code=400, detail="Empty image file received.")

        result = pipeline.process_pipeline(
            image_input=raw_bytes,
            default_backdrop=backdrop,
            generate_all_variants=False,
        )
        return Response(content=result.comparison_slider_bytes, media_type="image/jpeg")
    except HTTPException:
        raise
    except Exception as e:
        logger.error(f"Error generating comparison slider: {e}")
        raise HTTPException(status_code=500, detail=str(e))


if __name__ == "__main__":
    import uvicorn
    uvicorn.run(app, host="0.0.0.0", port=8000)
