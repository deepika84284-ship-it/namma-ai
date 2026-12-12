import base64
import hashlib
import hmac
import json
import os
import secrets
import smtplib
import time
from datetime import datetime, timezone
from email.message import EmailMessage
from fastapi import APIRouter, HTTPException, status
from pydantic import BaseModel

from database import get_conn
from schemas import GoogleAuthRequest, LoginRequest, RegisterRequest
from utils.security import (
    create_access_token,
    hash_password,
    is_firebase_configured,
    verify_firebase_id_token,
    verify_password,
)

router = APIRouter(prefix="/api/auth", tags=["auth"])


class OtpSendRequest(BaseModel):
    email: str


class OtpVerifyRequest(BaseModel):
    email: str
    otp: str
    otp_token: str | None = None
    name: str | None = None
    village: str | None = None


def _otp_secret() -> bytes:
    return os.getenv("JWT_SECRET", "namma-ai-dev-secret-change-in-env").encode("utf-8")


def _hash_otp(email: str, otp: str) -> str:
    return hmac.new(_otp_secret(), f"{email.lower()}:{otp}".encode("utf-8"), hashlib.sha256).hexdigest()


def _create_otp_token(email: str, otp_hash: str, expires_at: float) -> str:
    """Create a stateless HMAC-signed OTP token (contains only hashed OTP, for serverless instances)."""
    payload = {
        "email": email.lower(),
        "otp_hash": otp_hash,
        "exp": int(expires_at),
    }
    raw = json.dumps(payload, separators=(",", ":")).encode("utf-8")
    b64 = base64.urlsafe_b64encode(raw).decode("ascii").rstrip("=")
    sig = hmac.new(_otp_secret(), b64.encode("ascii"), hashlib.sha256).hexdigest()
    return f"{b64}.{sig}"


def _verify_otp_token(token: str, email: str, otp: str, now: float) -> str:
    """Validate stateless OTP token across serverless instances. Returns 'valid', 'expired', or 'invalid'."""
    try:
        b64, sig = token.strip().split(".", 1)
        expected_sig = hmac.new(_otp_secret(), b64.encode("ascii"), hashlib.sha256).hexdigest()
        if not hmac.compare_digest(sig, expected_sig):
            return "invalid"
        padded = b64 + "=" * (-len(b64) % 4)
        payload = json.loads(base64.urlsafe_b64decode(padded).decode("utf-8"))
        if str(payload.get("email", "")).lower() != email.lower():
            return "invalid"
        if float(payload.get("exp", 0)) < now:
            return "expired"
        expected_hash = _hash_otp(email, otp)
        if not hmac.compare_digest(expected_hash, str(payload.get("otp_hash", ""))):
            return "invalid"
        return "valid"
    except Exception:
        return "invalid"


