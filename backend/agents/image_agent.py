import base64
from typing import List

class ImageAgent:
    def __init__(self):
        pass

    async def process(self, image_bytes: bytes, bg_type: str) -> bytes:
        """Enhances image and replaces background."""
        # Mocking an image service call
        # image_service.process_image(image_bytes, bg_type)
        return image_bytes

    async def generate_variants(self, image_bytes: bytes) -> List[bytes]:
        """Generates multiple background variants."""
        return [image_bytes, image_bytes]  # Mock returning variants
