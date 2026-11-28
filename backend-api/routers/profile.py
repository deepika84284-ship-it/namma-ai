from typing import Optional
from fastapi import APIRouter, Depends, HTTPException

from database import get_conn
from schemas import LanguageRequest, ProfileUpdateRequest
from utils.security import get_optional_user_id

router = APIRouter(prefix="/api/profile", tags=["profile"])


def _get_target_user(conn, user_id: Optional[int]):
    if user_id is not None:
        row = conn.execute("SELECT * FROM users WHERE id = ?", (user_id,)).fetchone()
    else:
        row = conn.execute("SELECT * FROM users ORDER BY id ASC LIMIT 1").fetchone()
    return row


@router.get("")
def get_profile(user_id: Optional[int] = Depends(get_optional_user_id)):
    conn = get_conn()
    row = _get_target_user(conn, user_id)
    offline_schemes = conn.execute("SELECT COUNT(*) FROM schemes WHERE saved_offline = 1").fetchone()[0]
    conn.close()
    if not row:
        return {
            "name": "Muthuvel",
            "village": "Thanjavur",
            "language": "ta",
            "offline_cached_count": offline_schemes,
        }
    return {
        "id": row["id"],
        "name": row["name"],
        "email_or_phone": row["email_or_phone"],
        "village": row["village"],
        "language": row["language"],
        "offline_cached_count": offline_schemes,
    }


@router.patch("")
def update_profile(
    payload: ProfileUpdateRequest,
    user_id: Optional[int] = Depends(get_optional_user_id),
):
    conn = get_conn()
    row = _get_target_user(conn, user_id)
    if not row:
        conn.close()
        raise HTTPException(status_code=404, detail="User profile not found")

    name = payload.name or row["name"]
    village = payload.village or row["village"]
    language = payload.language or row["language"]
    conn.execute(
        "UPDATE users SET name = ?, village = ?, language = ? WHERE id = ?",
        (name, village, language, row["id"]),
    )
    conn.commit()
    conn.close()
    return {"id": row["id"], "name": name, "village": village, "language": language}


@router.patch("/language")
def update_language(
    payload: LanguageRequest,
    user_id: Optional[int] = Depends(get_optional_user_id),
):
    conn = get_conn()
    row = _get_target_user(conn, user_id)
    if row:
        conn.execute("UPDATE users SET language = ? WHERE id = ?", (payload.language, row["id"]))
        conn.commit()
    conn.close()
    return {"language": payload.language}
