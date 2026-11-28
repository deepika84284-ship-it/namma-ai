from typing import Optional
from fastapi import APIRouter, File, Form, HTTPException, UploadFile

from database import get_conn
from services.ai_service import ask_ai_model

router = APIRouter(prefix="/api/agriculture", tags=["agriculture"])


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


@router.post("/diagnose")
async def diagnose_crop(
    crop_name: str = Form(...),
    symptom: str = Form(...),
    language: str = Form("ta"),
    image: Optional[UploadFile] = File(None),
):
    img_bytes = await image.read() if image else None
    img_mime = image.content_type if image else None
    prompt = f"Crop: {crop_name}. Observed symptom: {symptom}. Identify possible disease/pest and safe treatment."

    try:
        diagnosis = await ask_ai_model(
            prompt=prompt,
            language=language,
            system_role="agriculture",
            image_bytes=img_bytes,
            image_mime=img_mime,
        )
    except RuntimeError as exc:
        raise HTTPException(status_code=503, detail=str(exc))

    return {"crop_name": crop_name, "diagnosis": diagnosis}
