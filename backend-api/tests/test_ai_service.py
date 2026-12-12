import asyncio
import base64
import sys
from pathlib import Path

import pytest

sys.path.insert(0, str(Path(__file__).resolve().parents[1]))

from services import ai_service


class FakeResponse:
    def __init__(self, status_code, body):
        self.status_code = status_code
        self._body = body
        self.reason_phrase = "Request failed"
        self.text = str(body)

    def json(self):
        return self._body


def test_gemini_quota_error_stops_model_retries(monkeypatch):
    calls = []

    class FakeClient:
        async def __aenter__(self):
            return self

        async def __aexit__(self, exc_type, exc, traceback):
            return None

        async def post(self, url, headers, json):
            calls.append(url)
            return FakeResponse(
                429,
                {
                    "error": {
                        "code": 429,
                        "status": "RESOURCE_EXHAUSTED",
                        "message": "Quota exceeded",
                        "details": [
                            {
                                "@type": "type.googleapis.com/google.rpc.QuotaFailure",
                                "violations": [
                                    {
                                        "quotaMetric": "generate_content_free_tier_requests",
                                        "quotaId": "GenerateRequestsPerDay",
                                    }
                                ],
                            }
                        ],
                    }
                },
            )

    monkeypatch.setattr(ai_service.httpx, "AsyncClient", lambda **kwargs: FakeClient())
    monkeypatch.setenv("AI_MODEL_NAME", "gemini-flash-lite-latest")

    with pytest.raises(ai_service.AIProviderError, match="quota/rate limit exceeded"):
        asyncio.run(
            ai_service._ask_gemini(
                api_key="test-key",
                full_prompt="Extract the readable text.",
                image_bytes=b"test-image",
                image_mime="image/png",
            )
        )

    assert len(calls) == 1


def test_gemini_quota_failure_falls_back_to_groq_result(monkeypatch):
    captured = {}

    async def gemini_failure(**kwargs):
        raise ai_service.AIProviderError(
            "Gemini", 429, "RESOURCE_EXHAUSTED", "quota/rate limit exceeded"
        )

    async def groq_success(**kwargs):
        captured.update(kwargs)
        return "Extracted text: TEST DOCUMENT 123"

    monkeypatch.setenv("AI_MODEL_API_KEY", "test-gemini-key")
    monkeypatch.setenv("GROQ_API_KEY", "test-groq-key")
    monkeypatch.setattr(ai_service, "_ask_gemini", gemini_failure)
    monkeypatch.setattr(ai_service, "_ask_groq", groq_success)

    result = asyncio.run(
        ai_service.ask_ai_model(
            prompt="Read this document.",
            language="en",
            system_role="document_ocr",
            image_bytes=b"test-image",
            image_mime="image/png",
        )
    )

    assert result == "Extracted text: TEST DOCUMENT 123"
    assert captured["image_bytes"] == b"test-image"
    assert captured["image_mime"] == "image/png"


def test_groq_vision_request_uses_documented_model_and_image_payload(monkeypatch):
    captured = {}

    class FakeClient:
        async def __aenter__(self):
            return self

        async def __aexit__(self, exc_type, exc, traceback):
            return None

        async def post(self, url, headers, json):
            captured["url"] = url
            captured["headers"] = headers
            captured["payload"] = json
            return FakeResponse(
                200,
                {"choices": [{"message": {"content": "Extracted text: TEST DOCUMENT 123"}}]},
            )

    monkeypatch.setattr(ai_service.httpx, "AsyncClient", lambda **kwargs: FakeClient())
    monkeypatch.delenv("GROQ_VISION_MODEL_NAME", raising=False)

    result = asyncio.run(
        ai_service._ask_groq(
            api_key="test-groq-key",
            system_prompt="Read documents accurately.",
            user_prompt="Extract the readable text.",
            image_bytes=b"test-image",
            image_mime="image/png",
        )
    )

    image_part = captured["payload"]["messages"][1]["content"][1]["image_url"]["url"]
    expected_image = base64.b64encode(b"test-image").decode("ascii")
    assert result == "Extracted text: TEST DOCUMENT 123"
    assert captured["url"] == "https://api.groq.com/openai/v1/chat/completions"
    assert captured["payload"]["model"] == "qwen/qwen3.8-27b"
    assert image_part == f"data:image/png;base64,{expected_image}"
    assert captured["payload"]["max_completion_tokens"] == 900


def test_failed_groq_fallback_returns_both_provider_errors(monkeypatch):
    async def gemini_failure(**kwargs):
        raise ai_service.AIProviderError(
            "Gemini", 429, "RESOURCE_EXHAUSTED", "quota/rate limit exceeded"
        )

    async def groq_failure(**kwargs):
        raise ai_service.AIProviderError(
            "Groq", 404, "model_not_found", "Vision model unavailable."
        )

    monkeypatch.setenv("AI_MODEL_API_KEY", "test-gemini-key")
    monkeypatch.setenv("GROQ_API_KEY", "test-groq-key")
    monkeypatch.setattr(ai_service, "_ask_gemini", gemini_failure)
    monkeypatch.setattr(ai_service, "_ask_groq", groq_failure)

    with pytest.raises(RuntimeError, match="Gemini failed.*Groq fallback failed"):
        asyncio.run(
            ai_service.ask_ai_model(
                prompt="Read this document.",
                image_bytes=b"test-image",
                image_mime="image/png",
            )
        )
