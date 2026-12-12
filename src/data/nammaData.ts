// Auto-generated from verified OpenAPI spec and repository source inspection
export const PROJECT_META = {
  "name": "NAMMA AI – Rural Accessible Multimodal AI Assistant",
  "shortName": "Namma AI",
  "tamilTagline": "நம்ம AI – கிராமப்புற மக்களுக்கான தமிழ் & ஆங்கில AI உதவியாளர்",
  "frontendPkg": "com.zenith.zenith_app",
  "frontendVersion": "1.2.0+3",
  "backendVersion": "2.0.2",
  "backendLiveUrl": "https://deepika84284-ship-it-namma-ai-wthl.vercel.app",
  "githubUrl": "https://github.com/deepika84284-ship-it/namma-ai",
  "commitSha": "eef173e",
  "dateLabel": "December 2026",
  "totalEndpoints": 46,
  "totalPaths": 42,
  "totalRouters": 16,
  "totalScreens": 19,
  "totalDbTables": 13,
  "totalDistricts": 38
} as const;

export const DELIVERABLES = [
  {
    "id": "pdfs-zip",
    "title": "All PDF Documents Bundle (ZIP)",
    "subtitle": "Single archive containing all 5 exported A4 & presentation PDFs",
    "filename": "Namma_AI_Documentation_PDFs.zip",
    "url": "/downloads/Namma_AI_Documentation_PDFs.zip",
    "format": "ZIP Archive · 5 PDFs",
    "size": "30.2 MB",
    "kind": "zip"
  },
  {
    "id": "full-zip",
    "title": "Complete Handover Kit (ZIP)",
    "subtitle": "All 5 PDFs + editable PPTX + editable DOCX + 8 SVG & PNG diagrams",
    "filename": "Namma_AI_Complete_Handover_Kit.zip",
    "url": "/downloads/Namma_AI_Complete_Handover_Kit.zip",
    "format": "ZIP Archive · 24 Files",
    "size": "55.1 MB",
    "kind": "zip"
  },
  {
    "id": "pres-pdf",
    "title": "Namma AI Project Presentation (PDF)",
    "subtitle": "30-slide corporate presentation in green-and-white Namma AI branding",
    "filename": "Namma_AI_Project_Presentation.pdf",
    "url": "/downloads/Namma_AI_Project_Presentation.pdf",
    "format": "PDF · 30 Slides (16:9)",
    "size": "18.9 MB",
    "kind": "pdf"
  },
  {
    "id": "report-pdf",
    "title": "Namma AI Project Report (PDF)",
    "subtitle": "Complete 30-section technical report with Tamil & English fonts, tables & diagrams",
    "filename": "Namma_AI_Project_Report.pdf",
    "url": "/downloads/Namma_AI_Project_Report.pdf",
    "format": "PDF · A4 Layout",
    "size": "4.4 MB",
    "kind": "pdf"
  },
  {
    "id": "arch-pdf",
    "title": "System Architecture Specification (PDF)",
    "subtitle": "All 8 architecture & workflow diagrams plus 13-table SQLite schema",
    "filename": "Namma_AI_System_Architecture.pdf",
    "url": "/downloads/Namma_AI_System_Architecture.pdf",
    "format": "PDF · A4 Layout",
    "size": "4.3 MB",
    "kind": "pdf"
  },
  {
    "id": "api-pdf",
    "title": "API Documentation (PDF)",
    "subtitle": "All 46 verified OpenAPI 3.1 operations across 42 paths (16 FastAPI routers)",
    "filename": "Namma_AI_API_Documentation.pdf",
    "url": "/downloads/Namma_AI_API_Documentation.pdf",
    "format": "PDF · A4 Layout",
    "size": "1.6 MB",
    "kind": "pdf"
  },
  {
    "id": "workflow-pdf",
    "title": "Documentation Workflow & Audit (PDF)",
    "subtitle": "Sections 01–30 bilingual blueprint & implemented vs. pending verification audit",
    "filename": "Namma_AI_Documentation_Workflow.pdf",
    "url": "/downloads/Namma_AI_Documentation_Workflow.pdf",
    "format": "PDF · A4 Layout",
    "size": "1.6 MB",
    "kind": "pdf"
  },
  {
    "id": "pres-pptx",
    "title": "Editable Client Presentation (PPTX)",
    "subtitle": "Native PowerPoint deck (30 slides) editable in PowerPoint & Google Slides",
    "filename": "Namma_AI_Project_Presentation.pptx",
    "url": "/downloads/Namma_AI_Project_Presentation.pptx",
    "format": "PPTX · 30 Slides",
    "size": "17.8 MB",
    "kind": "source"
  },
  {
    "id": "report-docx",
    "title": "Editable Technical Report (DOCX)",
    "subtitle": "Native Microsoft Word document with editable tables, sections & figures",
    "filename": "Namma_AI_Project_Report.docx",
    "url": "/downloads/Namma_AI_Project_Report.docx",
    "format": "DOCX · A4 Report",
    "size": "4.4 MB",
    "kind": "source"
  },
  {
    "id": "screenshots-pdf",
    "title": "Namma AI App Screenshots (PDF)",
    "subtitle": "Compiled Android device screenshots showcasing live UI screens and flows",
    "filename": "Namma_AI_Screenshots.pdf",
    "url": "/downloads/Namma_AI_Screenshots.pdf",
    "format": "PDF · App Screenshots",
    "size": "0.5 MB",
    "kind": "pdf"
  }
] as const;

