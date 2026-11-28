import sqlite3
from datetime import datetime, timezone
from pathlib import Path
from typing import Optional

from fastapi import APIRouter, HTTPException
from pydantic import BaseModel, Field

DB_PATH = Path(__file__).resolve().parent / "zenith.db"

router = APIRouter(prefix="/api/v1/namma", tags=["namma-ai"])


def _get_conn() -> sqlite3.Connection:
    conn = sqlite3.connect(DB_PATH)
    conn.row_factory = sqlite3.Row
    return conn


def init_namma_db() -> None:
    conn = _get_conn()
    cur = conn.cursor()

    cur.execute(
        """
        CREATE TABLE IF NOT EXISTS namma_user (
            id INTEGER PRIMARY KEY CHECK (id = 1),
            name TEXT NOT NULL,
            village TEXT NOT NULL,
            language TEXT NOT NULL,
            auth_provider TEXT NOT NULL,
            logged_in INTEGER NOT NULL DEFAULT 0
        )
        """
    )

    cur.execute(
        """
        CREATE TABLE IF NOT EXISTS namma_queries (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            query_text TEXT NOT NULL,
            response_text TEXT NOT NULL,
            category TEXT NOT NULL,
            is_voice INTEGER NOT NULL DEFAULT 0,
            created_at TEXT NOT NULL
        )
        """
    )

    cur.execute(
        """
        CREATE TABLE IF NOT EXISTS namma_schemes (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            title TEXT NOT NULL,
            title_ta TEXT NOT NULL,
            category TEXT NOT NULL,
            benefit TEXT NOT NULL,
            eligibility TEXT NOT NULL,
            saved_offline INTEGER NOT NULL DEFAULT 0
        )
        """
    )

    cur.execute(
        """
        CREATE TABLE IF NOT EXISTS namma_crops (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            crop_name TEXT NOT NULL,
            crop_ta TEXT NOT NULL,
            stage TEXT NOT NULL,
            advisory TEXT NOT NULL,
            alert_level TEXT NOT NULL
        )
        """
    )

    if cur.execute("SELECT COUNT(*) FROM namma_user").fetchone()[0] == 0:
        cur.execute(
            """
            INSERT INTO namma_user (id, name, village, language, auth_provider, logged_in)
            VALUES (1, 'Muthuvel', 'Thanjavur', 'ta', 'google', 0)
            """
        )

    if cur.execute("SELECT COUNT(*) FROM namma_queries").fetchone()[0] == 0:
        now = datetime.now(timezone.utc).isoformat()
        cur.execute(
            """
            INSERT INTO namma_queries (query_text, response_text, category, is_voice, created_at)
            VALUES (?, ?, ?, ?, ?)
            """,
            (
                "நெல் பயிரில் இலை சுருட்டுப் புழு தாக்குதலுக்கு என்ன செய்வது?",
                "நெல் இலை சுருட்டுப் புழுவைக் கட்டுப்படுத்த, ஏக்கருக்கு 400 மி.லி வேப்ப எண்ணெய் (Neem Oil 3%) தெளிக்கவும். அதிக தாக்குதல் இருந்தால் குளோரான்ட்ரானிலிப்ரோல் பரிந்துரைக்கப்படுகிறது.",
                "agriculture",
                1,
                now,
            ),
        )

    if cur.execute("SELECT COUNT(*) FROM namma_schemes").fetchone()[0] == 0:
        schemes = [
            (
                "PM-KISAN Samman Nidhi",
                "பிரதம மந்திரி கிசான் சம்மான் நிதி",
                "Agriculture",
                "₹6,000 / year (₹2,000 in 3 installments)",
                "Small & marginal landholding farmer families",
                1,
            ),
            (
                "Kalaignar Magalir Urimai Thogai",
                "கலைஞர் மகளிர் உரிமைத் தொகை",
                "Welfare",
                "₹1,000 / month direct bank transfer",
                "Eligible women heads of households in Tamil Nadu",
                1,
            ),
            (
                "PMFBY Crop Insurance",
                "பயிர் காப்பீட்டுத் திட்டம்",
                "Insurance",
                "Full crop loss coverage for natural calamities",
                "All notified crop farmers in Tamil Nadu",
                0,
            ),
            (
                "Free Farm Electricity & Solar Pump",
                "இலவச விவசாய மின்சாரம் & சூரிய சக்தி பம்பு",
                "Subsidy",
                "Up to 70% subsidy on solar irrigation pumps",
                "Registered agricultural landowners",
                0,
            ),
        ]
        cur.executemany(
            """
            INSERT INTO namma_schemes (title, title_ta, category, benefit, eligibility, saved_offline)
            VALUES (?, ?, ?, ?, ?, ?)
            """,
            schemes,
        )

    if cur.execute("SELECT COUNT(*) FROM namma_crops").fetchone()[0] == 0:
        crops = [
            (
                "Paddy (Kuruvai)",
                "நெல் (குறுவை)",
                "Vegetative Stage",
                "Maintain 2–3 cm standing water. Watch for leaf folder moths after evening rain.",
                "Moderate",
            ),
            (
                "Banana (Poovan)",
                "வாழை (பூவன்)",
                "Bunch Emergence",
                "Apply potash fertilizer and prop stems against gusty winds.",
                "Low",
            ),
            (
                "Groundnut",
                "நிலக்கடலை",
                "Flowering",
                "Ensure light irrigation and check soil calcium for pod filling.",
                "Low",
            ),
        ]
        cur.executemany(
            """
            INSERT INTO namma_crops (crop_name, crop_ta, stage, advisory, alert_level)
            VALUES (?, ?, ?, ?, ?)
            """,
            crops,
        )

    conn.commit()
    conn.close()


