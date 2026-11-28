from typing import Optional
from pydantic import BaseModel, Field


class RegisterRequest(BaseModel):
    name: str = Field(..., min_length=2, max_length=80)
    email_or_phone: str = Field(..., min_length=3, max_length=120)
    password: str = Field(..., min_length=6, max_length=128)
    village: str = Field("Thanjavur", max_length=80)
    language: str = Field("ta", pattern="^(ta|en)$")


class LoginRequest(BaseModel):
    email_or_phone: str = Field(..., min_length=3, max_length=120)
    password: str = Field(..., min_length=1, max_length=128)


class GoogleAuthRequest(BaseModel):
    provider: str = Field("google", pattern="^(google|guest|firebase)$")
    id_token: Optional[str] = None
    name: Optional[str] = Field(None, max_length=80)
    village: Optional[str] = Field(None, max_length=80)


class ProfileUpdateRequest(BaseModel):
    name: Optional[str] = Field(None, min_length=2, max_length=80)
    village: Optional[str] = Field(None, min_length=2, max_length=80)
    language: Optional[str] = Field(None, pattern="^(ta|en)$")


class LanguageRequest(BaseModel):
    language: str = Field(..., pattern="^(ta|en)$")


class ChatRequest(BaseModel):
    query_text: str = Field(..., min_length=1, max_length=1200)
    language: str = Field("ta", pattern="^(ta|en)$")
    category: Optional[str] = Field(None, max_length=40)
    response_length: Optional[str] = Field("simple", pattern="^(short|simple|detailed)$")


class VoiceQueryRequest(BaseModel):
    transcript: str = Field(..., min_length=1, max_length=1200)
    language: str = Field("ta", pattern="^(ta|en)$")
    response_length: Optional[str] = Field("simple", pattern="^(short|simple|detailed)$")


class HealthQueryRequest(BaseModel):
    question: str = Field(..., min_length=2, max_length=800)
    language: str = Field("ta", pattern="^(ta|en)$")
    response_length: Optional[str] = Field("simple", pattern="^(short|simple|detailed)$")


class SchemeRecommendationRequest(BaseModel):
    farmer_type: Optional[str] = Field(None, max_length=50)  # e.g., "Small/Marginal", "Landless", "Tenant"
    land_size_acres: Optional[float] = Field(None, ge=0)
    gender: Optional[str] = Field("all", max_length=20)
    annual_income: Optional[float] = Field(None, ge=0)
    language: str = Field("ta", pattern="^(ta|en)$")


class SavedItemRequest(BaseModel):
    item_type: str = Field(..., max_length=40)  # "agriculture", "scheme", "health", "chat"
    title: str = Field(..., min_length=1, max_length=150)
    content: str = Field(..., min_length=1)
    meta_data: Optional[str] = "{}"


class OfflineSyncRequest(BaseModel):
    client_timestamp: str = Field(...)
    queries: list[dict] = Field(default_factory=list)


class AppReleaseRequest(BaseModel):
    platform: str = Field("android", pattern="^(android|ios)$")
    version_name: str = Field(..., min_length=1, max_length=32)
    version_code: int = Field(..., ge=1)
    min_supported_version_code: int = Field(1, ge=1)
    apk_url: str = Field(..., min_length=5, max_length=1000)
    release_notes: str = Field("", max_length=2000)
    release_notes_ta: str = Field("", max_length=2000)
    force_update: bool = False
    file_size_mb: str = Field("", max_length=20)
