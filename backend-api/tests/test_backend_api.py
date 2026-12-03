import os
import sys
import tempfile
from pathlib import Path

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

    # Agriculture image upload must reject non-image files (400)
    diag_bad = client.post(
        "/api/agriculture/diagnose",
        data={"crop_name": "Paddy", "symptom": "spots", "language": "ta"},
        files={"image": ("notes.txt", b"not-an-image", "text/plain")},
    )
    assert diag_bad.status_code == 400


if __name__ == "__main__":
    test_health_and_public_endpoints()
    test_auth_register_login_and_otp_validation()
    test_saved_crud_and_analytics()
    print("ALL_BACKEND_TESTS_PASSED")