export const ENDPOINTS = [
  {
    "method": "GET",
    "path": "/",
    "summary": "Root",
    "tag": "system",
    "auth": "Public / Custom",
    "schema": "—"
  },
  {
    "method": "GET",
    "path": "/api/agriculture",
    "summary": "Get Agriculture",
    "tag": "agriculture",
    "auth": "Public / Custom",
    "schema": "—"
  },
  {
    "method": "GET",
    "path": "/api/agriculture/crops",
    "summary": "Get Agriculture",
    "tag": "agriculture",
    "auth": "Public / Custom",
    "schema": "—"
  },
  {
    "method": "POST",
    "path": "/api/agriculture/diagnose",
    "summary": "Diagnose Crop",
    "tag": "agriculture",
    "auth": "Public / Custom",
    "schema": "Body_diagnose_crop_api_agriculture_diagnose_post"
  },
  {
    "method": "POST",
    "path": "/api/agriculture/recommend",
    "summary": "Recommend Crops",
    "tag": "agriculture",
    "auth": "Public / Custom",
    "schema": "CropRecommendRequest"
  },
  {
    "method": "GET",
    "path": "/api/analytics",
    "summary": "Get Analytics Summary",
    "tag": "analytics",
    "auth": "Public / Custom",
    "schema": "—"
  },
  {
    "method": "GET",
    "path": "/api/app/admin",
    "summary": "Apk Release Admin Page",
    "tag": "app-update",
    "auth": "Public / Custom",
    "schema": "—"
  },
  {
    "method": "GET",
    "path": "/api/app/download/{filename}",
    "summary": "Download Apk",
    "tag": "app-update",
    "auth": "Public / Custom",
    "schema": "—"
  },
  {
    "method": "GET",
    "path": "/api/app/releases",
    "summary": "List App Releases",
    "tag": "app-update",
    "auth": "Public / Custom",
    "schema": "—"
  },
  {
    "method": "GET",
    "path": "/api/app/update",
    "summary": "Check App Update",
    "tag": "app-update",
    "auth": "Public / Custom",
    "schema": "—"
  },
  {
    "method": "POST",
    "path": "/api/app/update",
    "summary": "Publish App Update",
    "tag": "app-update",
    "auth": "Public / Custom",
    "schema": "AppReleaseRequest"
  },
  {
    "method": "POST",
    "path": "/api/app/upload-apk",
    "summary": "Upload Apk Release",
    "tag": "app-update",
    "auth": "Public / Custom",
    "schema": "Body_upload_apk_release_api_app_upload_apk_post"
  },
  {
    "method": "POST",
    "path": "/api/auth/google",
    "summary": "Google Or Guest Login",
    "tag": "auth",
    "auth": "Public / Custom",
    "schema": "GoogleAuthRequest"
  },
  {
    "method": "POST",
    "path": "/api/auth/login",
    "summary": "Login",
    "tag": "auth",
    "auth": "Public / Custom",
    "schema": "LoginRequest"
  },
  {
    "method": "POST",
    "path": "/api/auth/logout",
    "summary": "Logout",
    "tag": "auth",
    "auth": "Public / Custom",
    "schema": "—"
  },
  {
    "method": "POST",
    "path": "/api/auth/otp/send",
    "summary": "Send Email Otp",
    "tag": "auth",
    "auth": "Public / Custom",
    "schema": "OtpSendRequest"
  },
  {
    "method": "POST",
    "path": "/api/auth/otp/verify",
    "summary": "Verify Email Otp",
    "tag": "auth",
    "auth": "Public / Custom",
    "schema": "OtpVerifyRequest"
  },
  {
    "method": "POST",
    "path": "/api/auth/register",
    "summary": "Register",
    "tag": "auth",
    "auth": "Public / Custom",
    "schema": "RegisterRequest"
  },
  {
    "method": "POST",
    "path": "/api/chat",
    "summary": "Chat Endpoint",
    "tag": "chat",
    "auth": "Optional/Bearer JWT",
    "schema": "ChatRequest"
  },
  {
    "method": "GET",
    "path": "/api/health",
    "summary": "Get Health Info",
    "tag": "health",
    "auth": "Public / Custom",
    "schema": "—"
  },
  {
    "method": "POST",
    "path": "/api/health/ask",
    "summary": "Ask Health Question",
    "tag": "health",
    "auth": "Public / Custom",
    "schema": "HealthQueryRequest"
  },
  {
    "method": "GET",
    "path": "/api/health/guides",
    "summary": "Get Health Info",
    "tag": "health",
    "auth": "Public / Custom",
    "schema": "—"
  },
  {
    "method": "DELETE",
    "path": "/api/history",
    "summary": "Clear History",
    "tag": "history",
    "auth": "Optional/Bearer JWT",
    "schema": "—"
  },
  {
    "method": "GET",
    "path": "/api/history",
    "summary": "Get History",
    "tag": "history",
    "auth": "Optional/Bearer JWT",
    "schema": "—"
  },
  {
    "method": "DELETE",
    "path": "/api/history/{item_id}",
    "summary": "Delete History Item",
    "tag": "history",
    "auth": "Optional/Bearer JWT",
    "schema": "—"
  },
  {
    "method": "GET",
    "path": "/api/location/districts",
    "summary": "List Districts",
    "tag": "location",
    "auth": "Public / Custom",
    "schema": "—"
  },
  {
    "method": "GET",
    "path": "/api/location/nearby",
    "summary": "Get Nearby Services",
    "tag": "location",
    "auth": "Public / Custom",
    "schema": "—"
  },
  {
    "method": "GET",
    "path": "/api/notifications",
    "summary": "Get Notifications",
    "tag": "notifications",
    "auth": "Public / Custom",
    "schema": "—"
  },
  {
    "method": "PATCH",
    "path": "/api/notifications/{notification_id}/read",
    "summary": "Mark Notification Read",
    "tag": "notifications",
    "auth": "Public / Custom",
    "schema": "—"
  },
  {
    "method": "POST",
    "path": "/api/notifications/read-all",
    "summary": "Mark All Notifications Read",
    "tag": "notifications",
    "auth": "Public / Custom",
    "schema": "—"
  },
  {
    "method": "POST",
    "path": "/api/ocr/ask",
    "summary": "Ask About Document",
    "tag": "ocr",
    "auth": "Public / Custom",
    "schema": "Inline/Form"
  },
  {
    "method": "POST",
    "path": "/api/ocr/scan",
    "summary": "Scan Document",
    "tag": "ocr",
    "auth": "Optional/Bearer JWT",
    "schema": "Body_scan_document_api_ocr_scan_post"
  },
  {
    "method": "POST",
    "path": "/api/offline/sync",
    "summary": "Sync Offline Data",
    "tag": "offline",
    "auth": "Optional/Bearer JWT",
    "schema": "OfflineSyncRequest"
  },
  {
    "method": "GET",
    "path": "/api/profile",
    "summary": "Get Profile",
    "tag": "profile",
    "auth": "Optional/Bearer JWT",
    "schema": "—"
  },
  {
    "method": "PATCH",
    "path": "/api/profile",
    "summary": "Update Profile",
    "tag": "profile",
    "auth": "Optional/Bearer JWT",
    "schema": "ProfileUpdateRequest"
  },
  {
    "method": "PATCH",
    "path": "/api/profile/language",
    "summary": "Update Language",
    "tag": "profile",
    "auth": "Optional/Bearer JWT",
    "schema": "LanguageRequest"
  },
  {
    "method": "GET",
    "path": "/api/saved",
    "summary": "Get Saved Items",
    "tag": "saved",
    "auth": "Optional/Bearer JWT",
    "schema": "—"
  },
  {
    "method": "POST",
    "path": "/api/saved",
    "summary": "Save Item",
    "tag": "saved",
    "auth": "Optional/Bearer JWT",
    "schema": "SavedItemRequest"
  },
  {
    "method": "DELETE",
    "path": "/api/saved/{item_id}",
    "summary": "Delete Saved Item",
    "tag": "saved",
    "auth": "Optional/Bearer JWT",
    "schema": "—"
  },
  {
    "method": "GET",
    "path": "/api/schemes",
    "summary": "Get Schemes",
    "tag": "schemes",
    "auth": "Public / Custom",
    "schema": "—"
  },
  {
    "method": "POST",
    "path": "/api/schemes/{scheme_id}/toggle-offline",
    "summary": "Toggle Scheme Offline",
    "tag": "schemes",
    "auth": "Public / Custom",
    "schema": "—"
  },
  {
    "method": "POST",
    "path": "/api/schemes/recommend",
    "summary": "Recommend Schemes",
    "tag": "schemes",
    "auth": "Public / Custom",
    "schema": "SchemeRecommendationRequest"
  },
  {
    "method": "GET",
    "path": "/api/services/daily",
    "summary": "Get Daily Services",
    "tag": "system",
    "auth": "Public / Custom",
    "schema": "—"
  },
  {
    "method": "POST",
    "path": "/api/voice/query",
    "summary": "Voice Query",
    "tag": "voice",
    "auth": "Optional/Bearer JWT",
    "schema": "VoiceQueryRequest"
  },
  {
    "method": "GET",
    "path": "/api/weather",
    "summary": "Weather Forecast",
    "tag": "weather",
    "auth": "Public / Custom",
    "schema": "—"
  },
  {
    "method": "GET",
    "path": "/health",
    "summary": "Server Health",
    "tag": "system",
    "auth": "Public / Custom",
    "schema": "—"
  }
] as const;

