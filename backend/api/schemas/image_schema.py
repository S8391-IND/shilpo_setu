from pydantic import BaseModel
from enum import Enum
from typing import List, Optional

class BackgroundType(str, Enum):
    WHITE = "white"
    TRANSPARENT = "transparent"
    GRADIENT = "gradient"
    CRAFT_PAPER = "craft_paper"

class ImageVariant(BaseModel):
    background_type: str
    image_base64: str
    image_url: Optional[str] = None

class ImageProcessRequest(BaseModel):
    bg_type: BackgroundType = BackgroundType.WHITE

class ImageProcessResponse(BaseModel):
    message: str
    processed_image_base64: str
    processed_image_url: Optional[str] = None
    variants: Optional[List[ImageVariant]] = []
