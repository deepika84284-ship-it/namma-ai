from datetime import datetime, timezone
from typing import Optional
from fastapi import APIRouter, Depends, HTTPException
from fastapi.security import HTTPAuthorizationCredentials

from database import get_conn
from schemas import LanguageRequest, ProfileUpdateRequest
from utils.security import bearer_scheme, decode_access_token, get_optional_user_id

router = APIRouter(prefix="/api/profile", tags=["profile"])


def _get_target_user(
    conn,
    user_id: Optional[int],
    creds: Optional[HTTPAuthorizationCredentials] = None,
):
    if user_id is not None:
        row = conn.execute("SELECT * FROM users WHERE id = ?", (user_id,)).fetchone()
        if row:
            return row
    if creds:
        payload = decode_access_token(creds.credentials)
        identity = str((payload or {}).get("identity") or "").strip()
        if identity:
            row = conn.execute(
                "SELECT * FROM users WHERE email_or_phone = ? LIMIT 1",
                (identity,),
            ).fetchone()
            if row:
                return row
            now = datetime.now(timezone.utc).isoformat()
            cur = conn.cursor()
            cur.execute(
                """
                INSERT INTO users (name, email_or_phone, village, language, auth_provider, created_at)
                VALUES (?, ?, 'Thanjavur', 'ta', 'token', ?)
                """,
                (identity.split("@")[0] or "Farmer", identity, now),
            )
            conn.commit()
            return conn.execute("SELECT * FROM users WHERE id = ?", (cur.lastrowid,)).fetchone()
        return None
    return conn.execute("SELECT * FROM users ORDER BY id ASC LIMIT 1").fetchone()


@router.get("")
def get_profile(
    user_id: Optional[int] = Depends(get_optional_user_id),
    creds: Optional[HTTPAuthorizationCredentials] = Depends(bearer_scheme),
):
    conn = get_conn()
    row = _get_target_user(conn, user_id, creds)
    offline_schemes = conn.execute("SELECT COUNT(*) FROM schemes WHERE saved_offline = 1").fetchone()[0]
    conn.close()
    if not row:
        return {
            "name": "Farmer",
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
    creds: Optional[HTTPAuthorizationCredentials] = Depends(bearer_scheme),
):
    conn = get_conn()
    row = _get_target_user(conn, user_id, creds)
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
    creds: Optional[HTTPAuthorizationCredentials] = Depends(bearer_scheme),
):
    conn = get_conn()
    row = _get_target_user(conn, user_id, creds)
    if row:
        conn.execute("UPDATE users SET language = ? WHERE id = ?", (payload.language, row["id"]))
        conn.commit()
    conn.close()
    return {"language": payload.language}
