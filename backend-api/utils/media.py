from pathlib import Path
from typing import Optional

SUPPORTED_IMAGE_MIMES = {"image/jpeg", "image/png", "image/webp"}
SUPPORTED_DOCUMENT_MIMES = SUPPORTED_IMAGE_MIMES | {"application/pdf"}

_EXT_TO_MIME = {
    ".jpg": "image/jpeg",
    ".jpeg": "image/jpeg",
    ".png": "image/png",
    ".webp": "image/webp",
    ".pdf": "application/pdf",
}


def detect_upload_mime(
    *,
    content_bytes: bytes,
    declared_content_type: Optional[str] = None,
    filename: Optional[str] = None,
) -> str:
    """Resolve upload MIME type from declared header, magic bytes, or filename extension."""
    raw_ct = (declared_content_type or "").lower().split(";")[0].strip()
    if raw_ct == "image/jpg":
        raw_ct = "image/jpeg"
    if raw_ct in SUPPORTED_DOCUMENT_MIMES:
        return raw_ct

    # Inspect magic bytes first (handles Dart http's default application/octet-stream)
    if content_bytes.startswith(b"\xff\xd8\xff"):
        return "image/jpeg"
    if content_bytes.startswith(b"\x89PNG\r\n\x1a\n"):
        return "image/png"
    if len(content_bytes) >= 12 and content_bytes[:4] == b"RIFF" and content_bytes[8:12] == b"WEBP":
        return "image/webp"
    if content_bytes.startswith(b"%PDF"):
        return "application/pdf"

    if filename:
        ext = Path(filename).suffix.lower()
        if ext in _EXT_TO_MIME:
            return _EXT_TO_MIME[ext]

    return raw_ct or "application/octet-stream"
