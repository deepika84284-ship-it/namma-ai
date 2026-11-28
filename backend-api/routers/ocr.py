import os
from datetime import datetime, timezone
from typing import Optional
from fastapi import APIRouter, Depends, File, Form, HTTPException, UploadFile

from database import get_conn
from services.ai_service import ask_ai_model
from utils.security import get_optional_user_id

router = APIRouter(prefix="/api/ocr", tags=["ocr"])


@router.post("/scan")
async def scan_document(
    file: UploadFile = File(...),
    doc_type: str = Form("general"),
    language: str = Form("ta"),
    user_id: Optional[int] = Depends(get_optional_user_id),
):
    """
    Accepts an uploaded image or PDF document (Patta, Chitta, Ration Card, Scheme Notice),
    extracts the text using multimodal AI, summarizes the key details,
    and saves to database.
    """
    content_bytes = await file.read()
    if not content_bytes:
        raise HTTPException(status_code=400, detail="Empty document file provided.")

    mime_type = file.content_type or "image/jpeg"
    if mime_type not in ["image/jpeg", "image/png", "image/webp", "application/pdf"]:
        # default to image/jpeg if generic
        mime_type = "image/jpeg"

    ocr_prompt = (
        f"You are inspecting this rural document (Type: {doc_type}). "
        "Perform OCR: 1. Extract all legible text verbatim. "
        "2. Identify Document Title, Beneficiary / Applicant Name, Application / Survey Numbers, and Important Dates. "
        "3. Provide a clear 2-3 bullet summary in natural Tamil and English explaining what this document is and what actions are required."
    )

    try:
        extracted = await ask_ai_model(
            prompt=ocr_prompt,
            language=language,
            system_role="document_ocr",
            response_length="detailed",
            image_bytes=content_bytes,
            image_mime=mime_type,
        )
    except Exception as exc:
        raise HTTPException(status_code=503, detail=f"OCR analysis failed: {str(exc)}")

    now = datetime.now(timezone.utc).isoformat()
    conn = get_conn()
    cur = conn.cursor()
    cur.execute(
        """
        INSERT INTO documents_ocr (user_id, doc_type, file_name, extracted_text, summary, created_at)
        VALUES (?, ?, ?, ?, ?, ?)
        """,
        (user_id, doc_type, file.filename or "scanned_doc.jpg", extracted, extracted[:300], now),
    )
    doc_id = cur.lastrowid
    conn.commit()
    conn.close()

    return {
        "id": doc_id,
        "file_name": file.filename or "scanned_doc.jpg",
        "doc_type": doc_type,
        "extracted_text": extracted,
        "summary": extracted[:300],
        "created_at": now,
    }


@router.post("/ask")
async def ask_about_document(
    doc_id: int = Form(...),
    question: str = Form(...),
    language: str = Form("ta"),
):
    """Ask questions specifically about a scanned document."""
    conn = get_conn()
    row = conn.execute("SELECT * FROM documents_ocr WHERE id = ?", (doc_id,)).fetchone()
    conn.close()
    if not row:
        raise HTTPException(status_code=404, detail="Document not found.")

    doc_context = row["extracted_text"]
    prompt = f"Scanned Document Content:\n{doc_context}\n\nUser Question about this document:\n{question}"

    try:
        answer = await ask_ai_model(
            prompt=prompt,
            language=language,
            system_role="document_ocr",
            response_length="simple",
        )
    except Exception as exc:
        raise HTTPException(status_code=503, detail=str(exc))

    return {
        "doc_id": doc_id,
        "question": question,
        "answer": answer,
    }
