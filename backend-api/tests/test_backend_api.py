import asyncio
import os
import sys
import tempfile
from pathlib import Path

import pytest

_TMP_DB = os.path.join(tempfile.gettempdir(), "namma_ai_test.db")
if os.path.exists(_TMP_DB):
    os.remove(_TMP_DB)
os.environ["DATABASE_PATH"] = _TMP_DB

sys.path.insert(0, str(Path(__file__).resolve().parents[1]))

from fastapi.testclient import TestClient  # noqa: E402
from main import app  # noqa: E402


client = TestClient(app)


def test_health_and_public_endpoints():
    r = client.get("/health")
    assert r.status_code == 200
    assert r.json()["status"] == "ok"

    s = client.get("/api/schemes")
    assert s.status_code == 200
    assert len(s.json()["schemes"]) >= 4

    a = client.get("/api/agriculture")
    assert a.status_code == 200
    assert len(a.json()["crops"]) >= 3

    d = client.get("/api/services/daily")
    assert d.status_code == 200
    assert "services" in d.json()


def test_auth_register_login_and_otp_validation():
    reg = client.post(
        "/api/auth/register",
        json={
            "name": "Deepika",
            "email_or_phone": "deepika_test@namma.ai",
            "password": "Password123!",
            "village": "Thanjavur",
            "language": "ta",
        },
    )
    assert reg.status_code == 201
    token = reg.json()["access_token"]
    assert token

    login = client.post(
        "/api/auth/login",
        json={"email_or_phone": "deepika_test@namma.ai", "password": "Password123!"},
    )
    assert login.status_code == 200
    assert login.json()["access_token"]

    # Without SMTP configured, /otp/send must return 503 (never fake-succeed)
    prev_pass = os.environ.get("SMTP_PASS", "")
    os.environ["SMTP_PASS"] = ""
    try:
        otp_send = client.post("/api/auth/otp/send", json={"email": "deepika_test@namma.ai"})
        assert otp_send.status_code == 503
    finally:
        os.environ["SMTP_PASS"] = prev_pass

    otp_verify = client.post(
        "/api/auth/otp/verify",
        json={"email": "deepika_test@namma.ai", "otp": "123456"},
    )
    assert otp_verify.status_code == 400


def test_saved_crud_and_analytics():
    created = client.post(
        "/api/saved",
        json={
            "item_type": "Agriculture",
            "title": "Paddy Guide",
            "content": "Maintain 2-3 cm water",
            "meta_data": "{}",
        },
    )
    assert created.status_code in (200, 201)
    saved_list = client.get("/api/saved")
    assert saved_list.status_code == 200
    items = saved_list.json()["saved_items"]
    assert any(i["title"] == "Paddy Guide" for i in items)

    analytics = client.get("/api/analytics")
    assert analytics.status_code == 200
    assert "metrics" in analytics.json()

    # Empty voice transcript must fail validation (422)
    voice_bad = client.post("/api/voice/query", json={"transcript": "", "language": "ta"})
    assert voice_bad.status_code == 422

    # Google/Firebase login must reject missing or forged id_token (401, never bypass)
    google_no_tok = client.post("/api/auth/google", json={"provider": "google"})
    assert google_no_tok.status_code == 401
    google_bad_tok = client.post(
        "/api/auth/google",
        json={"provider": "google", "id_token": "forged.jwt.token"},
    )
    assert google_bad_tok.status_code == 401

    # Agriculture image upload must reject non-image/non-pdf files (400)
    diag_bad = client.post(
        "/api/agriculture/diagnose",
        data={"crop_name": "Paddy", "symptom": "spots", "language": "ta"},
        files={"image": ("notes.txt", b"not-an-image", "text/plain")},
    )
    assert diag_bad.status_code == 400

    # Stateless otp_token verification must succeed even if email_otps table has no row
    from routers.auth import _create_otp_token, _hash_otp
    import time

    test_email = "another_farmer@gmail.com"
    otp_code = "654321"
    otp_token = _create_otp_token(test_email, _hash_otp(test_email, otp_code), time.time() + 120)
    verify_ok = client.post(
        "/api/auth/otp/verify",
        json={"email": test_email, "otp": otp_code, "otp_token": otp_token},
    )
    assert verify_ok.status_code == 200
    assert verify_ok.json()["user"]["email_or_phone"] == test_email
    assert verify_ok.json()["access_token"]

    # MIME detection handles application/octet-stream with JPEG/PDF magic bytes
    from utils.media import detect_upload_mime

    assert detect_upload_mime(
        content_bytes=b"\xff\xd8\xff\xe0\x00\x10JFIF",
        declared_content_type="application/octet-stream",
        filename="leaf.jpg",
    ) == "image/jpeg"
    assert detect_upload_mime(
        content_bytes=b"%PDF-1.4\n",
        declared_content_type="application/octet-stream",
        filename="report.pdf",
    ) == "application/pdf"


