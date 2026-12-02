import os
import re
from datetime import datetime, timezone
from pathlib import Path
from typing import Optional

from fastapi import APIRouter, File, Form, Header, HTTPException, Request, UploadFile
from fastapi.responses import FileResponse, HTMLResponse

from database import get_conn
from schemas import AppReleaseRequest

router = APIRouter(prefix="/api/app", tags=["app-update"])

BASE_DIR = Path(__file__).resolve().parent.parent
_default_releases_dir = BASE_DIR / "releases"
if os.getenv("VERCEL") or not os.access(BASE_DIR, os.W_OK):
    RELEASES_DIR = Path(os.getenv("RELEASES_DIR", "/tmp/namma_releases"))
else:
    RELEASES_DIR = Path(os.getenv("RELEASES_DIR", str(_default_releases_dir)))
RELEASES_DIR.mkdir(parents=True, exist_ok=True)


def _parse_version_tuple(version: str) -> tuple[int, ...]:
    parts = []
    for chunk in version.strip().lstrip("vV").split("."):
        digits = "".join(ch for ch in chunk if ch.isdigit())
        parts.append(int(digits) if digits else 0)
    return tuple(parts)


def _safe_filename(name: str) -> str:
    clean = re.sub(r"[^A-Za-z0-9._-]", "_", Path(name).name)
    return clean or "namma-ai-release.apk"


def _insert_release(
    *,
    platform: str,
    version_name: str,
    version_code: int,
    min_supported_version_code: int,
    apk_url: str,
    release_notes: str,
    release_notes_ta: str,
    force_update: bool,
    file_size_mb: str,
) -> dict:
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
            platform,
            version_name,
            version_code,
            min_supported_version_code,
            apk_url.strip(),
            release_notes.strip(),
            release_notes_ta.strip(),
            1 if force_update else 0,
            file_size_mb.strip(),
            now,
        ),
    )
    release_id = cur.lastrowid
    conn.commit()
    row = conn.execute("SELECT * FROM app_releases WHERE id = ?", (release_id,)).fetchone()
    conn.close()
    result = dict(row)
    result["force_update"] = bool(result.get("force_update", 0))
    return result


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

    result = _insert_release(
        platform=payload.platform,
        version_name=payload.version_name,
        version_code=payload.version_code,
        min_supported_version_code=payload.min_supported_version_code,
        apk_url=payload.apk_url,
        release_notes=payload.release_notes,
        release_notes_ta=payload.release_notes_ta,
        force_update=payload.force_update,
        file_size_mb=payload.file_size_mb,
    )
    return {"status": "published", "release": result}


@router.post("/upload-apk")
async def upload_apk_release(
    request: Request,
    file: UploadFile = File(...),
    version_name: str = Form(...),
    version_code: int = Form(...),
    min_supported_version_code: int = Form(1),
    release_notes: str = Form("New features and bug fixes."),
    release_notes_ta: str = Form("புதிய வசதிகள் மற்றும் செயல்திறன் மேம்பாடுகள்."),
    force_update: bool = Form(False),
    x_admin_key: Optional[str] = Header(default=None),
):
    expected_key = os.getenv("ADMIN_UPDATE_KEY", "").strip()
    if expected_key and x_admin_key != expected_key:
        raise HTTPException(status_code=403, detail="Invalid or missing X-Admin-Key")

    orig_name = file.filename or f"namma-ai-v{version_name}.apk"
    if not orig_name.lower().endswith(".apk"):
        raise HTTPException(status_code=400, detail="Only .apk files are supported")

    stored_name = _safe_filename(f"namma-ai-v{version_name}-c{version_code}.apk")
    dest_path = RELEASES_DIR / stored_name

    content = await file.read()
    dest_path.write_bytes(content)
    size_mb = f"{len(content) / (1024 * 1024):.1f}"

    base = str(request.base_url).rstrip("/")
    apk_url = f"{base}/api/app/download/{stored_name}"

    result = _insert_release(
        platform="android",
        version_name=version_name,
        version_code=version_code,
        min_supported_version_code=min_supported_version_code,
        apk_url=apk_url,
        release_notes=release_notes,
        release_notes_ta=release_notes_ta,
        force_update=force_update,
        file_size_mb=size_mb,
    )
    return {"status": "uploaded_and_published", "apk_url": apk_url, "release": result}


