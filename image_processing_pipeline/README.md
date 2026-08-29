# 🎨 Shilpo Mitro — Handicraft Image Processing Pipeline

An end-to-end, production-grade image enhancement pipeline developed specifically for **Indian rural artisans, handloom weavers, and handicraft creators**.

It takes raw, unedited smartphone photos captured under dim village workshop lighting and transforms them into **high-definition, studio-quality e-commerce catalogue images**.

---

## 🏗️ 8-Stage Pipeline Architecture

```
[ Raw Artisan Photo ]
         │
         ▼
[ Stage 1: Ingestion & EXIF Normalization ] ──── Auto-orient & Lanczos resolution cap
         │
         ▼
[ Stage 2: Adaptive Lighting Correction ] ────── LAB Color Space + CLAHE + Auto-White Balance
         │
         ▼
[ Stage 3: Micro-Contrast & Detail Sharpness ] ── Fast NlMeans Denoising + Unsharp Masking
         │
         ▼
[ Stage 4: AI Background Segmentation ] ──────── U2Net / rembg Alpha Mask Extraction
         │
         ▼
[ Stage 5: Intelligent Auto-Centering ] ──────── Proportional Bounding-Box Framing
         │
         ▼
[ Stage 6: Grounding Drop-Shadow Synthesis ] ──── Contact Shadow (Prevents floating look)
         │
         ▼
[ Stage 7: Studio Backdrop Compositing ] ─────── White / Kraft Paper / Royal Silk / Slate
         │
         ▼
[ Stage 8: Dual-View Comparison Generator ] ──── Golden Slider (Raw vs Enhanced)
```

---

## 📁 Folder Contents

| File | Purpose |
|---|---|
| `pipeline.py` | **Core 8-Stage Image Processing Engine** (classes, transformations, shadow & backdrop compositing) |
| `capture_guide.py` | **Camera Pre-Flight Validator** (Laplacian blur detection, exposure check, craft framing rules) |
| `cli_runner.py` | **Command-Line Interface** to process craft photos directly from terminal |
| `api_server.py` | **Standalone FastAPI REST Microservice** with interactive docs (`/docs`) |
| `test_pipeline.py` | **Automated Test Suite** that generates mock craft photos and verifies all outputs |
| `requirements.txt` | Python dependencies (`Pillow`, `opencv-python-headless`, `rembg`, `fastapi`) |

---

## 🚀 Quick Start & Usage

### 1. Installation
```bash
pip install -r requirements.txt
```

### 2. Run Self-Test & Verification
```bash
python test_pipeline.py
```
*Creates sample terracotta test artifacts in `./test_output/`.*

### 3. Command Line Processing (CLI)
```bash
# Process a raw photo with pure white studio backdrop:
python cli_runner.py --input my_saree.jpg --backdrop white

# Process with Kraft Heritage Paper backdrop and quality audit:
python cli_runner.py --input vase.jpg --backdrop kraft --audit
```

### 4. Run Standalone REST API Server
```bash
python -m uvicorn api_server:app --reload --port 8000
```
Open **`http://localhost:8000/docs`** for interactive Swagger API documentation.

---

## 🖼️ Supported Studio Backdrops

1. ⚪ **Pure White Studio (`white`)** — *E-Commerce & Amazon/Flipkart standard compliant*.
2. 📜 **Warm Kraft Paper (`kraft`)** — *Organic earthy texture ideal for terracotta, clay, and jute crafts*.
3. 🧣 **Royal Silk Drape (`silk`)** — *Soft lavender/lilac luxury background for handloom sarees & jewelry*.
4. 🌑 **Modern Luxury Slate (`slate`)** — *Contemporary dark aesthetic for metallic & stone crafts*.
5. 🏺 **Clay Earth Backdrop (`terracotta`)** — *Warm rustic pottery background*.

---

## 📦 Output Formats Produced

Every processed image yields:
1. **`original_bytes`** — Normalized raw workshop photo (*Normal Pic*).
2. **`enhanced_bytes`** — HD studio composite with grounding shadow.
3. **`transparent_png_bytes`** — Alpha cutout with transparent background.
4. **`comparison_slider_bytes`** — Dual-view side-by-side comparison graphic.
5. **`backdrop_variants`** — Dictionary of all 5 backdrop variations.
