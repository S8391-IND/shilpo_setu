"""
Database configuration and session management for Shilpo Mitro backend
Supports SQLAlchemy with SQLite/PostgreSQL, plus in-memory fallback.
"""
import os
import logging

logger = logging.getLogger(__name__)

try:
    from sqlalchemy import create_engine
    from sqlalchemy.ext.declarative import declarative_base
    from sqlalchemy.orm import sessionmaker

    DATABASE_URL = os.environ.get("DATABASE_URL", "sqlite:///./shilpo_mitro.db")
    if DATABASE_URL.startswith("postgres://"):
        DATABASE_URL = DATABASE_URL.replace("postgres://", "postgresql://", 1)

    connect_args = {"check_same_thread": False} if DATABASE_URL.startswith("sqlite") else {}
    engine = create_engine(DATABASE_URL, connect_args=connect_args)
    SessionLocal = sessionmaker(autocommit=False, autoflush=False, bind=engine)
    Base = declarative_base()
    HAS_SQLALCHEMY = True
except ImportError:
    logger.warning("SQLAlchemy not installed. Using lightweight in-memory storage fallback.")
    HAS_SQLALCHEMY = False
    engine = None
    SessionLocal = None
    class FakeBase:
        metadata = type('Metadata', (), {'create_all': lambda bind: None})()
    Base = FakeBase()

def get_db():
    """Dependency for obtaining a database session."""
    if not HAS_SQLALCHEMY or SessionLocal is None:
        yield None
        return
    db = SessionLocal()
    try:
        yield db
    finally:
        db.close()
