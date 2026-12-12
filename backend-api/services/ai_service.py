import asyncio
import base64
import logging
import os
import re
from typing import Optional

import httpx

logger = logging.getLogger(__name__)
DEFAULT_GROQ_VISION_MODEL = "qwen/qwen3.8-27b"
_AI_HTTP_CLIENTS: dict[int, httpx.AsyncClient] = {}
_ORIGINAL_ASYNC_CLIENT = httpx.AsyncClient


def _get_ai_http_client() -> httpx.AsyncClient:
    if httpx.AsyncClient is not _ORIGINAL_ASYNC_CLIENT:
        return httpx.AsyncClient(timeout=20.0)
    try:
        loop_id = id(asyncio.get_running_loop())
    except RuntimeError:
        loop_id = 0
    client = _AI_HTTP_CLIENTS.get(loop_id)
    if client is None or getattr(client, "is_closed", False):
        client = httpx.AsyncClient(
            timeout=httpx.Timeout(24.0, connect=6.0),
            limits=httpx.Limits(max_keepalive_connections=10, max_connections=20),
        )
        _AI_HTTP_CLIENTS[loop_id] = client
    return client


class AIProviderError(RuntimeError):
    def __init__(self, provider: str, status_code: int, code: str, message: str):
        self.provider = provider
        self.status_code = status_code
        self.code = code
        code_suffix = f" {code}" if code else ""
        super().__init__(f"{provider} error (HTTP {status_code}{code_suffix}): {message}")


def _clean_env(name: str, default: str = "") -> str:
    raw = os.getenv(name, default)
    # Remove accidental newlines, escaped \n/\r, quotes, and whitespace from Vercel env vars
    cleaned = raw.replace("\\n", "").replace("\\r", "").strip().strip('"').strip("'")
    return re.sub(r"\s+", "", cleaned)


def _is_valid_key(key: str) -> bool:
    return bool(key and key not in ("your_ai_key_here", "your_groq_key_here"))


def _provider_error_fields(resp: httpx.Response) -> tuple[str, str]:
    try:
        body = resp.json()
    except ValueError:
        return "", resp.reason_phrase or "Provider request failed."

    error = body.get("error", {}) if isinstance(body, dict) else {}
    if not isinstance(error, dict):
        return "", "Provider request failed."
    code = str(error.get("status") or error.get("code") or "")
    message = str(error.get("message") or resp.reason_phrase or "Provider request failed.")
    return code, message[:240]


def _gemini_quota_details(resp: httpx.Response) -> str:
    try:
        body = resp.json()
    except ValueError:
        return ""
    error = body.get("error", {}) if isinstance(body, dict) else {}
    details = error.get("details", []) if isinstance(error, dict) else []
    labels = []
    for detail in details:
        if not isinstance(detail, dict) or not str(detail.get("@type", "")).endswith("QuotaFailure"):
            continue
        for violation in detail.get("violations", []):
            if not isinstance(violation, dict):
                continue
            metric = str(violation.get("quotaMetric") or "").strip()
            quota_id = str(violation.get("quotaId") or "").strip()
            label = " / ".join(part for part in (metric, quota_id) if part)
            if label and label not in labels:
                labels.append(label)
    return "; ".join(labels[:3])


def is_ai_configured() -> bool:
    gemini_key = _clean_env("AI_MODEL_API_KEY")
    groq_key = _clean_env("GROQ_API_KEY")
    return _is_valid_key(gemini_key) or _is_valid_key(groq_key)


