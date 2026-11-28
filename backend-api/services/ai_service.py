import base64
import os
import re
from typing import Optional

import httpx


def _clean_env(name: str, default: str = "") -> str:
    raw = os.getenv(name, default)
    # Remove accidental newlines, escaped \n/\r, quotes, and whitespace from Vercel env vars
    cleaned = raw.replace("\\n", "").replace("\\r", "").strip().strip('"').strip("'")
    return re.sub(r"\s+", "", cleaned)


def is_ai_configured() -> bool:
    key = _clean_env("AI_MODEL_API_KEY")
    return bool(key and key != "your_ai_key_here")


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
    Calls the configured Gemini REST API using AI_MODEL_API_KEY from environment.
    Supports multimodal queries, document analysis, and response length controls.
    """
    api_key = _clean_env("AI_MODEL_API_KEY")
    if not api_key or api_key == "your_ai_key_here":
        raise RuntimeError(
            "AI_MODEL_API_KEY is not configured in backend-api/.env. "
            "Please add a valid Gemini API key to enable live AI responses."
        )

    model = _clean_env("AI_MODEL_NAME", "gemini-flash-lite-latest") or "gemini-flash-lite-latest"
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

    full_prompt = f"{role_prefix}\n{lang_instruction}\n{length_instruction}"
    if context_text:
        full_prompt += f"\n\nDocument/Reference Context:\n{context_text}"
    full_prompt += f"\n\nUser Question: {prompt}"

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

    url = f"https://generativelanguage.googleapis.com/v1beta/models/{model}:generateContent?key={api_key}"
    async with httpx.AsyncClient(timeout=25.0) as client:
        resp = await client.post(url, json={"contents": [{"parts": parts}]})
        if resp.status_code >= 400:
            raise RuntimeError(f"AI provider error ({resp.status_code}): {resp.text[:300]}")
        data = resp.json()
        candidates = data.get("candidates") or []
        if not candidates:
            raise RuntimeError("AI provider returned no candidates.")
        text_parts = candidates[0].get("content", {}).get("parts", [])
        answer = "".join(p.get("text", "") for p in text_parts).strip()
        if not answer:
            raise RuntimeError("AI provider returned an empty response.")
        return answer
