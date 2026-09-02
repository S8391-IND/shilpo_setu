# ☁️ Shilpo Mitro — 24/7 Free Cloud AI Image Processing Service (Approach 3)

This service runs the U2Net Deep Learning AI Neural Network (rembg + OpenCV + CLAHE) on the cloud 24/7. It provides an HTTPS API endpoint for the mobile app so that phone background removal works anywhere from any mobile network.

---

## 🚀 2-Minute Free Cloud Deployment Guide (Hugging Face Spaces):

### Step 1: Create a Free Hugging Face Account & Space
1. Go to https://huggingface.co/spaces and click **Create new Space**.
2. **Space Name**: shilpomitro-ai
3. **License**: mit
4. **Space SDK**: Choose **Docker** -> **Blank**.
5. **Space Hardware**: Choose **Free CPU (2 vCPU, 16 GB RAM)**.
6. Click **Create Space**.

### Step 2: Upload the 5 Files from this folder
Upload the following files to your new Space repository:
- Dockerfile
- requirements.txt
- app.py
- pipeline.py
- capture_guide.py

### Step 3: Get Your Permanent Live Cloud API URL!
Once the build completes (takes ~1-2 minutes), your permanent live cloud API URL will be:
https://<your-username>-shilpomitro-ai.hf.space/api/v1/process-image

---

## 📱 Update the Flutter App:
In lib/features/seller/ai_studio/services/ai_background_remover_service.dart, add your live cloud URL:
`dart
final endpoints = [
  'https://<your-username>-shilpomitro-ai.hf.space/api/v1/process-image',
  ...
];
`
