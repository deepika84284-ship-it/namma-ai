from fastapi import APIRouter, HTTPException

from database import get_conn
from schemas import HealthQueryRequest
from services.ai_service import ask_ai_model

router = APIRouter(prefix="/api/health", tags=["health"])

MEDICAL_DISCLAIMER = (
    "Disclaimer: This information is for general awareness only and is NOT a medical diagnosis. "
    "For emergencies, dial 108 (Ambulance) or 104 (24x7 Medical Helpline) immediately."
)


@router.get("")
@router.get("/guides")
def get_health_info():
    conn = get_conn()
    guides = [dict(r) for r in conn.execute("SELECT * FROM health_guides ORDER BY id ASC").fetchall()]
    conn.close()
    return {
        "disclaimer": MEDICAL_DISCLAIMER,
        "guides": guides,
    }


@router.post("/ask")
async def ask_health_question(payload: HealthQueryRequest):
    try:
        answer = await ask_ai_model(
            prompt=payload.question,
            language=payload.language,
            system_role="health",
        )
    except RuntimeError as exc:
        raise HTTPException(status_code=503, detail=str(exc))
    return {"answer": answer, "disclaimer": MEDICAL_DISCLAIMER}