export const VERIFICATION_MATRIX = [
  {
    "module": "Backend Health & Daily Services",
    "status": "Deployed & Live Verified",
    "evidence": "GET /health -> 200 OK (v2.0.2, ai_configured=true, firebase_configured=true); GET /api/services/daily",
    "notes": "Live weather integrated; bus/PHC/e-Sevai/TANGEDCO directory is seeded static info."
  },
  {
    "module": "AI Chat & RAG Grounding (/api/chat)",
    "status": "Implemented & Unit-Tested",
    "evidence": "Gemini primary (gemini-flash-lite-latest) + Groq fallback (openai/gpt-oss-120b) + 5-min TTL SQLite RAG",
    "notes": "Live AI keys active on Vercel per /health; unit tests use monkeypatched HTTP responses."
  },
  {
    "module": "Voice Assistant (/api/voice/query)",
    "status": "Implemented & Unit-Tested",
    "evidence": "Flutter speech_to_text + flutter_tts (ta-IN / en-IN); backend weather short-circuit avoids LLM cost",
    "notes": "Requires physical Android mic/TTS verification on target rural devices."
  },
  {
    "module": "Document OCR (/api/ocr/scan & /ask)",
    "status": "Backend Ready · Live OCR Pending",
    "evidence": "Commit eef173e fixed HTTP 500 on ephemeral Vercel DB; unit tests pass with mocked AI",
    "notes": "PENDING: namma_ocr_screen.dart uses _simulateScan() stub; live camera/PDF E2E verification pending."
  },
  {
    "module": "Crop Disease Diagnosis (/api/agriculture/diagnose)",
    "status": "Implemented & Unit-Tested",
    "evidence": "Flutter NammaDiseaseScreen uses image_picker + Multipart upload; backend resizes via Pillow",
    "notes": "Gemini/Groq Vision configured on backend; live leaf image field validation ongoing."
  },
  {
    "module": "Government Schemes & Eligibility (/api/schemes)",
    "status": "Deployed & Live Verified",
    "evidence": "GET /api/schemes returns 8 seeded Tamil Nadu & Central schemes (200 OK live)",
    "notes": "AI eligibility advisor (/recommend) & offline toggle (/toggle-offline) implemented."
  },
  {
    "module": "Live Weather & District Extraction (/api/weather)",
    "status": "Deployed & Live Verified",
    "evidence": "GET /api/weather?city=Thanjavur returns 200 OK live Open-Meteo data (no API key needed)",
    "notes": "Supports all 38 Tamil Nadu districts in English, Tamil & Tanglish aliases."
  },
  {
    "module": "Location & Nearby Services (/api/location/*)",
    "status": "Backend Ready · Frontend Stub",
    "evidence": "GET /api/location/districts returns all 38 TN districts live (200 OK); Haversine sorting tested",
    "notes": "GAP: namma_location_screen.dart renders static placeholder cards instead of calling getNearbyServices()."
  },
  {
    "module": "Multi-Path Authentication (/api/auth/*)",
    "status": "Implemented & Unit-Tested",
    "evidence": "Local PBKDF2-SHA256, Stateless HMAC Email OTP, Firebase X.509 JWT verify, Guest mode",
    "notes": "google-services.json excluded from public Git repo; SMTP env vars required for live Email OTP."
  },
  {
    "module": "Offline SQLite & Sync (/api/offline/sync)",
    "status": "Implemented",
    "evidence": "Flutter sqflite (cached_kv, offline_history) + backend knowledge_bundle sync endpoint",
    "notes": "Vercel /tmp/namma_ai.db is ephemeral across cold starts; cloud DB recommended for production."
  },
  {
    "module": "OTA APK Release Manager (/api/app/*)",
    "status": "Implemented & Deployed",
    "evidence": "AppUpdateDialog checks /api/app/update; /api/app/admin HTML publisher UI available",
    "notes": "Android release build.gradle.kts currently points to debug signing config."
  },
  {
    "module": "Web Project (namma-ai-web)",
    "status": "Not Present in Repo",
    "evidence": "Inspected GitHub main (eef173e): only backend-api/ & frontend-apk/ exist",
    "notes": "Only frontend-apk/web/ Flutter Web PWA shell exists; no separate namma-ai-web app."
  }
] as const;

