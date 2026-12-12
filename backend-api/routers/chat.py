import time
from datetime import datetime, timezone
from typing import Optional
from fastapi import APIRouter, Depends, HTTPException

from database import get_conn
from schemas import ChatRequest
from services.ai_service import ask_ai_model
from services.weather_service import WeatherQueryError, get_weather_context
from utils.security import get_optional_user_id

router = APIRouter(prefix="/api/chat", tags=["chat"])


@router.post("")
async def chat_endpoint(
    payload: ChatRequest,
    user_id: Optional[int] = Depends(get_optional_user_id),
):
    start_time = time.time()
    conn = None
    rag_context = ""
    sources = []
    q_lower = payload.query_text.lower()
    try:
        conn = get_conn()
        schemes = conn.execute("SELECT title, title_ta, benefit, eligibility FROM schemes").fetchall()
        for s in schemes:
            if any(term in q_lower for term in [s["title"].lower(), s["title_ta"], "திட்டம்", "scheme", "kisan", "insurance"]):
                rag_context += f"Verified Scheme: {s['title']} ({s['title_ta']}). Benefit: {s['benefit']}. Eligibility: {s['eligibility']}\n"
                sources.append(f"{s['title_ta']} ({s['title']})")

        crops = conn.execute("SELECT crop_name, crop_ta, advisory FROM crops").fetchall()
        for c in crops:
            if c["crop_name"].lower() in q_lower or c["crop_ta"] in payload.query_text or "பயிர்" in payload.query_text:
                rag_context += f"Crop Guide: {c['crop_name']} ({c['crop_ta']}). Advisory: {c['advisory']}\n"
                sources.append(f"TNAU Agri Advisory - {c['crop_ta']}")
    except Exception:
        pass

    if not sources:
        sources.append("TNAU Agritech Portal & Tamil Nadu Government e-Sevai Service")

    weather_reply = None
    try:
        weather_context = await get_weather_context(payload.query_text)
    except WeatherQueryError as exc:
        weather_context = None
        weather_reply = exc.localized_message(payload.language)
    except RuntimeError as exc:
        if conn is not None:
            conn.close()
        raise HTTPException(status_code=503, detail=str(exc))

    context_parts = [part for part in (rag_context, weather_context) if part]
    try:
        answer = weather_reply or await ask_ai_model(
                prompt=payload.query_text,
                language=payload.language,
                system_role=payload.category or "general",
                response_length=payload.response_length or "simple",
                context_text="\n".join(context_parts) if context_parts else None,
            )
    except Exception as exc:
        if conn is not None:
            conn.close()
        raise HTTPException(status_code=503, detail=f"AI error: {exc}")

    elapsed_ms = int((time.time() - start_time) * 1000)
    now = datetime.now(timezone.utc).isoformat()
    row = {
        "id": int(time.time()),
        "user_id": user_id,
        "query_text": payload.query_text,
        "response_text": answer,
        "category": payload.category or "general",
        "is_voice": 0,
        "source": "ai",
        "created_at": now,
        "sources": sources,
        "response_time_ms": elapsed_ms,
    }
    try:
        if conn is None:
            conn = get_conn()
        cur = conn.cursor()
        cur.execute(
            """
            INSERT INTO chat_history (user_id, query_text, response_text, category, is_voice, source, created_at)
            VALUES (?, ?, ?, ?, 0, 'ai', ?)
            """,
            (user_id, payload.query_text, answer, payload.category or "general", now),
        )
        history_id = cur.lastrowid

        cur.execute(
            """
            INSERT INTO analytics (user_id, query_category, query_length, response_time_ms, is_voice, is_offline, created_at)
            VALUES (?, ?, ?, ?, 0, 0, ?)
            """,
            (user_id, payload.category or "general", len(payload.query_text), elapsed_ms, now),
        )
        conn.commit()
        db_row = conn.execute("SELECT * FROM chat_history WHERE id = ?", (history_id,)).fetchone()
        if db_row:
            row = dict(db_row)
            row["sources"] = sources
            row["response_time_ms"] = elapsed_ms
    except Exception:
        pass
    finally:
        if conn is not None:
            conn.close()
    return row
