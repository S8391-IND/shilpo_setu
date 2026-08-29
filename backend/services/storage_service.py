import logging
from config import settings

logger = logging.getLogger(__name__)

try:
    import cloudinary
    import cloudinary.uploader
    cloudinary.config(
        cloud_name=settings.CLOUDINARY_CLOUD_NAME,
        api_key=settings.CLOUDINARY_API_KEY,
        api_secret=settings.CLOUDINARY_API_SECRET
    )
    HAS_CLOUDINARY = True
except ImportError:
    logger.warning("Cloudinary library not installed. Running in local storage fallback mode.")
    HAS_CLOUDINARY = False

def upload_image(image_bytes: bytes, folder: str, public_id: str) -> dict:
    """Upload to Cloudinary with auto-format and quality optimization."""
    if not HAS_CLOUDINARY:
        return {"secure_url": f"/static/{folder}/{public_id}.jpg", "public_id": public_id}
    try:
        result = cloudinary.uploader.upload(
            image_bytes,
            folder=folder,
            public_id=public_id,
            fetch_format="auto",
            quality="auto"
        )
        return result
    except Exception as e:
        logger.error(f"Cloudinary upload failed: {e}")
        return {}

def get_optimized_url(public_id: str, width: int = 500, quality: str = "auto") -> str:
    """Generate optimized URL for low-bandwidth delivery."""
    if not HAS_CLOUDINARY:
        return f"/static/optimized/{public_id}.jpg"
    try:
        return cloudinary.CloudinaryImage(public_id).build_url(
            width=width,
            crop="scale",
            quality=quality,
            fetch_format="auto"
        )
    except Exception:
        return f"/static/optimized/{public_id}.jpg"

def delete_image(public_id: str) -> bool:
    """Delete from Cloudinary."""
    if not HAS_CLOUDINARY:
        return True
    try:
        cloudinary.uploader.destroy(public_id)
        return True
    except Exception as e:
        logger.error(f"Cloudinary delete failed: {e}")
        return False