init_namma_db()


class NammaAuthRequest(BaseModel):
    provider: str = "google"
    name: Optional[str] = None
    village: Optional[str] = None
    phone_or_email: Optional[str] = None


class NammaQueryRequest(BaseModel):
    query_text: str = Field(..., min_length=1, max_length=800)
    is_voice: bool = False
    category: Optional[str] = None


class CropDiagnoseRequest(BaseModel):
    crop_name: str = Field(..., min_length=1, max_length=100)
    symptom: str = Field(..., min_length=2, max_length=500)


class LanguageUpdateRequest(BaseModel):
    language: str = Field(..., pattern="^(ta|en)$")


def _generate_rural_response(q: str) -> tuple[str, str]:
    ql = q.lower()
    if any(k in ql for k in ["pm", "kisan", "scheme", "திட்டம்", "உரிமை", "subsidy", "மகளிர்", "காப்பீடு"]):
        return (
            "PM-KISAN திட்டத்தில் ஆண்டுக்கு ₹6,000 (மூன்று தவணைகளில் ₹2,000) நேரடியாக வங்கிக் கணக்கில் பெறலாம். அருகிலுள்ள இ-சேவை (e-Sevai) மையத்தில் ஆதார் மற்றும் நிலப் பட்டாவுடன் விண்ணப்பிக்கலாம்.",
            "schemes",
        )
    if any(k in ql for k in ["weather", "rain", "மழை", "வானிலை", "வானிலை"]):
        return (
            "இன்று தஞ்சாவூர் & டெல்டா பகுதிகளில் லேசான மேகமூட்டத்துடன் 31°C வெப்பநிலை இருக்கும். மாலை நேரத்தில் லேசான மழைக்கு வாய்ப்புள்ளதால் உரம் தெளிப்பதை நாளை காலைக்கு மாற்றவும்.",
            "weather",
        )
    if any(k in ql for k in ["paddy", "rice", "pest", "crop", "நெல்", "பயிர்", "புழு", "உரம்", "banana", "வாழை"]):
        return (
            "பயிர் ஆலோசனை: 3% வேப்ப எண்ணெய் (Neem Oil) மற்றும் ஒட்டுப் பசை கலந்து மாலை வேளையில் தெளிக்கவும். மண் ஈரப்பதத்தை 2–3 செ.மீ அளவில் பராமரிக்கவும்.",
            "agriculture",
        )
    if any(k in ql for k in ["health", "hospital", "மருத்துவம்", "சுகாதாரம்", "108", "fever"]):
        return (
            "அவசர மருத்துவ உதவிக்கு 108 அல்லது 104-ஐ அழைக்கவும். அருகிலுள்ள ஆரம்ப சுகாதார நிலையத்தில் (PHC) இலவச பரிசோதனை மற்றும் மருந்துகள் கிடைக்கும்.",
            "health",
        )
    return (
        "வணக்கம்! உங்கள் கேள்விக்கு நன்றி. விவசாய ஆலோசனை, அரசுத் திட்டங்கள், வானிலை மற்றும் அன்றாட சேவைகளுக்கு தமிழ் அல்லது ஆங்கிலத்தில் தொடர்ந்து கேளுங்கள் — ஆஃப்லைனிலும் முக்கிய தகவல்கள் சேமிக்கப்பட்டுள்ளன.",
        "general",
    )


@router.post("/auth/google")
def google_signin(payload: NammaAuthRequest):
    conn = _get_conn()
    cur = conn.cursor()
    row = cur.execute("SELECT * FROM namma_user WHERE id = 1").fetchone()
    name = payload.name or (row["name"] if row else "Muthuvel")
    village = payload.village or (row["village"] if row else "Thanjavur")
    cur.execute(
        "UPDATE namma_user SET name = ?, village = ?, auth_provider = ?, logged_in = 1 WHERE id = 1",
        (name, village, payload.provider),
    )
    conn.commit()
    user = dict(cur.execute("SELECT * FROM namma_user WHERE id = 1").fetchone())
    conn.close()
    user["logged_in"] = bool(user["logged_in"])
    return user


@router.post("/auth/signout")
def namma_signout():
    conn = _get_conn()
    conn.execute("UPDATE namma_user SET logged_in = 0 WHERE id = 1")
    conn.commit()
    conn.close()
    return {"logged_in": False}


@router.patch("/language")
def update_namma_language(payload: LanguageUpdateRequest):
    conn = _get_conn()
    conn.execute("UPDATE namma_user SET language = ? WHERE id = 1", (payload.language,))
    conn.commit()
    conn.close()
    return {"language": payload.language}