def _send_otp_email(to_email: str, otp: str) -> None:
    host = os.getenv("SMTP_HOST", "").strip()
    port = int(os.getenv("SMTP_PORT", "587").strip() or "587")
    user = os.getenv("SMTP_USER", "").strip()
    password = os.getenv("SMTP_PASS", "").replace(" ", "").strip()
    sender = os.getenv("SMTP_FROM", user).strip() or user

    if not host or not user or not password:
        raise HTTPException(
            status_code=503,
            detail="Email OTP SMTP service is not configured (set SMTP_HOST, SMTP_USER, SMTP_PASS).",
        )

    msg = EmailMessage()
    msg["Subject"] = f"Namma AI Verification Code: {otp}"
    msg["From"] = f"Namma AI <{sender}>" if "<" not in sender else sender
    msg["To"] = to_email
    msg["Reply-To"] = sender
    msg.set_content(
        f"Vanakkam!\n\nYour Namma AI verification code is: {otp}\n\n"
        "This code expires in 5 minutes. Do not share it with anyone.\n"
        "If you did not request this code, you can safely ignore this email.\n"
    )
    msg.add_alternative(
        f"""
        <div style="font-family:Segoe UI,Arial,sans-serif;max-width:480px;margin:0 auto;padding:24px;border:1px solid #e2eae4;border-radius:16px;background:#ffffff;">
          <h2 style="color:#16834a;margin:0 0 8px;">Namma AI</h2>
          <p style="color:#122318;font-size:15px;margin:0 0 16px;">Vanakkam! Use the 6-digit verification code below to sign in:</p>
          <div style="background:#f0fdf4;border:1px solid #bbf7d0;border-radius:12px;padding:16px;text-align:center;font-size:28px;font-weight:800;letter-spacing:6px;color:#0f5132;">
            {otp}
          </div>
          <p style="color:#53695a;font-size:13px;margin:16px 0 0;">This code expires in 5 minutes. Do not share it with anyone.</p>
        </div>
        """,
        subtype="html",
    )
    try:
        if port == 465:
            with smtplib.SMTP_SSL(host, port, timeout=15) as server:
                server.ehlo()
                server.login(user, password)
                refused = server.send_message(msg)
        else:
            with smtplib.SMTP(host, port, timeout=15) as server:
                server.ehlo()
                server.starttls()
                server.ehlo()
                server.login(user, password)
                refused = server.send_message(msg)
        if refused:
            raise HTTPException(
                status_code=502,
                detail=f"Recipient email address was rejected by mail server: {list(refused.keys())}",
            )
    except HTTPException:
        raise
    except (smtplib.SMTPAuthenticationError, smtplib.SMTPServerDisconnected) as exc:
        raise HTTPException(
            status_code=503,
            detail=(
                "SMTP authentication rejected by mail server. "
                "For Gmail, use a 16-letter App Password from myaccount.google.com/apppasswords "
                f"({exc})."
            ),
        )
    except smtplib.SMTPException as exc:
        raise HTTPException(
            status_code=502,
            detail=f"SMTP delivery failed for {to_email}: {exc}",
        )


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
    if payload.provider in ("firebase", "google"):
        if not payload.id_token:
            raise HTTPException(
                status_code=status.HTTP_401_UNAUTHORIZED,
                detail="Firebase Google Sign-In requires a valid id_token.",
            )
        claims = verify_firebase_id_token(payload.id_token)
        firebase_uid = str(claims.get("sub", ""))
        verified_email = str(claims.get("email") or "").strip().lower()
        identity = verified_email or f"{firebase_uid}@firebase.namma.local"
        display_name = (
            payload.name
            or claims.get("name")
            or (verified_email.split("@")[0] if verified_email else "Farmer")
        )
    else:
        raise HTTPException(
            status_code=status.HTTP_400_BAD_REQUEST,
            detail="Unsupported auth provider. Use Firebase Google Sign-In or Email OTP.",
        )

    conn = get_conn()
    user = conn.execute(
        "SELECT * FROM users WHERE firebase_uid = ? OR email_or_phone = ? LIMIT 1",
        (firebase_uid, identity),
    ).fetchone()
    now = datetime.now(timezone.utc).isoformat()
    if not user:
        cur = conn.cursor()
        cur.execute(
            """
            INSERT INTO users (name, email_or_phone, village, language, auth_provider, firebase_uid, created_at)
            VALUES (?, ?, ?, 'ta', 'firebase_google', ?, ?)
            """,
            (
                display_name,
                identity,
                payload.village or "Thanjavur",
                firebase_uid,
                now,
            ),
        )
        conn.commit()
        user = conn.execute("SELECT * FROM users WHERE id = ?", (cur.lastrowid,)).fetchone()
    else:
        if not user["firebase_uid"]:
            conn.execute(
                "UPDATE users SET firebase_uid = ?, name = COALESCE(NULLIF(?, ''), name) WHERE id = ?",
                (firebase_uid, display_name, user["id"]),
            )
            conn.commit()
            user = conn.execute("SELECT * FROM users WHERE id = ?", (user["id"],)).fetchone()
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