@router.get("/download/{filename}")
def download_apk(filename: str):
    safe_name = _safe_filename(filename)
    file_path = RELEASES_DIR / safe_name
    if not file_path.exists():
        raise HTTPException(status_code=404, detail="APK file not found")
    return FileResponse(
        path=file_path,
        media_type="application/vnd.android.package-archive",
        filename=safe_name,
    )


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


@router.get("/admin", response_class=HTMLResponse)
def apk_release_admin_page():
    return """<!doctype html>
<html lang="en">
<head>
  <meta charset="utf-8" />
  <meta name="viewport" content="width=device-width, initial-scale=1" />
  <title>Namma AI - Publish APK Update</title>
  <style>
    body { font-family: system-ui, sans-serif; background: #f3fbf6; color: #122318; margin: 0; padding: 24px; }
    .card { max-width: 520px; margin: 24px auto; background: #fff; border-radius: 24px; padding: 28px; box-shadow: 0 14px 30px rgba(15,81,50,.12); border: 1px solid #e2eae4; }
    h1 { margin: 0 0 6px; font-size: 22px; color: #0f5132; }
    p { margin: 0 0 18px; color: #53695a; font-size: 14px; }
    label { display: block; font-weight: 700; font-size: 13px; margin: 12px 0 6px; }
    input, textarea { width: 100%; box-sizing: border-box; padding: 10px 12px; border-radius: 12px; border: 1px solid #cbd5e1; font-size: 14px; }
    button { margin-top: 18px; width: 100%; padding: 13px; border: 0; border-radius: 14px; background: #16a34a; color: #fff; font-weight: 700; font-size: 15px; cursor: pointer; }
    .msg { margin-top: 14px; font-size: 13px; font-weight: 600; }
  </style>
</head>
<body>
  <div class="card">
    <h1>Namma AI — APK Release Publisher</h1>
    <p>Upload a new APK file to publish an OTA update for all mobile users.</p>
    <form id="f">
      <label>APK File (.apk)</label>
      <input type="file" name="file" accept=".apk" required />
      <label>Version Name (e.g. 1.2.0)</label>
      <input type="text" name="version_name" value="1.2.0" required />
      <label>Version Code (integer, e.g. 3)</label>
      <input type="number" name="version_code" value="3" min="1" required />
      <label>Release Notes (English)</label>
      <textarea name="release_notes" rows="2">New Claymorphism 3D UI, live weather & bug fixes.</textarea>
      <label>Release Notes (Tamil)</label>
      <textarea name="release_notes_ta" rows="2">புதிய 3D UI மற்றும் நேரடி வானிலை வசதி.</textarea>
      <label><input type="checkbox" name="force_update" style="width:auto;margin-right:8px;" /> Force Update</label>
      <button type="submit">Upload & Publish Update</button>
    </form>
    <div id="msg" class="msg"></div>
  </div>
  <script>
    document.getElementById('f').onsubmit = async (e) => {
      e.preventDefault();
      const msg = document.getElementById('msg');
      msg.textContent = 'Uploading APK...';
      const fd = new FormData(e.target);
      fd.set('force_update', e.target.force_update.checked ? 'true' : 'false');
      const r = await fetch('/api/app/upload-apk', { method: 'POST', body: fd });
      const d = await r.json();
      msg.textContent = r.ok ? 'Published! APK URL: ' + d.apk_url : 'Error: ' + JSON.stringify(d);
    };
  </script>
</body>
</html>"""
