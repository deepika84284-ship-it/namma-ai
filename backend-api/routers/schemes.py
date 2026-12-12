from typing import Optional
from fastapi import APIRouter, HTTPException

from database import get_conn
from schemas import SchemeRecommendationRequest
from services.ai_service import ask_ai_model

router = APIRouter(prefix="/api/schemes", tags=["schemes"])


_SCHEME_PORTAL_META = {
    "PM-KISAN Samman Nidhi": {"level": "Central Govt", "official_url": "https://pmkisan.gov.in"},
    "Kalaignar Magalir Urimai Thogai": {"level": "Tamil Nadu Govt", "official_url": "https://kmut.tn.gov.in"},
    "PMFBY Crop Insurance": {"level": "Central / TN Govt", "official_url": "https://pmfby.gov.in"},
    "Solar Irrigation Pump Subsidy": {"level": "Tamil Nadu Govt", "official_url": "https://aed.tn.gov.in"},
    "Ayushman Bharat / CMCHIS": {"level": "Central / TN Govt", "official_url": "https://www.cmchistn.com"},
    "Pudhumai Penn / Tamil Pudhalvan": {"level": "Tamil Nadu Govt", "official_url": "https://www.tn.gov.in"},
    "Kalaignar Kanavu Illam / PMAY-G": {"level": "Central / TN Govt", "official_url": "https://pmayg.nic.in"},
    "TN Old Age Pension (OAP)": {"level": "Tamil Nadu Govt", "official_url": "https://www.tnesevai.tn.gov.in"},
}


@router.get("")
def get_schemes(q: Optional[str] = None, category: Optional[str] = None):
    conn = get_conn()
    rows = [dict(r) for r in conn.execute("SELECT * FROM schemes ORDER BY id ASC").fetchall()]
    conn.close()
    for r in rows:
        r["saved_offline"] = bool(r["saved_offline"])
        meta = _SCHEME_PORTAL_META.get(r["title"], {})
        r.setdefault("level", meta.get("level", "Government Scheme"))
        r.setdefault("official_url", meta.get("official_url", "https://www.tnesevai.tn.gov.in"))
    if category and category != "All":
        rows = [r for r in rows if r["category"].lower() == category.lower()]
    if q:
        ql = q.lower()
        rows = [
            r
            for r in rows
            if ql in r["title"].lower()
            or ql in r["title_ta"].lower()
            or ql in r["benefit"].lower()
            or ql in r["category"].lower()
        ]
    return {"schemes": rows}


@router.post("/recommend")
async def recommend_schemes(payload: SchemeRecommendationRequest):
    conn = get_conn()
    all_schemes = [dict(r) for r in conn.execute("SELECT * FROM schemes").fetchall()]
    conn.close()

    # Determine candidate schemes based on rules
    recommended = []
    for s in all_schemes:
        s["saved_offline"] = bool(s["saved_offline"])
        is_match = False
        cat = s["category"].lower()
        if payload.farmer_type and "small" in payload.farmer_type.lower() and "kisan" in s["title"].lower():
            is_match = True
        elif payload.land_size_acres is not None and payload.land_size_acres <= 5.0 and cat in ["agriculture", "insurance", "subsidy"]:
            is_match = True
        elif payload.gender and payload.gender.lower() in ["female", "பெண்"] and "magalir" in s["title"].lower():
            is_match = True
        elif payload.gender and payload.gender.lower() in ["female", "பெண்"] and cat == "welfare":
            is_match = True
        elif not payload.farmer_type and payload.land_size_acres is None:
            is_match = True

        if is_match:
            recommended.append(s)

    if not recommended:
        recommended = all_schemes[:2]

    # Generate personalized AI explanation
    summary_text = ", ".join(f"{s['title_ta']} ({s['benefit']})" for s in recommended)
    ai_prompt = (
        f"Farmer profile: Category={payload.farmer_type or 'General Farmer'}, "
        f"Land size={payload.land_size_acres or 'Unspecified'} acres, Gender={payload.gender}. "
        f"Matching welfare schemes: {summary_text}. "
        "Explain in 2-3 friendly sentences why they qualify and how to apply."
    )
    try:
        explanation = await ask_ai_model(
            prompt=ai_prompt,
            language=payload.language,
            system_role="schemes",
            response_length="simple",
        )
    except Exception:
        explanation = (
            "உங்கள் விவரங்களின் அடிப்படையில் இந்த திட்டங்கள் உங்களுக்குப் பொருந்தும். "
            "விவரங்களைச் சரிபார்த்து அருகிலுள்ள இ-சேவை மையத்தில் விண்ணப்பிக்கவும்."
            if payload.language == "ta"
            else "Based on your criteria, these schemes are recommended. Check the required documents and apply at your nearest e-Sevai centre."
        )

    return {
        "recommended_schemes": recommended,
        "ai_explanation": explanation,
        "criteria_matched": {
            "farmer_type": payload.farmer_type,
            "land_size_acres": payload.land_size_acres,
            "gender": payload.gender,
        },
    }


@router.post("/{scheme_id}/toggle-offline")
def toggle_scheme_offline(scheme_id: int):
    conn = get_conn()
    row = conn.execute("SELECT * FROM schemes WHERE id = ?", (scheme_id,)).fetchone()
    if not row:
        conn.close()
        raise HTTPException(status_code=404, detail="Scheme not found")
    new_val = 0 if row["saved_offline"] else 1
    conn.execute("UPDATE schemes SET saved_offline = ? WHERE id = ?", (new_val, scheme_id))
    conn.commit()
    conn.close()
    return {"scheme_id": scheme_id, "saved_offline": bool(new_val)}