export const THIRTY_SECTIONS = [
  {
    "num": "01",
    "title": "Project Overview",
    "ta": "திட்டத்தின் சுருக்கம்",
    "summary": "Namma AI (நம்ம AI) is a bilingual Tamil and English multimodal AI mobile assistant built with Flutter (com.zenith.zenith_app v1.2.0+3) and Python FastAPI (v2.0.2, deployed on Vercel) to bridge digital access gaps for rural citizens, farmers, and families across all 38 districts of Tamil Nadu.",
    "bullets": [
      "Frontend: Flutter Android application (19 screens, 5 services, 25 custom rural visual backdrops, sqflite offline storage).",
      "Backend: Python FastAPI v2.0.2 with 16 APIRouter modules, 46 API operations across 42 paths, hosted at deepika84284-ship-it-namma-ai-wthl.vercel.app.",
      "AI & Cloud Stack: Google Gemini primary (gemini-flash-lite-latest) with Groq fallback (openai/gpt-oss-120b, qwen/qwen3.8-27b), Open-Meteo weather, Firebase Auth/FCM.",
      "Repository Audit: Inspected GitHub deepika84284-ship-it/namma-ai (commit eef173e). Folder namma-ai-web is absent; only frontend-apk/web/ Flutter PWA boilerplate exists."
    ]
  },
  {
    "num": "02",
    "title": "Abstract",
    "ta": "ஆய்வுச் சுருக்கம்",
    "summary": "Rural communities often struggle with English-only portals, fragmented agricultural advisories, complex government welfare documentation, and intermittent internet connectivity. Namma AI unifies voice-first Tamil/Tanglish interaction, grounded welfare scheme guidance, crop disease image analysis, live Open-Meteo weather, emergency health helplines, and offline SQLite caching in a single accessible mobile experience.",
    "bullets": [
      "Delivers conversational guidance in natural Tamil (தமிழ்), Tanglish, and simple English via text and ta-IN / en-IN voice.",
      "Combines SQLite Retrieval-Augmented Generation (RAG) over verified TNAU crop advisories and 8 Tamil Nadu/Central schemes with multimodal LLMs.",
      "Ensures uninterrupted rural utility through local sqflite caching and bidirectional /api/offline/sync synchronization."
    ]
  },
  {
    "num": "03",
    "title": "Introduction",
    "ta": "அறிமுகம்",
    "summary": "Digital public infrastructure in Tamil Nadu—such as e-Sevai certificates, PM-KISAN farmer benefits, CMCHIS health insurance, and TNAU crop bulletins—frequently requires navigating dense portals and English forms. Namma AI acts as a single conversational layer tailored for low-literacy and mobile-first rural users.",
    "bullets": [
      "Built around four core bottom-navigation tabs (Home, Explore, History, Profile) plus 15 specialized drawer and feature screens.",
      "Prioritizes zero-friction onboarding: supports language selection (Tamil/English), village/district context, Firebase Google Sign-In, Email OTP, and Guest browsing.",
      "Provides transparent client handover documentation distinguishing live deployed endpoints from pending client-side integration tasks."
    ]
  },
  {
    "num": "04",
    "title": "Problem Statement",
    "ta": "சிக்கல் அறிக்கை",
    "summary": "Rural farmers and citizens face four interconnected barriers when accessing digital services: language exclusion, multi-portal fragmentation, document comprehension difficulty, and unreliable rural mobile connectivity.",
    "bullets": [
      "Language Barrier: Most technical advisories and portal forms use formal English or bureaucratic jargon rather than everyday Tamil or Tanglish.",
      "Fragmented Access: Weather, crop pest treatment, welfare eligibility, hospital contacts (108/104), and e-Sevai centers live on disconnected websites.",
      "Document Opacity: Land records (Patta/Chitta), electricity subsidy forms, and medical slips are hard to interpret without literate intermediaries.",
      "Connectivity Gaps: Pure cloud apps fail in low-network villages without local SQLite caching and low-payload API design."
    ]
  },
  {
    "num": "05",
    "title": "Objectives",
    "ta": "திட்ட நோக்கங்கள்",
    "summary": "Design and deploy a resilient, bilingual, multimodal assistant capable of operating reliably on mid-range Android devices in rural Tamil Nadu.",
    "bullets": [
      "Provide instant Tamil and English voice (STT + TTS) and text Q&A backed by verified agricultural and welfare context.",
      "Enable image-based crop leaf diagnosis and document OCR analysis with automatic Gemini-to-Groq fallback resilience.",
      "Deliver accurate live weather forecasts across all 38 Tamil Nadu districts using Open-Meteo without requiring paid weather keys.",
      "Support offline reading of saved schemes, crop advisories, health guides, and queued query synchronization."
    ]
  },
  {
    "num": "06",
    "title": "Existing System",
    "ta": "தற்போதைய நடைமுறை",
    "summary": "Existing solutions rely on generic search engines, single-purpose government portals (pmkisan.gov.in, tnesevai.tn.gov.in), or ungrounded general chatbots.",
    "bullets": [
      "Generic AI assistants lack curated Tamil Nadu schemes, TNAU crop context, and mandatory 108/104 medical safety guardrails.",
      "Government web portals require desktop-style form navigation, offer no voice playback in Tamil, and fail completely when offline.",
      "Weather apps often omit Tamil farming tips or fall back inaccurately when district names are typed in Tamil or Tanglish."
    ]
  },
  {
    "num": "07",
    "title": "Proposed System",
    "ta": "முன்மொழியப்பட்ட அமைப்பு",
    "summary": "Namma AI introduces a domain-grounded Flutter + FastAPI architecture that merges local SQLite offline reliability with serverless multimodal AI orchestration.",
    "bullets": [
      "Three-tier architecture: Flutter Android client + FastAPI REST/Multipart API on Vercel + Gemini/Groq/Open-Meteo/Firebase cloud services.",
      "Smart query routing: weather queries resolve directly against Open-Meteo (saving AI tokens in voice mode), while agriculture/scheme queries inject grounded SQLite RAG rows.",
      "Multi-path auth (Local PBKDF2, Stateless Email OTP, Firebase X.509 Google Sign-In, Guest) with automatic cold-start DB re-hydration."
    ]
  },
  {
    "num": "08",
    "title": "Scope of the Project",
    "ta": "திட்டத்தின் எல்லை",
    "summary": "Covers the complete Android Flutter codebase (frontend-apk/), Python FastAPI serverless backend (backend-api/), live Vercel deployment, and audit of web assets.",
    "bullets": [
      "In Scope: 19 Flutter screens, 16 FastAPI routers (46 operations across 42 paths), 13 backend SQLite tables, 2 device sqflite tables, 38 TN districts, and OTA APK release manager.",
      "Explicitly Audited Gaps: namma_ocr_screen.dart and namma_location_screen.dart UI-to-API wiring, release keystore signing, and absence of a separate namma-ai-web app."
    ]
  },
  {
    "num": "09",
    "title": "Functional Requirements",
    "ta": "செயல்பாட்டுத் தேவைகள்",
    "summary": "Core user-facing capabilities verified in the Flutter and FastAPI source code.",
    "bullets": [
      "FR-01 Bilingual Localization: Instant switching between Tamil (ta) and English (en) persisted via /api/profile/language.",
      "FR-02 Multimodal AI Chat & Voice: Text chat (/api/chat) and voice STT/TTS (/api/voice/query) with response length control (short, simple, detailed).",
      "FR-03 Agriculture & Crop Diagnosis: Browse seeded crops & mandi prices (/api/agriculture), get AI crop plans (/recommend), and upload leaf photos (/diagnose).",
      "FR-04 Welfare Schemes & Bookmarks: Search/filter 8 schemes (/api/schemes), run AI eligibility matching (/recommend), and toggle offline saves (/api/saved).",
      "FR-05 Document OCR & Follow-Up: Backend /api/ocr/scan (JPG/PNG/WEBP/PDF <= 10 MB) and /api/ocr/ask Q&A (pending Flutter screen wiring).",
      "FR-06 Weather, Nearby Centers & Health: 38-district live weather (/api/weather), nearby centers API (/api/location/nearby), and 108/104 emergency dialer."
    ]
  },
  {
    "num": "10",
    "title": "Non-Functional Requirements",
    "ta": "செயல்பாடற்ற தேவைகள்",
    "summary": "Performance, security, accessibility, and reliability guarantees engineered into the platform.",
    "bullets": [
      "Latency & Resilience: Connection-pooled httpx.AsyncClient (6s connect / 24s timeout), BackgroundTasks logging, and automatic Groq fallback on Gemini 429.",
      "Accessibility: Large touch targets, high-contrast green-and-white palette (#16834A on #F7FAF5), editable voice transcripts, and ta-IN / en-IN TTS readback.",
      "Security: PBKDF2-HMAC-SHA256 (120k rounds), HMAC-SHA256 JWTs, Google X.509 Firebase token verification, magic-byte MIME validation, and zero hardcoded LLM keys in Flutter.",
      "Portability: Works on Android (minSdk via Flutter) with graceful offline SQLite fallback when cellular signal drops."
    ]
  },
  {
    "num": "11",
    "title": "System Architecture",
    "ta": "கணினி கட்டமைப்பு",
    "summary": "Three-layer distributed architecture connecting the Flutter Android app over HTTPS to the Vercel-hosted FastAPI gateway and external cloud APIs.",
    "bullets": [
      "Presentation & Client Data Layer: Flutter Material 3 UI, ZenithApiService, NammaDataService, LocalDbService (sqflite), NammaAuthService, NammaFcmService.",
      "Application & API Layer: FastAPI v2.0.2 entry point (main.py) mounting 16 domain routers, CORS middleware, and Pydantic v2 validation.",
      "Persistence & External Layer: SQLite (13 tables), Google Gemini API, Groq API, Open-Meteo Geocoding/Forecast, Firebase Auth/FCM, and SMTP."
    ]
  },
  {
    "num": "12",
    "title": "Frontend Architecture",
    "ta": "முன்பக்க (Flutter) கட்டமைப்பு",
    "summary": "Modular Flutter architecture organized by screens, services, theme, and reusable widgets inside frontend-apk/lib/.",
    "bullets": [
      "Entry & Shell (main.dart): Initializes Firebase FCM safely, checks OTA updates (/api/app/update), manages language/auth/connectivity state, and hosts 4-tab bottom navigation.",
      "19 Screen Modules: Splash, Language, Onboarding, Home, Explore, Voice, Chat, Agri/Schemes, Disease, OCR, Health, Daily Services, Weather, Location, History, Saved, Notifications, Analytics, Helplines/Profile.",
      "5 Service Classes: ZenithApiService (REST/Multipart client), NammaDataService (API-first + SQLite fallback), LocalDbService (sqflite), NammaAuthService (Firebase + Google Sign-In), NammaFcmService (push tokens)."
    ]
  },
  {
    "num": "13",
    "title": "Backend Architecture",
    "ta": "பின்புல (FastAPI) கட்டமைப்பு",
    "summary": "Clean router-service-database separation built on Python 3.11+ and FastAPI v2.0.2, packaged for Vercel Python serverless execution.",
    "bullets": [
      "Entry Point (backend-api/main.py): Configures CORS, initializes SQLite schema on startup, mounts 16 routers, and exposes /, /health, and /api/services/daily.",
      "Services Layer: ai_service.py (Gemini + Groq multimodal orchestration) and weather_service.py (Open-Meteo + Tamil/English intent parsing).",
      "Utilities Layer: security.py (PBKDF2, HMAC JWT, Firebase X.509), districts.py (38 TN districts + Haversine), media.py (magic-byte MIME + Pillow LANCZOS resize)."
    ]
  },
  {
    "num": "14",
    "title": "Database Design",
    "ta": "தரவுத்தள வடிவமைப்பு",
    "summary": "Hybrid SQLite architecture combining 13 relational backend tables with 2 lightweight device-local sqflite tables.",
    "bullets": [
      "Backend Tables (database.py): users, chat_history, schemes (8 seeded), crops (3 seeded), health_guides (3 seeded), documents_ocr, saved_items, notifications (3 seeded), analytics, email_otps, districts (38 seeded), nearby_centers (5 seeded), app_releases.",
      "Device Tables (local_db_service.dart): cached_kv (JSON key-value store) and offline_history (capped at 30 recent rows).",
      "Serverless Note: On Vercel, DATABASE_PATH uses /tmp/namma_ai.db, which is ephemeral across cold starts; seeded tables auto-repopulate cleanly."
    ]
  },
  {
    "num": "15",
    "title": "API Documentation",
    "ta": "API ஆவணப்படுத்தல்",
    "summary": "Complete REST + Multipart contract derived directly from the live OpenAPI 3.1 specification (46 operations across 42 paths).",
    "bullets": [
      "Core Categories: Auth (6), Profile (3), Chat & Voice (2), History (3), Agriculture (4), Schemes (3), Health (3), OCR (2), Weather (1), Location (2), Saved (3), Notifications (3), Offline (1), Analytics (1), App Update (6), System/Daily (3).",
      "All endpoints return structured JSON with localized error messages (ta/en) on 400/401/404/429/503 responses."
    ]
  },
  {
    "num": "16",
    "title": "Authentication Workflow",
    "ta": "அங்கீகார செயல்முறை",
    "summary": "Supports four authentication paths tailored for rural accessibility—from passwordless email OTP and one-tap Google Sign-In to Guest access.",
    "bullets": [
      "Local Auth (/register, /login): PBKDF2-HMAC-SHA256 (120,000 iterations) with 16-byte random salt and 7-day HMAC JWT.",
      "Email OTP (/otp/send, /otp/verify): 6-digit numeric OTP valid for 5 minutes (max 5 attempts) backed by both email_otps DB and stateless HMAC otp_token.",
      "Google / Firebase (/google): Verifies Google Firebase ID JWT cryptographically against Google X.509 certificates for project namma-ai-4cb70.",
      "Guest Mode & Ephemeral Recovery: Guest browsing allowed; profile.py re-hydrates missing user rows from valid JWT claims after Vercel cold starts."
    ]
  },
  {
    "num": "17",
    "title": "AI Integration Workflow",
    "ta": "AI ஒருங்கிணைப்பு செயல்முறை",
    "summary": "Resilient multimodal orchestration in services/ai_service.py combining role-aware prompting, 5-minute TTL SQLite RAG, Gemini primary models, and Groq fallback.",
    "bullets": [
      "Primary Provider: Google Gemini via generativelanguage.googleapis.com/v1beta (configured model -> gemini-flash-lite-latest -> gemini-flash-latest -> gemini-3.8-flash).",
      "Fast-Fail Quota Handling: HTTP 429 RESOURCE_EXHAUSTED stops retrying alternate Gemini models and immediately hands off to Groq.",
      "Fallback Provider: Groq Cloud (openai/gpt-oss-120b for text, qwen/qwen3.8-27b for non-PDF vision images).",
      "Background Logging: Chat and voice responses return immediately while FastAPI BackgroundTasks inserts records into chat_history and analytics."
    ]
  },
  {
    "num": "18",
    "title": "OCR Workflow",
    "ta": "ஆவண ஸ்கேனிங் (OCR) செயல்முறை",
    "summary": "Multimodal document extraction and follow-up Q&A pipeline, clearly distinguishing backend readiness from pending frontend wiring.",
    "bullets": [
      "Backend Pipeline (/api/ocr/scan & /ask): Validates <= 10 MB uploads, detects MIME via magic bytes (JPG, PNG, WEBP, PDF), resizes images to <= 1024px RGB JPEG via Pillow, extracts text via Gemini/Groq, and stores results in documents_ocr.",
      "Recent Fix (eef173e): Eliminated HTTP 500 FOREIGN KEY failures on ephemeral Vercel SQLite when JWT user_id is absent.",
      "Pending Frontend Integration & Verification: namma_ocr_screen.dart currently uses _simulateScan() (1200ms mock) instead of api.scanDocument(); live end-to-end OCR verification is PENDING."
    ]
  },
  {
    "num": "19",
    "title": "Voice Assistant Workflow",
    "ta": "குரல் உதவியாளர் செயல்முறை",
    "summary": "End-to-end Tamil and English speech interaction engineered for low-literacy accessibility and hands-free farming queries.",
    "bullets": [
      "Input Stage: speech_to_text ^7.5.0 listens in ta-IN or en-IN, displays live editable transcript, and handles RECORD_AUDIO permission denials gracefully.",
      "Routing Stage: POST /api/voice/query checks weather intent first (answering directly from Open-Meteo without LLM calls) or dispatches to ask_ai_model().",
      "Output Stage: flutter_tts ^4.2.5 speaks the response at rate 0.48 with play/pause/resume/stop controls and ta-IN / en-IN locale matching."
    ]
  },
  {
    "num": "20",
    "title": "Weather and Location Workflow",
    "ta": "வானிலை மற்றும் மாவட்ட தேடல் செயல்முறை",
    "summary": "Zero-key live weather forecasting and location resolution covering all 38 Tamil Nadu districts in English, Tamil, and Tanglish.",
    "bullets": [
      "District Dictionary (utils/districts.py): Maps all 38 Tamil Nadu districts (plus aliases like Kovai, Nellai, Trichy, Tanjore) with lat/lon coordinates.",
      "Live Weather Pipeline (services/weather_service.py): Uses Open-Meteo Geocoding + Forecast API with timezone=auto, returning current temp, feels-like, humidity, wind, rain probability, 3-day outlook, and bilingual farming tips.",
      "Strict No-Guessing Rules: Ambiguous place names prompt clarification; missing city names prompt the user rather than defaulting silently to Thanjavur."
    ]
  },
  {
    "num": "21",
    "title": "Nearby Services Workflow",
    "ta": "அருகிலுள்ள சேவை மையங்கள்",
    "summary": "Geolocation-aware rural service locator connecting farmers to AECs, KVKs, PHCs, e-Sevai centers, and Uzhavar Santhais.",
    "bullets": [
      "Backend Implementation (/api/location/districts & /nearby): Filters 5 seeded centers by category/district/locality and sorts dynamically using Haversine distance from GPS lat/lon or district center.",
      "Frontend Integration Gap: While ZenithApiService.getNearbyServices() is implemented, namma_location_screen.dart currently displays static placeholder tiles (PHC 2.4 km, Ration Shop 3.1 km) and needs API wiring."
    ]
  },
  {
    "num": "22",
    "title": "Agriculture AI Workflow",
    "ta": "வேளாண் AI செயல்முறை",
    "summary": "Practical TNAU-aligned farming support spanning crop advisories, soil-based recommendations, and visual plant disease diagnosis.",
    "bullets": [
      "Crop & Mandi Feed (GET /api/agriculture): Returns seeded crop stages (Paddy Kuruvai, Banana Poovan, Groundnut) and reference mandi prices.",
      "AI Crop Planner (POST /api/agriculture/recommend): Generates top 3 crop recommendations, sowing windows, irrigation, and fertilizer schedules from soil type, district, season, and water availability.",
      "Visual Disease Diagnosis (POST /api/agriculture/diagnose): NammaDiseaseScreen captures leaf photos via image_picker (<= 5 MB client / <= 10 MB server) and receives a structured 7-section Tamil/English diagnosis."
    ]
  },
  {
    "num": "23",
    "title": "Health and Government Services",
    "ta": "சுகாதாரம் மற்றும் அரசு திட்டங்கள்",
    "summary": "Safe rural health guidance with immediate emergency dialing and searchable Tamil Nadu / Central welfare scheme assistance.",
    "bullets": [
      "Health Safety (/api/health & /ask): Enforces non-diagnostic awareness prompts and mandatory disclaimer directing emergencies to 108 (Ambulance) and 104 (Medical Helpline); Flutter screen launches tel: URIs via url_launcher.",
      "Government Schemes (/api/schemes): Covers 8 verified schemes (PM-KISAN, Kalaignar Magalir Urimai Thogai, PMFBY, Solar Pump Subsidy, Ayushman Bharat/CMCHIS, Pudhumai Penn/Tamil Pudhalvan, Kalaignar Kanavu Illam/PMAY-G, TN Old Age Pension).",
      "Personalized Eligibility (/api/schemes/recommend): Evaluates farmer category, land size (<= 5 acres), and gender, then generates a friendly AI explanation."
    ]
  },
  {
    "num": "24",
    "title": "Technology Stack",
    "ta": "தொழில்நுட்ப அடுக்கு",
    "summary": "Modern, open-standards mobile and serverless stack chosen for low cost, bilingual Unicode fidelity, and rapid iteration.",
    "bullets": [
      "Mobile Frontend: Flutter (Dart SDK ^3.14.0), Material 3, google_fonts, speech_to_text, flutter_tts, sqflite, image_picker, url_launcher, http.",
      "Auth & Messaging: firebase_core ^5.2.0, firebase_auth ^7.1.0, google_sign_in ^7.2.0, firebase_messaging ^17.1.0.",
      "Backend & Hosting: Python 3.11+, FastAPI >= 0.115.0, Pydantic >= 2.9.0, httpx >= 0.27.0, Pillow >= 11.0.0, google-auth >= 2.35.0, SQLite3, Vercel (@vercel/python).",
      "AI & External APIs: Google Gemini REST API, Groq OpenAI-compatible API, Open-Meteo Weather & Geocoding APIs."
    ]
  },
  {
    "num": "25",
    "title": "Security Considerations",
    "ta": "பாதுகாப்பு அம்சங்கள்",
    "summary": "Defense-in-depth practices protecting user credentials, API keys, uploaded files, and medical/AI boundaries.",
    "bullets": [
      "Zero Client Secrets: Gemini and Groq keys live strictly in server-side Vercel environment variables; never embedded in Flutter Dart code or README.",
      "Cryptographic Auth: PBKDF2-HMAC-SHA256 (120,000 iterations), constant-time HMAC verification, 7-day JWT expiry, and Google X.509 Firebase token validation.",
      "Upload & Input Hygiene: Pydantic schema bounds, 10 MB file caps, magic-byte MIME verification, sanitized APK filenames, and optional ADMIN_UPDATE_KEY header protection.",
      "Hardening Recommendations: Replace default JWT_SECRET fallback check in production startup, restrict ALLOWED_ORIGINS from wildcard *, and configure Android release keystore."
    ]
  },
  {
    "num": "26",
    "title": "Testing and Validation",
    "ta": "சோதனை மற்றும் சரிபார்ப்பு",
    "summary": "Honest inventory of automated unit/integration test suites, live Vercel endpoint probes, and pending physical device verification.",
    "bullets": [
      "Backend Test Suite (26 pytest cases across 4 files): test_ai_service.py (4), test_backend_api.py (11), test_districts.py (3), test_weather_service.py (8) — validates endpoints, 38 districts, weather extraction, and Gemini->Groq fallback using monkeypatch mocks.",
      "Flutter Test Suite (frontend-apk/test/): backend_integration_test.dart (3 service fallback tests for Auth, FCM, and DataService) + widget_test.dart.",
      "Live Vercel Verification (Verified Now): /health (200 OK), /api/schemes (200 OK), /api/weather?city=Thanjavur (200 OK), /api/location/districts (38 districts, 200 OK).",
      "Pending Verification: Live end-to-end OCR scan on real hardware, physical Android STT/TTS noise testing, and full pytest/flutter test CI execution."
    ]
  },
  {
    "num": "27",
    "title": "Deployment Architecture",
    "ta": "நிறுவல் கட்டமைப்பு",
    "summary": "Continuous cloud backend deployment on Vercel paired with in-app Over-The-Air (OTA) Android APK release management.",
    "bullets": [
      "Backend Deployment: backend-api/vercel.json routes /(.*) to main.py via @vercel/python runtime.",
      "OTA APK Updates (/api/app/*): AppUpdateDialog checks version_code against /api/app/update; admins can upload new APKs via /api/app/admin or POST /api/app/upload-apk.",
      "Android Package: com.zenith.zenith_app v1.2.0+3 configured with INTERNET, RECORD_AUDIO, and POST_NOTIFICATIONS permissions."
    ]
  },
  {
    "num": "28",
    "title": "Limitations",
    "ta": "தற்போதைய வரம்புகள்",
    "summary": "Transparent documentation of current architectural constraints and incomplete client integrations.",
    "bullets": [
      "Ephemeral Vercel SQLite: /tmp/namma_ai.db resets when serverless containers recycle, losing user-created history/bookmarks/uploaded APKs.",
      "Frontend Stubs: namma_ocr_screen.dart (_simulateScan) and namma_location_screen.dart (static tiles) are not yet wired to their live backend endpoints.",
      "Static Reference Datasets: Mandi prices, daily bus/TANGEDCO notices, and 5 nearby centers (Thanjavur-focused) are seeded static datasets.",
      "Web & Signing Gaps: No standalone namma-ai-web app exists; Android build.gradle.kts uses debug signing for release builds; google-services.json is untracked."
    ]
  },
  {
    "num": "29",
    "title": "Future Enhancements",
    "ta": "எதிர்கால மேம்பாடுகள்",
    "summary": "Actionable engineering roadmap to transition Namma AI from MVP handover to state-scale production.",
    "bullets": [
      "Wire namma_ocr_screen.dart to image_picker + /api/ocr/scan & /ask, and execute live Tamil/English Patta & ration card OCR verification.",
      "Wire namma_location_screen.dart to /api/location/nearby + GPS coordinates and expand seeded centers across all 38 districts.",
      "Migrate backend SQLite persistence to managed PostgreSQL (Cloud SQL / Neon) or Cloud Firestore + Firebase Cloud Storage for APK artifacts.",
      "Integrate live Agmarknet/e-NAM mandi price feeds, configure Android production keystore signing, and add GitHub Actions CI for pytest + flutter test."
    ]
  },
  {
    "num": "30",
    "title": "Conclusion",
    "ta": "முடிவுரை",
    "summary": "Namma AI establishes a strong, modular, and genuinely accessible bilingual foundation for rural digital empowerment in Tamil Nadu.",
    "bullets": [
      "Live Vercel FastAPI backend (v2.0.2), multi-provider AI orchestration (Gemini + Groq), 38-district live Open-Meteo weather, and Flutter Android UI are operational and documented.",
      "Clear separation of verified capabilities vs. pending OCR/Nearby wiring equips the client team with a zero-surprise roadmap for final production rollout."
    ]
  }
] as const;