def test_weather_question_uses_live_weather_context_in_chat(monkeypatch):
    from routers import chat

    captured = {}

    async def weather_context(query):
        assert query == "What is the weather today?"
        return "Verified live weather for Thanjavur: clear, 29 °C."

    async def answer_ai(**kwargs):
        captured.update(kwargs)
        return "It is clear and 29 °C in Thanjavur."

    monkeypatch.setattr(chat, "get_weather_context", weather_context)
    monkeypatch.setattr(chat, "ask_ai_model", answer_ai)

    response = client.post(
        "/api/chat",
        json={"query_text": "What is the weather today?", "language": "en"},
    )

    assert response.status_code == 200
    assert response.json()["response_text"] == "It is clear and 29 °C in Thanjavur."
    assert "Verified live weather" in captured["context_text"]


def test_voice_weather_question_uses_requested_location_without_ai(monkeypatch):
    from routers import voice

    weather = {
        "location": "Ramanathapuram",
        "temp_c": 32.4,
        "condition_en": "Partly Cloudy",
        "condition_ta": "பகுதி மேகமூட்டம்",
        "feels_like_c": 35.1,
        "humidity_percent": 61,
        "wind_kmh": 12.5,
        "forecast": [
            {
                "date": "2026-07-14",
                "condition_en": "Partly Cloudy",
                "condition_ta": "பகுதி மேகமூட்டம்",
                "temp_max_c": 34.0,
                "temp_min_c": 27.0,
                "rain_chance": 15,
            },
            {
                "date": "2026-07-15",
                "condition_en": "Light Rain",
                "condition_ta": "லேசான மழை",
            },
        ],
    }

    async def weather_for_query(query):
        assert query in (
            "What is the weather in Ramanathapuram?",
            "ராமநாதபுரத்தில் வானிலை எப்படி இருக்கு?",
        )
        return weather

    async def answer_ai(**kwargs):
        raise AssertionError("Weather questions should not call the paid AI provider.")

    monkeypatch.setattr(voice, "get_weather_for_query", weather_for_query)
    monkeypatch.setattr(voice, "ask_ai_model", answer_ai)

    response = client.post(
        "/api/voice/query",
        json={
            "transcript": "What is the weather in Ramanathapuram?",
            "language": "en",
        },
    )

    assert response.status_code == 200
    assert "Ramanathapuram" in response.json()["response_text"]
    assert "32.4°C" in response.json()["response_text"]
    assert "Feels like 35.1°C" in response.json()["response_text"]
    assert "Rain probability 15%" in response.json()["response_text"]
    assert response.json()["tts_locale"] == "en-IN"

    tamil_response = client.post(
        "/api/voice/query",
        json={
            "transcript": "ராமநாதபுரத்தில் வானிலை எப்படி இருக்கு?",
            "language": "ta",
        },
    )
    assert tamil_response.status_code == 200
    assert "Ramanathapuram" in tamil_response.json()["response_text"]
    assert "பகுதி மேகமூட்டம்" in tamil_response.json()["response_text"]
    assert tamil_response.json()["tts_locale"] == "ta-IN"


