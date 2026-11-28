import os
from datetime import datetime, timezone
from typing import Optional

from fastapi import APIRouter, Header, HTTPException

from database import get_conn
from schemas import AppReleaseRequest

router = APIRouter(prefix="/api/app", tags=["app-update"])


def _parse_version_tuple(version: str) -> tuple[int, ...]:
    parts = []
    for chunk in version.strip().lstrip("vV").split("."):
        digits = "".join(ch for ch in chunk if ch.isdigit())
        parts.append(int(digits) if digits else 0)
    return tuple(parts)


def _get_latest_release(platform: str) -> dict:
    env_apk_url = os.getenv("APP_APK_URL", "").strip()
    env_version = os.getenv("APP_LATEST_VERSION", "").strip()
    env_code_raw = os.getenv("APP_LATEST_VERSION_CODE", "").strip()

    if env_apk_url and (env_version or env_code_raw):
        return {
            "platform": platform,
            "version_name": env_version or "1.0.0",
            "version_code": int(env_code_raw) if env_code_raw.isdigit() else 1,
            "min_supported_version_code": int(os.getenv("APP_MIN_VERSION_CODE", "1") or "1"),
            "apk_url": env_apk_url,
            "release_notes": os.getenv(
                "APP_RELEASE_NOTES",
                "Bug fixes and performance improvements.",
            ),
            "release_notes_ta": os.getenv(
                "APP_RELEASE_NOTES_TA",
                "பிழை திருத்தங்கள் மற்றும் செயல்திறன் மேம்பாடுகள்.",
            ),
            "force_update": os.getenv("APP_FORCE_UPDATE", "false").lower() in ("1", "true", "yes"),
            "file_size_mb": os.getenv("APP_FILE_SIZE_MB", ""),
            "published_at": datetime.now(timezone.utc).isoformat(),
        }

    conn = get_conn()
    row = conn.execute(
        """
        SELECT * FROM app_releases
        WHERE platform = ?
        ORDER BY version_code DESC, id DESC
        LIMIT 1
        """,
        (platform,),
    ).fetchone()
    conn.close()

    if row:
        data = dict(row)
        data["force_update"] = bool(data.get("force_update", 0))
        return data

    return {
        "platform": platform,
        "version_name": "1.0.0",
        "version_code": 1,
        "min_supported_version_code": 1,
        "apk_url": "",
        "release_notes": "Initial release",
        "release_notes_ta": "முதல் பதிப்பு",
        "force_update": False,
        "file_size_mb": "",
        "published_at": datetime.now(timezone.utc).isoformat(),
    }


@router.get("/update")
def check_app_update(
    current_version: str = "1.0.0",
    version_code: int = 1,
    platform: str = "android",
):
    latest = _get_latest_release(platform)
    latest_code = int(latest["version_code"])
    min_code = int(latest.get("min_supported_version_code", 1))
    apk_url = (latest.get("apk_url") or "").strip()

    newer_by_code = latest_code > version_code
    newer_by_semver = (
        latest_code == version_code
        and _parse_version_tuple(latest["version_name"]) > _parse_version_tuple(current_version)
    )
    update_available = bool(apk_url) and (newer_by_code or newer_by_semver)
    force_update = update_available and (
        bool(latest.get("force_update", False)) or version_code < min_code
    )

    return {
        "platform": platform,
        "current_version": current_version,
        "current_version_code": version_code,
        "latest_version": latest["version_name"],
        "latest_version_code": latest_code,
        "min_supported_version_code": min_code,
        "update_available": update_available,
        "force_update": force_update,
        "apk_url": apk_url,
        "release_notes": latest.get("release_notes", ""),
        "release_notes_ta": latest.get("release_notes_ta", ""),
        "file_size_mb": latest.get("file_size_mb", ""),
        "published_at": latest.get("published_at", ""),
    }


@router.post("/update")
def publish_app_update(
    payload: AppReleaseRequest,
    x_admin_key: Optional[str] = Header(default=None),
):
    expected_key = os.getenv("ADMIN_UPDATE_KEY", "").strip()
    if expected_key and x_admin_key != expected_key:
        raise HTTPException(status_code=403, detail="Invalid or missing X-Admin-Key")

    now = datetime.now(timezone.utc).isoformat()
    conn = get_conn()
    cur = conn.cursor()
    cur.execute(
        """
        INSERT INTO app_releases (
            platform,
            version_name,
            version_code,
            min_supported_version_code,
            apk_url,
            release_notes,
            release_notes_ta,
            force_update,
            file_size_mb,
            published_at
        )
        VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?)
        """,
        (
            payload.platform,
            payload.version_name,
            payload.version_code,
            payload.min_supported_version_code,
            payload.apk_url.strip(),
            payload.release_notes.strip(),
            payload.release_notes_ta.strip(),
            1 if payload.force_update else 0,
            payload.file_size_mb.strip(),
            now,
        ),
    )
    release_id = cur.lastrowid
    conn.commit()
    row = conn.execute("SELECT * FROM app_releases WHERE id = ?", (release_id,)).fetchone()
    conn.close()
    result = dict(row)
    result["force_update"] = bool(result.get("force_update", 0))
    return {"status": "published", "release": result}


@router.get("/releases")
def list_app_releases(platform: str = "android", limit: int = 10):
    conn = get_conn()
    rows = conn.execute(
        """
        SELECT * FROM app_releases
        WHERE platform = ?
        ORDER BY version_code DESC, id DESC
        LIMIT ?
        """,
        (platform, max(1, min(limit, 50))),
    ).fetchall()
    conn.close()
    releases = []
    for r in rows:
        item = dict(r)
        item["force_update"] = bool(item.get("force_update", 0))
        releases.append(item)
    return {"releases": releases}
