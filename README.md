<div align="center">

# 🏺 ShilpoSetu (`shilpo_setu`)

### *হাতের কাজ, দেশের গর্ব — Handmade Pride of India*

**An AI-Powered Market Linkage, Smart Cataloguing & Voice-First Commerce Platform for Marginalized Indian Artisans**

[![License: MIT](https://img.shields.io/badge/License-MIT-amber.svg)](LICENSE)
[![Flutter](https://img.shields.io/badge/Frontend-Flutter%203%20(Dart%203.13+)-02569B?logo=flutter&logoColor=white)](shilpo_mitro/pubspec.yaml)
[![FastAPI](https://img.shields.io/badge/Backend-FastAPI-009688?logo=fastapi&logoColor=white)](backend/main.py)
[![Computer Vision](https://img.shields.io/badge/Vision-rembg%20(U%C2%B2--Net)%20%2B%20OpenCV-orange)](pipeline.py)
[![Speech AI](https://img.shields.io/badge/Speech%20%26%20NLP-Bhashini%20%2B%20Gemini-indigo)](backend/services/bhashini_service.py)
[![Repository](https://img.shields.io/badge/GitHub-S8391--IND%2Fshilpo__setu-181717?logo=github)](https://github.com/S8391-IND/shilpo_setu)

</div>

---

## 📖 Overview

**ShilpoSetu** (*also packaged as the `shilpo_mitro` mobile application*) bridges rural craftspeople, handloom weavers, terracotta potters, and Dokra metalworkers directly to national buyers, B2B wholesale demand, and formal credit readiness—without requiring photography studios, English typing skills, or intermediary middlemen.

Built for **Smart India Hackathon (SIH 2026 — Heritage & Culture)**, the repository combines a **Flutter mobile application**, a **multi-agent FastAPI backend**, an **8-stage AI handicraft image studio**, and **3 modular deployment options** (on-device ML Kit, local FastAPI server, and Dockerized cloud AI microservice).

---

## ✨ Key Capabilities

| Pillar | What It Solves | How It Works in This Repo |
|---|---|---|
| 📸 **AI Photo Studio** | Dim, cluttered workshop photos hurt online sales | 8-stage pipeline (`rembg` U²-Net + OpenCV GrabCut fallback, CIE LAB CLAHE, Gray-World AWB, grounding shadow, 6 studio backdrops) |
| 🗣️ **Voice-First & Multilingual UX** | Literacy & language barriers block digital onboarding | Bhashini ASR/NMT/TTS integration, in-app `flutter_tts` audio guidance, and regional language localization (`bn`, `hi`, `en`, `ta`, `te`, `mr`, `gu`, `kn`, `od`, `pa`) |
| 💰 **Dynamic Fair Pricing** | Middlemen underprice handcrafted goods | `PricingAgent` generates itemized cost breakdowns (materials, labor, packaging, platform fee, profit margin) and regional market benchmarks |
| 🏛️ **Heritage, Community & Credit** | Artisan isolation & lack of working capital | Craft stories & timelines, community feed & group projects, price-negotiation chat, video tutorials, artisan leaderboard, and loan application generation |

---

## 🏗️ System Architecture

```mermaid
flowchart LR
    A["📱 Flutter App\n(shilpo_mitro)\nSeller & Buyer Suites"] -->|Photo + Voice| B["⚡ FastAPI Backend\n(backend/main.py)"]
    B --> C["🧠 MasterOrchestrator"]
    C --> D["🖼️ ImageAgent\n(rembg + OpenCV CLAHE)"]
    C --> E["🎙️ CatalogAgent\n(Bhashini + Gemini)"]
    C --> F["💹 PricingAgent\n(Cost + Market Data)"]
    C --> G["🤝 CommunityAgent\n(Feed, Heritage, Aid)"]
    D --> H["📦 Unified Product Draft\n+ Studio Variants"]
    E --> H
    F --> H
```

### 8-Stage Image Processing Pipeline (`pipeline.py` & `image_processing_pipeline/`)

1. **Ingestion & EXIF Normalization** — Auto-orients mobile captures and applies Lanczos scaling (`target_max_dim = 1800px`).
2. **Adaptive Lighting Correction** — Gray-World white balance + CIE LAB CLAHE shadow recovery.
3. **Micro-Texture Enhancement** — Noise reduction and sharpening to highlight weave luster and metallic/clay grain.
4. **AI Background Segmentation** — `rembg` (U²-Net neural matting) with automatic OpenCV GrabCut fallback.
5. **Intelligent Auto-Centering** — Bounding-box crop with configurable `10%` proportional padding.
6. **Grounding Shadow Synthesis** — Realistic contact shadow beneath the craft item.
7. **Parallel Studio Backdrop Compositing** — Thread-pooled generation of 6 presets: `white`, `kraft`, `silk`, `slate`, `terracotta`, and `marble`.
8. **Before/After Comparison Graphic** — Side-by-side slider visualization for artisan review.

Includes **`CameraQualityValidator` (`capture_guide.py`)** for pre-upload blur/exposure checks and craft-specific framing guides (`textiles`, `pottery`, `jewelry`, `woodcraft`) in English and Bengali.

---

## 📁 Repository Structure

```text
shilpo_setu/
├── shilpo_mitro/                     # Flutter 3 cross-platform mobile app (Seller + Buyer + Community)
│   ├── lib/
│   │   ├── core/                     # Constants, localization, routing, services, theme, widgets
│   │   ├── features/                 # onboarding, seller (ai_studio, dashboard, orders, products, tools),
│   │   │                             # buyer, chat, community, financial_aid, heritage, leaderboard, tutorials, profile
│   │   ├── models/                   # Domain models
│   │   ├── app.dart & main.dart      # App entrypoint & configuration
│   └── pubspec.yaml                  # Flutter dependencies (Riverpod, GoRouter, Dio, Hive, ML Kit, TTS)
│
├── backend/                          # Main multi-agent FastAPI backend
│   ├── agents/                       # MasterOrchestrator, ImageAgent, CatalogAgent, PricingAgent, CommunityAgent
│   ├── api/routes/                   # auth, products, image_processing, voice_catalog, pricing, orchestrator, operations
│   ├── db/ & models/                 # SQLAlchemy setup & data models (SQLite default / PostgreSQL ready)
│   ├── services/                     # bhashini_service, image_service, llm_service, storage_service
│   ├── config.py, main.py & .env.example # Environment settings & FastAPI app entrypoint
│   └── requirements.txt              # Backend Python dependencies
│
├── image_processing_pipeline/        # Standalone 8-stage CV studio engine, CLI runner, tests & FastAPI service
├── cloud_ai_service/                 # Containerized FastAPI image-processing service (Dockerfile on port 7860)
├── approach_1_on_device_mlkit/       # Approach 1: On-device Flutter Google ML Kit background segmentation
├── approach_2_local_fastapi_server/  # Approach 2: Local FastAPI inference server + pipeline
├── approach_3_cloud_ai_service/      # Approach 3: Hugging Face Spaces / Docker cloud deployment setup
├── api_server.py                     # Root standalone Image Processing FastAPI microservice
├── pipeline.py                       # Root CraftImagePipeline (v2.0) implementation
├── capture_guide.py                  # Root CameraQualityValidator heuristics
└── LICENSE                           # MIT License
```

---

## 🚀 Quick Start

### Prerequisites
- **Python 3.10+** (with `pip`)
- **Flutter SDK** (Dart SDK `^3.13.2`)
- *(Optional)* **Docker** for containerized AI image service deployment

### 1. Clone the Repository
```bash
git clone https://github.com/S8391-IND/shilpo_setu.git
cd shilpo_setu
```

### 2. Run the Multi-Agent FastAPI Backend (`backend/`)
```bash
cd backend
python -m venv .venv

# Windows:
.venv\Scripts\activate
# macOS / Linux:
# source .venv/bin/activate

pip install -r requirements.txt
cp .env.example .env
# Fill in GEMINI_API_KEY, BHASHINI_USER_ID, BHASHINI_API_KEY, CLOUDINARY_*, SECRET_KEY, etc.

uvicorn main:app --reload --port 8000
```
- Interactive Swagger Docs: `http://localhost:8000/docs`
- Health Check: `http://localhost:8000/health`

### 3. Run the Standalone Image Processing Pipeline / Microservice
```bash
# Run automated pipeline verification (creates test outputs in image_processing_pipeline/test_output/)
cd image_processing_pipeline
pip install -r requirements.txt
python test_pipeline.py

# Or process an image directly via CLI
python cli_runner.py --input path/to/craft.jpg --backdrop white --audit

# Or start the standalone Image Processing API server (from repo root or image_processing_pipeline/)
python -m uvicorn api_server:app --reload --port 8000
```

#### Containerized Cloud AI Service (`cloud_ai_service/` or `approach_3_cloud_ai_service/`)
```bash
cd cloud_ai_service
docker build -t shilposetu-ai .
docker run -p 7860:7860 shilposetu-ai
```

### 4. Run the Flutter Mobile App (`shilpo_mitro/`)
```bash
cd shilpo_mitro
flutter pub get
flutter run
```

---

## 🔌 Core API Endpoints

### Main Backend (`backend/main.py`)
| Module | Prefix | Key Endpoints |
|---|---|---|
| **System** | `/` | `GET /`, `GET /health` |
| **Auth** | `/api/v1/auth` | `POST /send-otp`, `POST /verify-otp` |
| **Orchestrator** | `/api/v1/product` | `POST /process-full`, `GET /status` |
| **Images** | `/api/v1/images` | `POST /process`, `POST /remove-background`, `POST /enhance`, `POST /variants`, `GET /{image_id}` |
| **Voice Catalog** | `/api/v1/catalog` | `POST /process`, `POST /transcribe`, `POST /translate`, `POST /tts`, `POST /regenerate` |
| **Pricing** | `/api/v1/pricing` | `POST /suggest`, `GET /market/{category}`, `POST /breakdown` |
| **Products** | `/api/v1/products` | `GET /`, `POST /`, `GET /{product_id}` |
| **Operations** | `/api/v1` | `POST /orders`, `GET /orders/user/{user_id}`, `GET/POST /community/*`, `GET /heritage/crafts`, `GET /leaderboard/top-artisans`, `POST /financial-aid/generate-loan-application` |

### Standalone Image Processing Service (`api_server.py`)
- `GET /health` — Service status and supported backdrop presets
- `POST /api/v1/process-image` — Full 8-stage enhancement + studio variants
- `POST /api/v1/validate-capture` — Blur, lighting, and framing quality validation
- `POST /api/v1/remove-background` — Transparent PNG cutout extraction
- `POST /api/v1/comparison-slider` — Before/After side-by-side graphic

---

## ⚙️ Environment Configuration (`backend/.env.example`)

| Variable | Purpose |
|---|---|
| `GEMINI_API_KEY` | Google Gemini API key for catalog/content intelligence |
| `BHASHINI_USER_ID` / `BHASHINI_API_KEY` | MeitY Bhashini credentials for Indic ASR, translation & TTS |
| `CLOUDINARY_CLOUD_NAME` / `API_KEY` / `API_SECRET` | Cloud media storage for enhanced craft photos |
| `DATABASE_URL` | SQLAlchemy connection string (defaults to `sqlite:///./shilpo_mitro.db`) |
| `REDIS_URL` | Optional Redis cache URL |
| `FIREBASE_PROJECT_ID` | Firebase project identifier |
| `SECRET_KEY` | JWT signing key |

---

## 🛠️ Tech Stack

- **Mobile App**: Flutter 3, Dart, Riverpod, GoRouter, Dio, Hive, `flutter_tts`, `record`, `fl_chart`, Google ML Kit
- **Backend & AI Agents**: Python, FastAPI, Uvicorn, Pydantic, SQLAlchemy, Google Gemini (`google-generativeai`), Bhashini API
- **Computer Vision**: `rembg` (U²-Net ONNX), OpenCV (`opencv-python-headless`), Pillow, NumPy
- **Infrastructure**: Docker, SQLite / PostgreSQL (`asyncpg`), Cloudinary, Redis

---

## 📄 License

Distributed under the **MIT License**. See [`LICENSE`](LICENSE) for details.