def test_voice_weather_without_location_asks_for_city():
    response = client.post(
        "/api/voice/query",
        json={"transcript": "What is the weather today?", "language": "en"},
    )

    assert response.status_code == 200
    assert response.json()["response_text"] == (
        "Which city or town should I check the weather for?"
    )


def test_voice_ambiguous_weather_location_asks_user_to_choose(monkeypatch):
    from routers import voice
    from services.weather_service import WeatherLocationAmbiguousError

    async def ambiguous_weather(query):
        raise WeatherLocationAmbiguousError(
            "Springfield",
            ["Springfield, Illinois, United States", "Springfield, Missouri, United States"],
        )

    monkeypatch.setattr(voice, "get_weather_for_query", ambiguous_weather)
    response = client.post(
        "/api/voice/query",
        json={
            "transcript": "What is the weather in Springfield?",
            "language": "en",
        },
    )

    assert response.status_code == 200
    assert "Illinois" in response.json()["response_text"]
    assert "Missouri" in response.json()["response_text"]
    assert "Which one do you mean?" in response.json()["response_text"]


def test_weather_context_requires_live_data(monkeypatch):
    from services import weather_service

    async def unavailable_weather(city):
        return {"live": False}

    monkeypatch.setattr(weather_service, "get_live_weather", unavailable_weather)

    with pytest.raises(RuntimeError, match="Live weather is temporarily unavailable"):
        asyncio.run(
            weather_service.get_weather_context(
                "What is the weather in Thanjavur today?"
            )
        )


def test_ocr_scan_returns_provider_text_and_rejects_invalid_images(monkeypatch):
    from routers import ocr

    calls = []

    async def extracted_text(**kwargs):
        calls.append(kwargs)
        return "Recognized test text: DOCUMENT QA 123"

    monkeypatch.setattr(ocr, "ask_ai_model", extracted_text)
    test_png = b"\x89PNG\r\n\x1a\n" + (b"\x00" * 24)

    response = client.post(
        "/api/ocr/scan",
        data={"doc_type": "general", "language": "en"},
        files={"file": ("qa.png", test_png, "image/png")},
    )

    assert response.status_code == 200
    assert response.json()["extracted_text"] == "Recognized test text: DOCUMENT QA 123"
    assert calls[0]["image_bytes"] == test_png
    assert calls[0]["image_mime"] == "image/png"

    invalid = client.post(
        "/api/ocr/scan",
        data={"doc_type": "general", "language": "en"},
        files={"file": ("notes.txt", b"not an image", "text/plain")},
    )

    assert invalid.status_code == 400
    assert len(calls) == 1


def test_ocr_scan_succeeds_when_jwt_user_missing_in_ephemeral_db(monkeypatch):
    from routers import ocr
    from utils.security import create_access_token

    async def extracted_text(**kwargs):
        return "பட்டா எண்: 456"

    monkeypatch.setattr(ocr, "ask_ai_model", extracted_text)
    token = create_access_token(user_id=999999, subject="ephemeral@example.com")
    test_png = b"\x89PNG\r\n\x1a\n" + (b"\x00" * 24)

    response = client.post(
        "/api/ocr/scan",
        headers={"Authorization": f"Bearer {token}"},
        data={"doc_type": "patta", "language": "ta"},
        files={"file": ("patta.png", test_png, "image/png")},
    )

    assert response.status_code == 200
    assert response.json()["extracted_text"] == "பட்டா எண்: 456"


if __name__ == "__main__":
    test_health_and_public_endpoints()
    test_auth_register_login_and_otp_validation()
    test_saved_crud_and_analytics()
    print("ALL_BACKEND_TESTS_PASSED")
