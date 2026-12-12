import base64
import hashlib
import hmac
import json
import os
import secrets
import time
from pathlib import Path
from typing import Optional

from fastapi import Depends, HTTPException, status
from fastapi.security import HTTPAuthorizationCredentials, HTTPBearer

JWT_SECRET = os.getenv("JWT_SECRET", "namma-ai-dev-secret-change-in-env")
FIREBASE_CREDS_PATH = os.getenv("FIREBASE_CREDENTIALS_PATH", "./firebase-admin.json")

bearer_scheme = HTTPBearer(auto_error=False)


def hash_password(password: str) -> str:
    """Hash password with PBKDF2-HMAC-SHA256 and a random 16-byte salt."""
    salt = secrets.token_hex(16)
    dk = hashlib.pbkdf2_hmac("sha256", password.encode("utf-8"), salt.encode("utf-8"), 120_000)
    return f"pbkdf2_sha256${salt}${dk.hex()}"


def verify_password(password: str, stored_hash: str) -> bool:
    try:
        algo, salt, hex_digest = stored_hash.split("$", 2)
        if algo != "pbkdf2_sha256":
            return False
        dk = hashlib.pbkdf2_hmac("sha256", password.encode("utf-8"), salt.encode("utf-8"), 120_000)
        return hmac.compare_digest(dk.hex(), hex_digest)
    except Exception:
        return False


def create_access_token(user_id: int, subject: str, expires_in_sec: int = 86400 * 7) -> str:
    payload = {
        "sub": str(user_id),
        "identity": subject,
        "exp": int(time.time()) + expires_in_sec,
    }
    raw = json.dumps(payload, separators=(",", ":")).encode("utf-8")
    b64 = base64.urlsafe_b64encode(raw).decode("ascii").rstrip("=")
    sig = hmac.new(JWT_SECRET.encode("utf-8"), b64.encode("ascii"), hashlib.sha256).hexdigest()
    return f"{b64}.{sig}"


def decode_access_token(token: str) -> Optional[dict]:
    try:
        b64, sig = token.split(".", 1)
        expected = hmac.new(JWT_SECRET.encode("utf-8"), b64.encode("ascii"), hashlib.sha256).hexdigest()
        if not hmac.compare_digest(sig, expected):
            return None
        padded = b64 + "=" * (-len(b64) % 4)
        payload = json.loads(base64.urlsafe_b64decode(padded).decode("utf-8"))
        if payload.get("exp", 0) < int(time.time()):
            return None
        return payload
    except Exception:
        return None


def get_optional_user_id(
    creds: Optional[HTTPAuthorizationCredentials] = Depends(bearer_scheme),
) -> Optional[int]:
    if not creds:
        return None
    payload = decode_access_token(creds.credentials)
    if not payload:
        raise HTTPException(
            status_code=status.HTTP_401_UNAUTHORIZED,
            detail="Invalid or expired token",
        )
    return int(payload["sub"])


def is_firebase_configured() -> bool:
    return (
        Path(FIREBASE_CREDS_PATH).is_file()
        or bool(os.getenv("FIREBASE_SERVICE_ACCOUNT_JSON", "").strip())
        or bool(os.getenv("FIREBASE_PROJECT_ID", "namma-ai-4cb70").strip())
    )


def verify_firebase_id_token(id_token: str) -> dict:
    """
    Verifies a Firebase ID JWT cryptographically against Google's official
    Firebase X.509 certificates (securetoken@system.gserviceaccount.com).
    Raises HTTPException(401) if invalid or expired.
    """
    if not id_token or not id_token.strip():
        raise HTTPException(
            status_code=status.HTTP_401_UNAUTHORIZED,
            detail="Firebase ID token is required.",
        )

    project_id = os.getenv("FIREBASE_PROJECT_ID", "namma-ai-4cb70").strip() or "namma-ai-4cb70"
    try:
        from google.auth.transport import requests as google_requests
        from google.oauth2 import id_token as google_id_token

        claims = google_id_token.verify_firebase_token(
            id_token.strip(),
            google_requests.Request(),
            audience=project_id,
        )
        if not claims or not claims.get("sub"):
            raise ValueError("Missing Firebase subject claim.")
        return claims
    except Exception as exc:
        raise HTTPException(
            status_code=status.HTTP_401_UNAUTHORIZED,
            detail=f"Invalid or expired Firebase ID token: {exc}",
        )