async def _ask_gemini(
    api_key: str,
    full_prompt: str,
    image_bytes: Optional[bytes] = None,
    image_mime: Optional[str] = None,
) -> str:
    configured_model = _clean_env("AI_MODEL_NAME", "gemini-flash-lite-latest") or "gemini-flash-lite-latest"
    candidate_models = []
    for m in (configured_model, "gemini-flash-lite-latest", "gemini-flash-latest", "gemini-3.8-flash"):
        if m and m not in candidate_models:
            candidate_models.append(m)

    parts = [{"text": full_prompt}]
    if image_bytes and image_mime:
        parts.append(
            {
                "inline_data": {
                    "mime_type": image_mime,
                    "data": base64.b64encode(image_bytes).decode("ascii"),
                }
            }
        )

    headers = {
        "Content-Type": "application/json",
        "X-goog-api-key": api_key,
    }

    last_err: Optional[str] = None
    client = _get_ai_http_client()
    for model in candidate_models:
        url = f"https://generativelanguage.googleapis.com/v1beta/models/{model}:generateContent"
        try:
            resp = await client.post(
                url,
                headers=headers,
                json={"contents": [{"parts": parts}]},
            )
        except httpx.TimeoutException:
            last_err = f"Gemini timeout on model {model}"
            continue

        if resp.status_code == 429:
            code, _ = _provider_error_fields(resp)
            quota_details = _gemini_quota_details(resp)
            message = "quota/rate limit exceeded"
            if quota_details:
                message += f" ({quota_details})"
            logger.warning(
                "Gemini quota/rate limit reached; model=%s status=%s code=%s quota=%s",
                model,
                resp.status_code,
                code,
                quota_details or "unspecified",
            )
            raise AIProviderError("Gemini", resp.status_code, code, message)
        if resp.status_code in (404, 503):
            last_err = f"Gemini error ({resp.status_code}) on {model}: {resp.text[:200]}"
            continue
        if resp.status_code >= 400:
            code, message = _provider_error_fields(resp)
            raise AIProviderError("Gemini", resp.status_code, code, message)

        data = resp.json()
        candidates = data.get("candidates") or []
        if not candidates:
            last_err = f"Gemini returned no candidates for {model}."
            continue
        text_parts = candidates[0].get("content", {}).get("parts", [])
        answer = "".join(p.get("text", "") for p in text_parts).strip()
        if not answer:
            last_err = f"Gemini returned an empty response for {model}."
            continue
        return answer

    raise RuntimeError(last_err or "All Gemini models failed.")


async def _ask_groq(
    api_key: str,
    system_prompt: str,
    user_prompt: str,
    image_bytes: Optional[bytes] = None,
    image_mime: Optional[str] = None,
) -> str:
    model = _clean_env("GROQ_MODEL_NAME", "openai/gpt-oss-120b") or "openai/gpt-oss-120b"
    user_content: object = user_prompt
    if image_bytes and image_mime:
        model = _clean_env("GROQ_VISION_MODEL_NAME", DEFAULT_GROQ_VISION_MODEL) or DEFAULT_GROQ_VISION_MODEL
        b64 = base64.b64encode(image_bytes).decode("ascii")
        user_content = [
            {"type": "text", "text": user_prompt},
            {"type": "image_url", "image_url": {"url": f"data:{image_mime};base64,{b64}"}},
        ]

    payload = {
        "model": model,
        "messages": [
            {"role": "system", "content": system_prompt},
            {"role": "user", "content": user_content},
        ],
        "temperature": 0.4,
        "max_completion_tokens": 900,
    }
    headers = {
        "Authorization": f"Bearer {api_key}",
        "Content-Type": "application/json",
    }
    client = _get_ai_http_client()
    resp = await client.post(
        "https://api.groq.com/openai/v1/chat/completions",
        headers=headers,
        json=payload,
    )
    if resp.status_code >= 400:
        code, message = _provider_error_fields(resp)
        logger.warning(
            "Groq provider request failed: model=%s status=%s code=%s",
            model,
            resp.status_code,
            code,
        )
        raise AIProviderError("Groq", resp.status_code, code, message)
    data = resp.json()
    choices = data.get("choices") or []
    if not choices:
        raise RuntimeError("Groq returned no choices.")
    answer = (choices[0].get("message", {}).get("content") or "").strip()
    if not answer:
        raise RuntimeError("Groq returned an empty response.")
    return answer


