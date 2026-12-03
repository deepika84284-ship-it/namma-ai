from typing import Optional
from fastapi import APIRouter, File, Form, HTTPException, UploadFile
from pydantic import BaseModel

from database import get_conn
from services.ai_service import ask_ai_model

router = APIRouter(prefix="/api/agriculture", tags=["agriculture"])


class CropRecommendRequest(BaseModel):
    soil_type: str
    location: str = "Thanjavur"
    season: str = "Kuruvai"
    water_availability: str = "Moderate"
    language: str = "ta"


@router.post("/recommend")
async def recommend_crops(payload: CropRecommendRequest):
    prompt = (
        f"Soil type: {payload.soil_type}. Location: {payload.location}. "
        f"Season: {payload.season}. Water availability: {payload.water_availability}. "
        "Recommend the top 3 suitable crops, sowing window, irrigation schedule, and fertilizer plan."
    )
    try:
        recommendation = await ask_ai_model(
            prompt=prompt,
            language=payload.language,
            system_role="agriculture",
            response_length="detailed",
        )
    except RuntimeError as exc:
        raise HTTPException(status_code=503, detail=str(exc))
    return {"location": payload.location, "season": payload.season, "recommendation": recommendation}


@router.get("")
@router.get("/crops")
def get_agriculture():
    conn = get_conn()
    crops = [dict(r) for r in conn.execute("SELECT * FROM crops ORDER BY id ASC").fetchall()]
    conn.close()
    return {
        "crops": crops,
        "mandi_prices": [
            {"crop": "Paddy (ADT-43)", "price": "₹2,320 / quintal", "trend": "+4%"},
            {"crop": "Banana (Poovan)", "price": "₹420 / bunch", "trend": "+2%"},
            {"crop": "Groundnut", "price": "₹6,450 / quintal", "trend": "Stable"},
        ],
    }


MAX_IMAGE_BYTES = 5 * 1024 * 1024
ALLOWED_IMAGE_TYPES = {"image/jpeg", "image/jpg", "image/png", "image/webp"}


@router.post("/diagnose")
async def diagnose_crop(
    crop_name: str = Form("Plant / Crop"),
    symptom: str = Form("Inspect leaf photo for plant diseases or nutrient issues."),
    language: str = Form("ta"),
    image: Optional[UploadFile] = File(None),
):
    img_bytes = None
    img_mime = None
    if image is not None:
        img_bytes = await image.read()
        if not img_bytes:
            raise HTTPException(status_code=400, detail="Uploaded image file is empty.")
        if len(img_bytes) > MAX_IMAGE_BYTES:
            raise HTTPException(
                status_code=400,
                detail="Image exceeds 5 MB size limit. Please capture or upload a smaller photo.",
            )
        img_mime = (image.content_type or "image/jpeg").lower().split(";")[0].strip()
        if img_mime == "image/jpg":
            img_mime = "image/jpeg"
        if img_mime not in ALLOWED_IMAGE_TYPES:
            raise HTTPException(
                status_code=400,
                detail=f"Unsupported image format ({img_mime}). Use JPG, PNG, or WEBP.",
            )

    prompt = (
        f"Crop / Plant: {crop_name}. Notes/Symptoms: {symptom}.\n"
        "Analyze carefully and structure your response clearly with these sections:\n"
        "1. Crop or Plant Name\n"
        "2. Possible Disease / Condition (if the photo is blurry or inconclusive, explicitly say so — do not guess with fake certainty)\n"
        "3. Visible Symptoms\n"
        "4. Possible Causes\n"
        "5. Suggested Safe Treatment\n"
        "6. Prevention Methods\n"
        "7. When to consult an Agricultural Officer / KVK specialist."
    )

    try:
        diagnosis = await ask_ai_model(
            prompt=prompt,
            language=language,
            system_role="agriculture",
            response_length="detailed",
            image_bytes=img_bytes,
            image_mime=img_mime,
        )
    except RuntimeError as exc:
        raise HTTPException(status_code=503, detail=str(exc))

    return {
        "crop_name": crop_name,
        "image_received": img_bytes is not None,
        "diagnosis": diagnosis,
    }