@router.post("/otp/send")
def send_email_otp(payload: OtpSendRequest):
    email = payload.email.strip().lower()
    if "@" not in email or "." not in email.split("@")[-1]:
        raise HTTPException(status_code=400, detail="Valid email address required")

    now = time.time()
    conn = get_conn()
    recent = conn.execute(
        "SELECT created_at FROM email_otps WHERE email = ? ORDER BY id DESC LIMIT 1",
        (email,),
    ).fetchone()
    if recent and (now - float(recent["created_at"])) < 60:
        wait_sec = int(60 - (now - float(recent["created_at"])))
        conn.close()
        raise HTTPException(
            status_code=429,
            detail=f"Please wait {max(1, wait_sec)}s before requesting another OTP.",
        )

    otp = f"{secrets.randbelow(900000) + 100000}"
    otp_hash = _hash_otp(email, otp)
    expires_at = now + 300
    otp_token = _create_otp_token(email, otp_hash, expires_at)

    # Send email first; only persist if SMTP delivery succeeds
    try:
        _send_otp_email(email, otp)
    except HTTPException:
        conn.close()
        raise
    except Exception as exc:
        conn.close()
        raise HTTPException(status_code=502, detail=f"Failed to send OTP email: {exc}")

    conn.execute(
        "INSERT INTO email_otps (email, otp_hash, expires_at, attempts, created_at) VALUES (?, ?, ?, 0, ?)",
        (email, otp_hash, expires_at, now),
    )
    conn.commit()
    conn.close()
    return {
        "sent": True,
        "email": email,
        "otp_token": otp_token,
        "expires_in_seconds": 300,
        "cooldown_seconds": 60,
    }


@router.post("/otp/verify")
def verify_email_otp(payload: OtpVerifyRequest):
    email = payload.email.strip().lower()
    otp = payload.otp.strip()
    if len(otp) != 6 or not otp.isdigit():
        raise HTTPException(status_code=400, detail="6-digit numeric OTP required")

    now = time.time()
    conn = get_conn()
    verified_via_token = False
    if payload.otp_token and payload.otp_token.strip():
        token_status = _verify_otp_token(payload.otp_token, email, otp, now)
        if token_status == "expired":
            conn.close()
            raise HTTPException(status_code=400, detail="OTP has expired. Please request a new code.")
        if token_status == "valid":
            verified_via_token = True

    if not verified_via_token:
        row = conn.execute(
            "SELECT * FROM email_otps WHERE email = ? ORDER BY id DESC LIMIT 1",
            (email,),
        ).fetchone()
        if not row:
            conn.close()
            raise HTTPException(
                status_code=400,
                detail="OTP invalid or expired. Please request a new verification code.",
            )
        if float(row["expires_at"]) < now:
            conn.close()
            raise HTTPException(status_code=400, detail="OTP has expired. Please request a new code.")
        if int(row["attempts"]) >= 5:
            conn.close()
            raise HTTPException(status_code=429, detail="Too many invalid attempts. Request a new OTP.")

        expected_hash = _hash_otp(email, otp)
        if not hmac.compare_digest(expected_hash, row["otp_hash"]):
            conn.execute("UPDATE email_otps SET attempts = attempts + 1 WHERE id = ?", (row["id"],))
            conn.commit()
            conn.close()
            raise HTTPException(status_code=400, detail="Invalid OTP code")

    conn.execute("DELETE FROM email_otps WHERE email = ?", (email,))
    user = conn.execute("SELECT * FROM users WHERE email_or_phone = ?", (email,)).fetchone()
    now_iso = datetime.now(timezone.utc).isoformat()
    if not user:
        cur = conn.cursor()
        cur.execute(
            """
            INSERT INTO users (name, email_or_phone, village, language, auth_provider, created_at)
            VALUES (?, ?, ?, 'ta', 'email_otp', ?)
            """,
            (payload.name or email.split("@")[0], email, payload.village or "Thanjavur", now_iso),
        )
        conn.commit()
        user = conn.execute("SELECT * FROM users WHERE id = ?", (cur.lastrowid,)).fetchone()
    else:
        conn.commit()
    conn.close()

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
            "auth_provider": user["auth_provider"],
        },
    }
