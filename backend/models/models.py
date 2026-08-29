"""
Data Models for Shilpo Mitro Backend
Supports SQLAlchemy ORM when available, and standard classes when running without ORM.
"""
import uuid
from datetime import datetime
from db.database import Base, HAS_SQLALCHEMY

def generate_uuid():
    return str(uuid.uuid4())

if HAS_SQLALCHEMY:
    from sqlalchemy import (
        Column, String, Text, Numeric, Integer, Boolean, DateTime, ForeignKey, JSON
    )
    from sqlalchemy.orm import relationship

    class User(Base):
        __tablename__ = "users"
        id = Column(String(36), primary_key=True, default=generate_uuid)
        name = Column(String(255), nullable=False)
        phone = Column(String(20), unique=True, index=True, nullable=False)
        email = Column(String(255), nullable=True)
        role = Column(String(20), default="seller")
        language_pref = Column(String(10), default="hi")
        avatar_url = Column(Text, nullable=True)
        bio = Column(Text, nullable=True)
        craft_type = Column(String(100), nullable=True)
        region = Column(String(100), nullable=True)
        state = Column(String(100), nullable=True)
        govt_scheme_id = Column(String(100), nullable=True)
        is_verified = Column(Boolean, default=False)
        badge = Column(String(50), default="🌱 New Artisan")
        created_at = Column(DateTime, default=datetime.utcnow)
        products = relationship("Product", back_populates="seller")
        posts = relationship("CommunityPost", back_populates="author")

    class Product(Base):
        __tablename__ = "products"
        id = Column(String(36), primary_key=True, default=generate_uuid)
        seller_id = Column(String(36), ForeignKey("users.id"), nullable=False)
        title = Column(String(500), nullable=False)
        description = Column(Text, nullable=True)
        description_native = Column(Text, nullable=True)
        raw_image_url = Column(Text, nullable=True)
        processed_images = Column(JSON, default=list)
        raw_audio_url = Column(Text, nullable=True)
        tags = Column(JSON, default=list)
        category = Column(String(100), default="Textiles")
        subcategory = Column(String(100), nullable=True)
        material = Column(String(200), nullable=True)
        technique = Column(String(200), nullable=True)
        origin_region = Column(String(100), nullable=True)
        suggested_price = Column(Numeric(10, 2), default=0.0)
        final_price = Column(Numeric(10, 2), default=0.0)
        cost_price = Column(Numeric(10, 2), default=0.0)
        currency = Column(String(5), default="INR")
        stock_quantity = Column(Integer, default=1)
        status = Column(String(20), default="published")
        heritage_story = Column(Text, nullable=True)
        views_count = Column(Integer, default=0)
        likes_count = Column(Integer, default=0)
        created_at = Column(DateTime, default=datetime.utcnow)
        seller = relationship("User", back_populates="products")

    class Order(Base):
        __tablename__ = "orders"
        id = Column(String(36), primary_key=True, default=generate_uuid)
        buyer_id = Column(String(36), ForeignKey("users.id"), nullable=False)
        seller_id = Column(String(36), ForeignKey("users.id"), nullable=False)
        product_id = Column(String(36), ForeignKey("products.id"), nullable=False)
        quantity = Column(Integer, default=1)
        total_price = Column(Numeric(10, 2), default=0.0)
        status = Column(String(30), default="pending")
        shipping_address = Column(Text, nullable=True)
        tracking_id = Column(String(100), nullable=True)
        is_custom_order = Column(Boolean, default=False)
        custom_description = Column(Text, nullable=True)
        negotiated_price = Column(Numeric(10, 2), nullable=True)
        created_at = Column(DateTime, default=datetime.utcnow)

    class ChatMessage(Base):
        __tablename__ = "chat_messages"
        id = Column(String(36), primary_key=True, default=generate_uuid)
        conversation_id = Column(String(100), index=True, nullable=False)
        sender_id = Column(String(36), ForeignKey("users.id"), nullable=False)
        receiver_id = Column(String(36), ForeignKey("users.id"), nullable=False)
        message_type = Column(String(20), default="text")
        content = Column(Text, nullable=True)
        media_url = Column(Text, nullable=True)
        metadata_json = Column(JSON, default=dict)
        is_read = Column(Boolean, default=False)
        created_at = Column(DateTime, default=datetime.utcnow)

    class CommunityPost(Base):
        __tablename__ = "community_posts"
        id = Column(String(36), primary_key=True, default=generate_uuid)
        author_id = Column(String(36), ForeignKey("users.id"), nullable=False)
        group_id = Column(String(100), nullable=True)
        content = Column(Text, nullable=False)
        content_translated = Column(Text, nullable=True)
        original_language = Column(String(10), default="hi")
        images = Column(JSON, default=list)
        post_type = Column(String(30), default="general")
        likes_count = Column(Integer, default=0)
        comments_count = Column(Integer, default=0)
        is_pinned = Column(Boolean, default=False)
        created_at = Column(DateTime, default=datetime.utcnow)
        author = relationship("User", back_populates="posts")

    class HeritageCraft(Base):
        __tablename__ = "heritage_crafts"
        id = Column(String(36), primary_key=True, default=generate_uuid)
        craft_name = Column(String(255), nullable=False)
        craft_type = Column(String(100), nullable=False)
        origin_state = Column(String(100), nullable=False)
        origin_region = Column(String(100), nullable=True)
        history = Column(Text, nullable=True)
        technique_description = Column(Text, nullable=True)
        cultural_significance = Column(Text, nullable=True)
        gi_tag = Column(String(100), nullable=True)
        images = Column(JSON, default=list)
        timeline = Column(JSON, default=list)
        created_at = Column(DateTime, default=datetime.utcnow)

else:
    class FakeModel:
        def __init__(self, **kwargs):
            self.id = generate_uuid()
            self.created_at = datetime.utcnow()
            for k, v in kwargs.items():
                setattr(self, k, v)

    class User(FakeModel): pass
    class Product(FakeModel): pass
    class Order(FakeModel): pass
    class ChatMessage(FakeModel): pass
    class CommunityPost(FakeModel): pass
    class HeritageCraft(FakeModel): pass