@router.get("/home")
def get_namma_home():
    conn = _get_conn()
    user = dict(conn.execute("SELECT * FROM namma_user WHERE id = 1").fetchone())
    user["logged_in"] = bool(user["logged_in"])
    recent = [
        dict(r)
        for r in conn.execute("SELECT * FROM namma_queries ORDER BY id DESC LIMIT 5").fetchall()
    ]
    offline_schemes = conn.execute(
        "SELECT COUNT(*) FROM namma_schemes WHERE saved_offline = 1"
    ).fetchone()[0]
    conn.close()
    return {
        "user": user,
        "greeting_ta": f"வணக்கம் {user['name']}!",
        "greeting_en": f"Vanakkam, {user['name']}",
        "weather": {
            "location": user["village"],
            "temp_c": 31,
            "condition": "Partly Cloudy • Light Evening Breeze",
            "condition_ta": "மிதமான மேகமூட்டம் • மாலை காற்று",
        },
        "offline_cached_count": offline_schemes + 3,
        "quick_prompts": [
            "நெல் பயிர் பூச்சி கட்டுப்பாடு",
            "PM-KISAN திட்டம் தகுதி என்ன?",
            "இன்றைய வானிலை அறிக்கை",
            "அருகிலுள்ள உழவர் சந்தை விலை",
        ],
        "recent_queries": recent,
    }


@router.get("/queries")
def get_queries():
    conn = _get_conn()
    rows = [
        dict(r)
        for r in conn.execute("SELECT * FROM namma_queries ORDER BY id DESC LIMIT 30").fetchall()
    ]
    conn.close()
    return {"queries": rows}


@router.post("/query")
def ask_namma_ai(payload: NammaQueryRequest):
    answer, detected_cat = _generate_rural_response(payload.query_text)
    cat = payload.category or detected_cat
    now = datetime.now(timezone.utc).isoformat()
    conn = _get_conn()
    cur = conn.cursor()
    cur.execute(
        """
        INSERT INTO namma_queries (query_text, response_text, category, is_voice, created_at)
        VALUES (?, ?, ?, ?, ?)
        """,
        (payload.query_text, answer, cat, int(payload.is_voice), now),
    )
    conn.commit()
    qid = cur.lastrowid
    row = dict(conn.execute("SELECT * FROM namma_queries WHERE id = ?", (qid,)).fetchone())
    conn.close()
    return row


@router.get("/agriculture")
def get_agriculture():
    conn = _get_conn()
    crops = [dict(r) for r in conn.execute("SELECT * FROM namma_crops ORDER BY id ASC").fetchall()]
    conn.close()
    return {
        "crops": crops,
        "mandi_prices": [
            {"crop": "Paddy (ADT-43)", "price": "₹2,320 / quintal", "trend": "+4%"},
            {"crop": "Banana (Poovan)", "price": "₹420 / bunch", "trend": "+2%"},
            {"crop": "Groundnut", "price": "₹6,450 / quintal", "trend": "Stable"},
        ],
    }


@router.post("/agriculture/diagnose")
def diagnose_crop(payload: CropDiagnoseRequest):
    advice = (
        f"{payload.crop_name}: '{payload.symptom}' அறிகுறிக்கு ஆரம்ப கட்டமாக வேப்ப எண்ணெய் 3% "
        "அல்லது உயிர் பூச்சிக்கொல்லி (Pseudomonas) பயன்படுத்தவும். 3 நாட்களில் முன்னேற்றம் இல்லாவிட்டால் அருகிலுள்ள வேளாண் விரிவாக்க மையத்தை அணுகவும்."
    )
    now = datetime.now(timezone.utc).isoformat()
    conn = _get_conn()
    conn.execute(
        """
        INSERT INTO namma_queries (query_text, response_text, category, is_voice, created_at)
        VALUES (?, ?, 'agriculture', 0, ?)
        """,
        (f"{payload.crop_name}: {payload.symptom}", advice, now),
    )
    conn.commit()
    conn.close()
    return {"crop_name": payload.crop_name, "diagnosis": advice}


@router.get("/schemes")
def get_schemes(q: Optional[str] = None, category: Optional[str] = None):
    conn = _get_conn()
    rows = [dict(r) for r in conn.execute("SELECT * FROM namma_schemes ORDER BY id ASC").fetchall()]
    conn.close()
    for r in rows:
        r["saved_offline"] = bool(r["saved_offline"])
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
        ]
    return {"schemes": rows}


@router.post("/schemes/{scheme_id}/toggle-offline")
def toggle_scheme_offline(scheme_id: int):
    conn = _get_conn()
    row = conn.execute("SELECT * FROM namma_schemes WHERE id = ?", (scheme_id,)).fetchone()
    if not row:
        conn.close()
        raise HTTPException(status_code=404, detail="Scheme not found")
    new_val = 0 if row["saved_offline"] else 1
    conn.execute("UPDATE namma_schemes SET saved_offline = ? WHERE id = ?", (new_val, scheme_id))
    conn.commit()
    conn.close()
    return {"scheme_id": scheme_id, "saved_offline": bool(new_val)}
