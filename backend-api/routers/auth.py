from datetime import datetime, timezone
from fastapi import APIRouter, HTTPException, status

from database import get_conn
from schemas import GoogleAuthRequest, LoginRequest, RegisterRequest
from utils.security import create_access_token, hash_password, is_firebase_configured, verify_password

router = APIRouter(prefix="/api/auth", tags=["auth"])


@router.post("/register", status_code=status.HTTP_201_CREATED)
def register(payload: RegisterRequest):
    conn = get_conn()
    existing = conn.execute(
        "SELECT id FROM users WHERE email_or_phone = ?", (payload.email_or_phone,)
    ).fetchone()
    if existing:
        conn.close()
        raise HTTPException(status_code=400, detail="Account already exists")

    now = datetime.now(timezone.utc).isoformat()
    pw_hash = hash_password(payload.password)
    cur = conn.cursor()
    cur.execute(
        """
        INSERT INTO users (name, email_or_phone, password_hash, village, language, auth_provider, created_at)
        VALUES (?, ?, ?, ?, ?, 'local', ?)
        """,
        (payload.name, payload.email_or_phone, pw_hash, payload.village, payload.language, now),
    )
    conn.commit()
    uid = cur.lastrowid
    conn.close()
    token = create_access_token(uid, payload.email_or_phone)
    return {
        "access_token": token,
        "token_type": "bearer",
        "user": {
            "id": uid,
            "name": payload.name,
            "email_or_phone": payload.email_or_phone,
            "village": payload.village,
            "language": payload.language,
        },
    }


@router.post("/login")
def login(payload: LoginRequest):
    conn = get_conn()
    user = conn.execute(
        "SELECT * FROM users WHERE email_or_phone = ?", (payload.email_or_phone,)
    ).fetchone()
    conn.close()
    if not user or not user["password_hash"] or not verify_password(payload.password, user["password_hash"]):
        raise HTTPException(status_code=401, detail="Invalid credentials")

    token = create_access_token(user["id"], user["email_or_phone"])
    return {
        "access_token": token,
        "token_type": "bearer",
        "user": {
            "id": user["id"],
            "name": user["name"],
            "email_or_phone": user["email_or_phone"],
            "village": user["village"],
            "language": user["language"],
        },
    }


@router.post("/google")
def google_or_guest_login(payload: GoogleAuthRequest):
    if payload.provider == "firebase" and not is_firebase_configured():
        raise HTTPException(
            status_code=503,
            detail="Firebase Admin credentials (firebase-admin.json) are not configured on the server.",
        )

    identity = f"{payload.provider}@namma.local"
    conn = get_conn()
    user = conn.execute("SELECT * FROM users WHERE email_or_phone = ?", (identity,)).fetchone()
    now = datetime.now(timezone.utc).isoformat()
    if not user:
        cur = conn.cursor()
        cur.execute(
            """
            INSERT INTO users (name, email_or_phone, village, language, auth_provider, created_at)
            VALUES (?, ?, ?, 'ta', ?, ?)
            """,
            (
                payload.name or "Muthuvel",
                identity,
                payload.village or "Thanjavur",
                payload.provider,
                now,
            ),
        )
        conn.commit()
        user = conn.execute("SELECT * FROM users WHERE id = ?", (cur.lastrowid,)).fetchone()
    conn.close()

    token = create_access_token(user["id"], user["email_or_phone"])
    return {
        "access_token": token,
        "token_type": "bearer",
        "firebase_configured": is_firebase_configured(),
        "user": {
            "id": user["id"],
            "name": user["name"],
            "email_or_phone": user["email_or_phone"],
            "village": user["village"],
            "language": user["language"],
            "auth_provider": user["auth_provider"],
        },
    }


@router.post("/logout")
def logout():
    return {"logged_out": True}
