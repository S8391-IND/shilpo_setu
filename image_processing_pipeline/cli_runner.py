"""
=============================================================================
SHILPO MITRO — CLI IMAGE PROCESSING RUNNER
=============================================================================
Command-line tool to run and test image processing on any craft photo directly.

Usage:
  python cli_runner.py --input sample_terracotta.jpg --output-dir ./output/
  python cli_runner.py --input saree.jpg --backdrop silk --compare
=============================================================================
"""

import sys
import os
import argparse

# Ensure UTF-8 output encoding on Windows console
if sys.stdout.encoding != 'utf-8':
    try:
        sys.stdout.reconfigure(encoding='utf-8')
    except Exception:
        pass

# Support relative or direct imports
try:
    from .pipeline import CraftImagePipeline
    from .capture_guide import CameraQualityValidator
except ImportError:
    from pipeline import CraftImagePipeline
    from capture_guide import CameraQualityValidator


def main():
    parser = argparse.ArgumentParser(description="Shilpo Mitro Craft Image Processor CLI")
    parser.add_argument("--input", "-i", required=True, help="Path to raw handicraft photo")
    parser.add_argument("--output-dir", "-o", default="./processed_output", help="Directory to save enhanced outputs")
    parser.add_argument(
        "--backdrop",
        "-b",
        default="white",
        choices=["white", "kraft", "silk", "slate", "terracotta"],
        help="Studio backdrop preset",
    )
    parser.add_argument("--audit", action="store_true", help="Audit capture sharpness and lighting")
    parser.add_argument("--variants", action="store_true", default=True, help="Export all backdrop variants")

    args = parser.parse_args()

    if not os.path.exists(args.input):
        print(f"Error: File '{args.input}' not found.")
        sys.exit(1)

    os.makedirs(args.output_dir, exist_ok=True)
    pipeline = CraftImagePipeline()

    # 1. Quality Audit
    if args.audit:
        print("\nRunning Camera Pre-Flight Audit...")
        with open(args.input, "rb") as f:
            raw_bytes = f.read()
        audit = CameraQualityValidator.generate_capture_audit(raw_bytes)
        print(f"  • Sharpness Score: {audit['sharpness_score']}")
        print(f"  • Exposure Status: {audit['exposure_state']}")
        print(f"  • Recommendation: {audit['recommendation_en']}")

    # 2. Run Pipeline
    print(f"\nProcessing '{args.input}' with '{args.backdrop}' studio backdrop...")
    result = pipeline.process_pipeline(
        image_input=args.input,
        default_backdrop=args.backdrop,
        generate_all_variants=args.variants,
    )

    base_name = os.path.splitext(os.path.basename(args.input))[0]

    # Save Enhanced Primary
    enhanced_path = os.path.join(args.output_dir, f"{base_name}_studio_enhanced.jpg")
    with open(enhanced_path, "wb") as f:
        f.write(result.enhanced_bytes)
    print(f"  Saved Enhanced Studio Photo -> {enhanced_path}")

    # Save Transparent Cutout
    cutout_path = os.path.join(args.output_dir, f"{base_name}_cutout_transparent.png")
    with open(cutout_path, "wb") as f:
        f.write(result.transparent_png_bytes)
    print(f"  Saved Transparent Cutout -> {cutout_path}")

    # Save Comparison Graphic
    comp_path = os.path.join(args.output_dir, f"{base_name}_before_after_comparison.jpg")
    with open(comp_path, "wb") as f:
        f.write(result.comparison_slider_bytes)
    print(f"  Saved Dual-View Comparison Graphic -> {comp_path}")

    # Save Variants
    if result.backdrop_variants:
        for v_name, v_bytes in result.backdrop_variants.items():
            v_path = os.path.join(args.output_dir, f"{base_name}_variant_{v_name}.jpg")
            with open(v_path, "wb") as f:
                f.write(v_bytes)
            print(f"  Saved Variant [{v_name}] -> {v_path}")

    print("\nAll outputs generated successfully!")


if __name__ == "__main__":
    main()
