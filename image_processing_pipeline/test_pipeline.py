"""
=============================================================================
SHILPO MITRO — IMAGE PIPELINE TEST SUITE
=============================================================================
Automated test suite that creates a synthetic handicraft snapshot, runs all
pipeline stages, verifies output integrity, and saves results.
=============================================================================
"""

import sys
import os
import io

# Ensure UTF-8 output encoding on Windows console
if sys.stdout.encoding != 'utf-8':
    try:
        sys.stdout.reconfigure(encoding='utf-8')
    except Exception:
        pass

from PIL import Image, ImageDraw

try:
    from .pipeline import CraftImagePipeline
    from .capture_guide import CameraQualityValidator
except ImportError:
    from pipeline import CraftImagePipeline
    from capture_guide import CameraQualityValidator


def create_synthetic_raw_craft_image() -> bytes:
    """
    Generates a mock unedited workshop snapshot (terracotta vase on wooden table).
    """
    img = Image.new("RGB", (800, 800), color=(140, 100, 70))  # Rustic table
    draw = ImageDraw.Draw(img)

    # Background workshop texture lines
    for y in range(0, 800, 40):
        draw.line([(0, y), (800, y)], fill=(120, 80, 50), width=2)

    # Terracotta vase shape in center
    draw.ellipse([250, 180, 550, 680], fill=(199, 91, 57))  # Vase body
    draw.ellipse([320, 120, 480, 220], fill=(180, 80, 45))  # Neck
    draw.rectangle([340, 100, 460, 160], fill=(160, 70, 40)) # Rim

    # Intricate tribal markings on vase
    draw.line([(280, 400), (520, 400)], fill=(255, 220, 180), width=6)
    draw.line([(290, 460), (510, 460)], fill=(255, 220, 180), width=4)

    buf = io.BytesIO()
    img.save(buf, format="JPEG", quality=85)
    return buf.getvalue()


def test_full_pipeline():
    print("\n" + "=" * 60)
    print("RUNNING SHILPO MITRO IMAGE PROCESSING ENGINE TESTS")
    print("=" * 60)

    # 1. Create sample raw craft image
    raw_bytes = create_synthetic_raw_craft_image()
    print(f"  [1/4] Created synthetic raw craft photo ({len(raw_bytes)} bytes)")

    # 2. Test Camera Quality Audit
    audit = CameraQualityValidator.generate_capture_audit(raw_bytes, craft_category="pottery")
    print(f"  [2/4] Camera Audit -> Sharpness: {audit['sharpness_score']}, Exposure: {audit['exposure_state']}")
    assert "recommendation_en" in audit

    # 3. Test Full Pipeline Execution
    pipeline = CraftImagePipeline(target_max_dim=1200)
    result = pipeline.process_pipeline(
        image_input=raw_bytes,
        default_backdrop="white",
        generate_all_variants=True,
    )
    print(f"  [3/4] Pipeline Execution -> Primary: {len(result.enhanced_bytes)} bytes, Variants: {len(result.backdrop_variants)}")

    assert len(result.enhanced_bytes) > 0, "Enhanced image bytes cannot be empty"
    assert len(result.transparent_png_bytes) > 0, "Transparent cutout cannot be empty"
    assert len(result.comparison_slider_bytes) > 0, "Comparison slider graphic cannot be empty"
    assert "white" in result.backdrop_variants
    assert "kraft" in result.backdrop_variants
    assert "silk" in result.backdrop_variants
    assert "slate" in result.backdrop_variants

    # 4. Save Test Outputs
    out_dir = os.path.join(os.path.dirname(__file__), "test_output")
    os.makedirs(out_dir, exist_ok=True)

    with open(os.path.join(out_dir, "01_raw_input.jpg"), "wb") as f:
        f.write(result.original_bytes)
    with open(os.path.join(out_dir, "02_studio_enhanced_white.jpg"), "wb") as f:
        f.write(result.enhanced_bytes)
    with open(os.path.join(out_dir, "03_cutout_transparent.png"), "wb") as f:
        f.write(result.transparent_png_bytes)
    with open(os.path.join(out_dir, "04_comparison_dual_view.jpg"), "wb") as f:
        f.write(result.comparison_slider_bytes)
    with open(os.path.join(out_dir, "05_variant_kraft.jpg"), "wb") as f:
        f.write(result.backdrop_variants["kraft"])
    with open(os.path.join(out_dir, "06_variant_silk.jpg"), "wb") as f:
        f.write(result.backdrop_variants["silk"])

    print(f"  [4/4] Verified and saved test artifacts in -> {out_dir}")
    print("\nALL IMAGE PROCESSING ENGINE TESTS PASSED WITH 100% SUCCESS!\n")


if __name__ == "__main__":
    test_full_pipeline()
