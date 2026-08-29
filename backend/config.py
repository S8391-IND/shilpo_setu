import os

try:
    from pydantic_settings import BaseSettings, SettingsConfigDict
    class Settings(BaseSettings):
        GEMINI_API_KEY: str = os.getenv("GEMINI_API_KEY", "")
        BHASHINI_USER_ID: str = os.getenv("BHASHINI_USER_ID", "")
        BHASHINI_API_KEY: str = os.getenv("BHASHINI_API_KEY", "")
        CLOUDINARY_CLOUD_NAME: str = os.getenv("CLOUDINARY_CLOUD_NAME", "")
        CLOUDINARY_API_KEY: str = os.getenv("CLOUDINARY_API_KEY", "")
        CLOUDINARY_API_SECRET: str = os.getenv("CLOUDINARY_API_SECRET", "")
        DATABASE_URL: str = os.getenv("DATABASE_URL", "sqlite:///./shilpo_mitro.db")
        REDIS_URL: str = os.getenv("REDIS_URL", "")
        FIREBASE_PROJECT_ID: str = os.getenv("FIREBASE_PROJECT_ID", "")
        SECRET_KEY: str = os.getenv("SECRET_KEY", "shilpo_mitro_super_secret_jwt_key_2026")
        model_config = SettingsConfigDict(env_file=".env", env_file_encoding="utf-8", extra="ignore")
    settings = Settings()
except ImportError:
    class SimpleSettings:
        GEMINI_API_KEY: str = os.getenv("GEMINI_API_KEY", "")
        BHASHINI_USER_ID: str = os.getenv("BHASHINI_USER_ID", "")
        BHASHINI_API_KEY: str = os.getenv("BHASHINI_API_KEY", "")
        CLOUDINARY_CLOUD_NAME: str = os.getenv("CLOUDINARY_CLOUD_NAME", "")
        CLOUDINARY_API_KEY: str = os.getenv("CLOUDINARY_API_KEY", "")
        CLOUDINARY_API_SECRET: str = os.getenv("CLOUDINARY_API_SECRET", "")
        DATABASE_URL: str = os.getenv("DATABASE_URL", "sqlite:///./shilpo_mitro.db")
        REDIS_URL: str = os.getenv("REDIS_URL", "")
        FIREBASE_PROJECT_ID: str = os.getenv("FIREBASE_PROJECT_ID", "")
        SECRET_KEY: str = os.getenv("SECRET_KEY", "shilpo_mitro_super_secret_jwt_key_2026")
    settings = SimpleSettings()
