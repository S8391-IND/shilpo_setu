"""
Shilpo Mitro Backend — FastAPI Application Entry Point
AI-powered artisan marketplace platform
"""

from fastapi import FastAPI
from fastapi.middleware.cors import CORSMiddleware
from contextlib import asynccontextmanager
from api.routes import (
    image_processing,
    voice_catalog,
    pricing,
    orchestrator,
    auth,
    products,
    operations
)
from db.database import Base, engine, HAS_SQLALCHEMY
import logging

logging.basicConfig(level=logging.INFO)
logger = logging.getLogger(__name__)

# Initialize DB tables if SQLAlchemy is available
if HAS_SQLALCHEMY and engine is not None:
    try:
        Base.metadata.create_all(bind=engine)
    except Exception as e:
        logger.warning(f"Could not create database tables: {e}")

@asynccontextmanager
async def lifespan(app: FastAPI):
    """Application startup and shutdown lifecycle."""
    logger.info("🚀 Starting Shilpo Mitro backend...")
    logger.info("🤖 Initializing AI Agents: Image, Catalog, Pricing, Community")
    yield
    logger.info("👋 Shutting down Shilpo Mitro backend...")


app = FastAPI(
    title="Shilpo Mitro API",
    description="AI-powered artisan marketplace — Image Enhancement, Voice Cataloging, Dynamic Pricing, Community, Heritage",
    version="1.0.0",
    lifespan=lifespan,
)

# CORS — allow Flutter app to connect
app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"],
    allow_credentials=True,
    allow_methods=["*"],
    allow_headers=["*"],
)

# Register all routers
app.include_router(auth.router)
app.include_router(products.router)
app.include_router(image_processing.router, prefix="/api/v1/images", tags=["Image Processing"])
app.include_router(voice_catalog.router, prefix="/api/v1/catalog", tags=["Voice Catalog"])
app.include_router(pricing.router, prefix="/api/v1/pricing", tags=["Dynamic Pricing"])
app.include_router(orchestrator.router, tags=["Master Orchestrator"])
app.include_router(operations.router)


@app.get("/")
async def root():
    return {
        "app": "Shilpo Mitro",
        "tagline": "হাতের काम, देश का गर्व — Handmade Pride of India",
        "version": "1.0.0",
        "status": "operational",
        "endpoints": {
            "docs": "/docs",
            "auth": "/api/v1/auth",
            "products": "/api/v1/products",
            "image_processing": "/api/v1/images",
            "voice_catalog": "/api/v1/catalog",
            "pricing": "/api/v1/pricing",
            "orchestrator": "/api/v1/product",
            "operations": "/api/v1"
        },
    }


@app.get("/health")
async def health_check():
    return {
        "status": "healthy",
        "agents": ["ImageAgent", "CatalogAgent", "PricingAgent", "CommunityAgent"],
        "database": "connected" if HAS_SQLALCHEMY else "in-memory"
    }