async def ask_ai_model(
    prompt: str,
    language: str = "ta",
    system_role: str = "general",
    response_length: str = "simple",
    context_text: Optional[str] = None,
    image_bytes: Optional[bytes] = None,
    image_mime: Optional[str] = None,
) -> str:
    """
    Calls Google Gemini (primary) and falls back to Groq open-source Llama models
    when GROQ_API_KEY is configured. Supports multimodal queries, document analysis,
    and Namma AI role/language/length controls.
    """
    gemini_key = _clean_env("AI_MODEL_API_KEY")
    groq_key = _clean_env("GROQ_API_KEY")
    has_gemini = _is_valid_key(gemini_key)
    has_groq = _is_valid_key(groq_key)

    if not has_gemini and not has_groq:
        raise RuntimeError(
            "No AI key is configured. Add AI_MODEL_API_KEY (Gemini) or GROQ_API_KEY (Groq) "
            "in backend-api/.env or Vercel environment variables."
        )
    lang_instruction = (
        "Respond clearly in simple, natural Tamil (தமிழ்) suitable for rural users. "
        "Also understand Tanglish (Tamil written in English) seamlessly."
        if language == "ta"
        else "Respond clearly in simple, easy-to-understand English."
    )

    length_instruction = {
        "short": "Provide a very concise answer in 1 or 2 clear sentences.",
        "simple": "Provide a clear, easy-to-understand answer in 1 to 2 bullet points or short paragraphs.",
        "detailed": "Provide a thorough, step-by-step practical answer with full instructions.",
    }.get(response_length, "Provide a clear, easy-to-understand answer.")

    role_prefix = {
        "agriculture": (
            "You are Namma AI, an expert Tamil Nadu agricultural advisor. "
            "Give practical farming advice, crop remedies, and fertilizer timing grounded in TNAU recommendations."
        ),
        "health": (
            "You are Namma AI, a rural health awareness assistant. NEVER diagnose diseases; "
            "always give safe, general health/nutrition tips and recommend visiting a PHC or dialing 108/104."
        ),
        "schemes": (
            "You are Namma AI, a Tamil Nadu & Central Government welfare schemes advisor. "
            "Guide users on eligibility, required documents, and official e-Sevai / CSC application steps."
        ),
        "document_ocr": (
            "You are Namma AI Document Assistant. Carefully inspect this uploaded document / certificate, "
            "extract the key details (Names, Numbers, Dates, Eligibility, Beneficiary, Important Notices), "
            "and explain it clearly in simple Tamil and English."
        ),
    }.get(system_role, "You are Namma AI, a helpful rural Tamil & English voice and chat assistant.")

    system_prompt = f"{role_prefix}\n{lang_instruction}\n{length_instruction}"
    user_prompt = f"Document/Reference Context:\n{context_text}\n\nUser Question: {prompt}" if context_text else f"User Question: {prompt}"
    full_prompt = f"{system_prompt}\n\n{user_prompt}"

    last_error: Optional[Exception] = None
    if has_gemini:
        try:
            return await _ask_gemini(
                api_key=gemini_key,
                full_prompt=full_prompt,
                image_bytes=image_bytes,
                image_mime=image_mime,
            )
        except Exception as exc:
            last_error = exc
            if not has_groq:
                raise RuntimeError(str(exc)) from exc
            logger.warning(
                "Gemini request failed; trying Groq fallback (status=%s code=%s)",
                getattr(exc, "status_code", "unknown"),
                getattr(exc, "code", "unknown"),
            )

    if has_groq and image_mime != "application/pdf":
        try:
            return await _ask_groq(
                api_key=groq_key,
                system_prompt=system_prompt,
                user_prompt=user_prompt,
                image_bytes=image_bytes,
                image_mime=image_mime,
            )
        except Exception as exc:
            if last_error is not None:
                raise RuntimeError(
                    f"Gemini failed: {last_error}; Groq fallback failed: {exc}"
                ) from exc
            raise RuntimeError(str(exc)) from exc

    raise RuntimeError(str(last_error) if last_error else "No AI provider available.")
