from datetime import datetime, timezone
from typing import Optional
from fastapi import APIRouter, Depends

from database import get_conn
from schemas import OfflineSyncRequest
from utils.security import get_optional_user_id

router = APIRouter(prefix="/api/offline", tags=["offline"])


@router.post("/sync")
def sync_offline_data(
    payload: OfflineSyncRequest,
    user_id: Optional[int] = Depends(get_optional_user_id),
):
    """
    Synchronizes offline client queries and returns the latest fresh offline knowledge bundle.
    """
    now = datetime.now(timezone.utc).isoformat()
    conn = get_conn()
    cur = conn.cursor()

    synced_count = 0
    for q in payload.queries:
        query_text = q.get("query_text")
        response_text = q.get("response_text", "Answered via local SQLite offline cache.")
        category = q.get("category", "general")
        is_voice = 1 if q.get("is_voice") else 0
        if query_text:
            cur.execute(
                """
                INSERT INTO chat_history (user_id, query_text, response_text, category, is_voice, source, created_at)
                VALUES (?, ?, ?, ?, ?, 'offline_sync', ?)
                """,
                (user_id, query_text, response_text, category, is_voice, now),
            )
            cur.execute(
                """
                INSERT INTO analytics (user_id, query_category, query_length, response_time_ms, is_voice, is_offline, created_at)
                VALUES (?, ?, ?, ?, ?, 1, ?)
                """,
                (user_id, category, len(query_text), 120, is_voice, now),
            )
            synced_count += 1

    conn.commit()

    # Package fresh knowledge bundle for local SQLite
    schemes = [dict(r) for r in conn.execute("SELECT * FROM schemes").fetchall()]
    crops = [dict(r) for r in conn.execute("SELECT * FROM crops").fetchall()]
    guides = [dict(r) for r in conn.execute("SELECT * FROM health_guides").fetchall()]
    conn.close()

    return {
        "status": "synced",
        "synced_queries_count": synced_count,
        "server_timestamp": now,
        "knowledge_bundle": {
            "schemes": schemes,
            "crops": crops,
            "health_guides": guides,
        },
    }
