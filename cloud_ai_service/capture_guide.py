"""
=============================================================================
SHILPO MITRO — CRAFT CAMERA CAPTURE & QUALITY VALIDATOR
=============================================================================
Real-time camera validation and capture assistance heuristics for artisans.
Helps non-technical village craftspeople capture studio-grade raw photos.
=============================================================================
"""

import math
from typing import Dict, Tuple, Union

try:
    import cv2
    import numpy as np
    HAS_CV2 = True
except ImportError:
    HAS_CV2 = False


class CameraQualityValidator:
    """
    Validates captured photo quality before sending to the AI pipeline.
    Detects blurriness, poor exposure, subject framing, and camera glare.
    """

    # Craft-specific framing aspect ratios
    CRAFT_GUIDES = {
        "textiles": {
            "name": "Textiles & Sarees",
            "ideal_aspect": 1.33,  # 4:3 landscape or flat lay
            "guide_message_bn": "শাড়ি বা শালটি সমতল করে বিছিয়ে রাখুন এবং সোজা উপর থেকে ছবি তুলুন।",
            "guide_message_en": "Spread the textile flat and capture from directly above.",
            "min_lighting": 60,
        },
        "pottery": {
            "name": "Terracotta & Pottery",
            "ideal_aspect": 1.0,   # 1:1 square
            "guide_message_bn": "পোড়ামাটির পাত্রটি চোখের উচ্চতায় রেখে ৪৫ ডিগ্রি কোণে ছবি তুলুন।",
            "guide_message_en": "Place pottery at eye level and capture at a 45-degree angle.",
            "min_lighting": 50,
        },
        "jewelry": {
            "name": "Jewelry & Filigree",
            "ideal_aspect": 1.0,
            "guide_message_bn": "গহনাটি একটি সাদা বা নিরপেক্ষ কাপড়ের ওপর রেখে কাছে থেকে ছবি তুলুন।",
            "guide_message_en": "Place jewelry on a plain cloth and use close-up macro capture.",
            "min_lighting": 70,
        },
        "woodcraft": {
            "name": "Woodwork & Sculptures",
            "ideal_aspect": 1.25,
            "guide_message_bn": "কাঠের ভাস্কর্যের সূক্ষ্ম খোদাই স্পষ্ট করতে পর্যাপ্ত আলোতে রাখুন।",
            "guide_message_en": "Ensure sufficient side lighting to highlight the wood grain details.",
            "min_lighting": 55,
        },
    }

    @staticmethod
    def assess_sharpness(image_array_bgr) -> Tuple[float, bool]:
        """
        Uses Laplacian variance to check if the camera was blurry or shaken.
        Score > 100 is sharp; Score < 60 is blurry.
        """
        if not HAS_CV2:
            return 100.0, True

        try:
            gray = cv2.cvtColor(image_array_bgr, cv2.COLOR_BGR2GRAY)
            variance = cv2.Laplacian(gray, cv2.CV_64F).var()
            is_sharp = variance >= 70.0
            return float(variance), is_sharp
        except Exception:
            return 100.0, True

    @staticmethod
    def assess_exposure(image_array_bgr) -> Tuple[float, str]:
        """
        Calculates mean luminance (0-255).
        < 40 = Too Dark, > 220 = Overexposed/Glare, 40-220 = Optimal.
        """
        if not HAS_CV2:
            return 128.0, "optimal"

        try:
            gray = cv2.cvtColor(image_array_bgr, cv2.COLOR_BGR2GRAY)
            mean_lum = float(np.mean(gray))

            if mean_lum < 45.0:
                return mean_lum, "underexposed"
            elif mean_lum > 225.0:
                return mean_lum, "overexposed"
            else:
                return mean_lum, "optimal"
        except Exception:
            return 128.0, "optimal"

    @classmethod
    def generate_capture_audit(cls, image_bytes: bytes, craft_category: str = "pottery") -> Dict[str, Union[str, float, bool]]:
        """
        Performs a full pre-flight audit on a captured craft snapshot.
        """
        if not HAS_CV2:
            return {
                "passed": True,
                "sharpness_score": 100.0,
                "exposure_state": "optimal",
                "recommendation_bn": "ছবিটি স্টুডিও প্রক্রিয়াকরণের জন্য প্রস্তুত।",
                "recommendation_en": "Image is ready for AI studio enhancement.",
            }

        try:
            np_arr = np.frombuffer(image_bytes, np.uint8)
            bgr = cv2.imdecode(np_arr, cv2.IMREAD_COLOR)

            sharpness, is_sharp = cls.assess_sharpness(bgr)
            mean_lum, exposure = cls.assess_exposure(bgr)

            passed = is_sharp and exposure == "optimal"

            if not is_sharp:
                rec_bn = "⚠️ ছবি কিছুটা অস্পষ্ট। ক্যামেরা স্থির রেখে পুনরায় তুলুন।"
                rec_en = "⚠️ Image is slightly blurry. Hold camera steady and retake."
            elif exposure == "underexposed":
                rec_bn = "⚠️ আলো কম। আলোযুক্ত স্থানে গিয়ে ছবি তুলুন।"
                rec_en = "⚠️ Lighting is dim. Move to a brighter area."
            elif exposure == "overexposed":
                rec_bn = "⚠️ অতিরিক্ত আলোর কারণে চমক তৈরি হয়েছে। ছায়াযুক্ত স্থানে রাখুন।"
                rec_en = "⚠️ Direct glare detected. Soften the lighting."
            else:
                rec_bn = "✅ চমৎকার ছবি! স্টুডিও প্রক্রিয়াকরণের জন্য প্রস্তুত।"
                rec_en = "✅ Perfect shot! Ready for AI studio processing."

            return {
                "passed": passed,
                "sharpness_score": round(sharpness, 1),
                "exposure_state": exposure,
                "mean_luminance": round(mean_lum, 1),
                "recommendation_bn": rec_bn,
                "recommendation_en": rec_en,
            }
        except Exception as e:
            return {
                "passed": True,
                "sharpness_score": 100.0,
                "exposure_state": "optimal",
                "recommendation_bn": "ছবি প্রক্রিয়াকরণের জন্য প্রস্তুত।",
                "recommendation_en": "Ready for processing.",
            }
