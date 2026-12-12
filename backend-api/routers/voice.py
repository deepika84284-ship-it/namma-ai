from datetime import datetime, timezone
from typing import Optional
from fastapi import APIRouter, Depends, HTTPException

from database import get_conn
from schemas import VoiceQueryRequest
from services.ai_service import ask_ai_model
from services.weather_service import (
    WeatherQueryError,
    format_weather_answer,
    get_weather_for_query,
)
from utils.security import get_optional_user_id

router = APIRouter(prefix="/api/voice", tags=["voice"])


@router.post("/query")
async def voice_query(
    payload: VoiceQueryRequest,
    user_id: Optional[int] = Depends(get_optional_user_id),
):
    try:
        weather = await get_weather_for_query(payload.transcript)
    except WeatherQueryError as exc:
        answer = exc.localized_message(payload.language)
    except Exception as exc:
        raise HTTPException(status_code=503, detail=str(exc))
    else:
        if weather is not None:
            answer = format_weather_answer(weather, payload.language)
        else:
            try:
                answer = await ask_ai_model(
                    prompt=payload.transcript,
                    language=payload.language,
                    system_role="general",
                    response_length=payload.response_length or "simple",
                    context_text=None,
                )
            except Exception as exc:
                raise HTTPException(status_code=503, detail=str(exc))

    now = datetime.now(timezone.utc).isoformat()
    conn = get_conn()
    cur = conn.cursor()
    cur.execute(
        """
        INSERT INTO chat_history (user_id, query_text, response_text, category, is_voice, source, created_at)
        VALUES (?, ?, ?, 'voice', 1, 'ai', ?)
        """,
        (user_id, payload.transcript, answer, now),
    )
    conn.commit()
    row = dict(conn.execute("SELECT * FROM chat_history WHERE id = ?", (cur.lastrowid,)).fetchone())
    conn.close()
    row["tts_locale"] = "ta-IN" if payload.language == "ta" else "en-IN"
    return row
