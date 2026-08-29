"""
=============================================================================
SHILPO MITRO BACKEND — IMAGE PROCESSING SERVICE
=============================================================================
High-Definition Image Processing Service for the Shilpo Mitro Backend.
Executes the full 8-stage AI studio enhancement pipeline.
=============================================================================
"""

import io
import os
import sys
import logging
from typing import Dict, List, Optional, Tuple, Union

# Import from image_processing_pipeline
sys.path.insert(0, os.path.abspath(os.path.join(os.path.dirname(__file__), "..", "..")))
from image_processing_pipeline.pipeline import CraftImagePipeline, ProcessedOutput

logger = logging.getLogger(__name__)

# Global singleton instance
_pipeline = CraftImagePipeline(target_max_dim=1600)


def process_product_image(image_bytes: bytes, bg_type: str = "white") -> Tuple[bytes, bytes]:
    """
    Executes full pipeline:
    Returns (original_bytes, enhanced_bytes).
    """
    try:
        output = _pipeline.process_pipeline(
            image_input=image_bytes,
            default_backdrop=bg_type,
            generate_all_variants=False,
        )
        return output.original_bytes, output.enhanced_bytes
    except Exception as e:
        logger.error(f"Error in process_product_image: {e}")
        return image_bytes, image_bytes


def generate_multiple_variants(image_bytes: bytes) -> List[Tuple[str, bytes]]:
    """
    Generates product image across all 5 backdrop variations.
    """
    try:
        output = _pipeline.process_pipeline(
            image_input=image_bytes,
            default_backdrop="white",
            generate_all_variants=True,
        )
        return list(output.backdrop_variants.items())
    except Exception as e:
        logger.error(f"Error generating variants: {e}")
        return [("white", image_bytes), ("kraft", image_bytes)]


def generate_comparison_graphic(image_bytes: bytes, bg_type: str = "white") -> bytes:
    """
    Generates side-by-side Before/After comparison image with golden divider.
    """
    try:
        output = _pipeline.process_pipeline(
            image_input=image_bytes,
            default_backdrop=bg_type,
            generate_all_variants=False,
        )
        return output.comparison_slider_bytes
    except Exception as e:
        logger.error(f"Error generating comparison: {e}")
        return image_bytes
