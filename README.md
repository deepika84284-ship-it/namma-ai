# Namma AI – Rural Accessible Multimodal AI Assistant

> A voice-enabled, Tamil-first multimodal AI assistant designed for rural communities to bridge the digital divide, providing seamless access to agricultural advisory, government welfare schemes, health & daily services, and offline support.

---

## 1. Project Overview & Objective

### Overview
Rural communities frequently face barriers when trying to access critical, time-sensitive information—complex digital portals, literacy constraints, regional language nuances, and unstable internet connectivity.

**Namma AI** is built as a voice-first multimodal assistant with a **FastAPI backend (`backend-api/`)** and a **Flutter Android mobile app (`frontend-apk/`)**. By prioritizing Tamil speech recognition and synthesis, AI-powered guidance, and local SQLite offline caching, Namma AI makes essential information accessible in both online and low-connectivity environments.

### Core Objectives
- **Break Language & Literacy Barriers**: Provide a conversational Tamil voice interface (Speech-to-Text and Text-to-Speech) alongside text and visual inputs.
- **Democratize Agricultural Knowledge**: Deliver actionable guidance on crop management, disease/pest inspection, weather, and daily rural services.
- **Simplify Citizen Entitlements**: Help citizens discover and check eligibility for state and central government welfare schemes.
- **Ensure Resilience with Offline Support**: Cache essential guides, helplines, and scheme data locally in SQLite for offline access.
- **Multimodal Accessibility**: Support voice queries, text chat, and OCR/document scanning.

---

## 2. Mobile App UI, Color Theme & Screen Flow (`frontend-apk/`)

*(This section documents the exact design system, color palette, screens, and app logic used in `frontend-apk/` for generating UI mockups, screen illustrations, and redesign concepts.)*

### A. Brand & Color Palette (`lib/theme/namma_theme.dart` & `lib/main.dart`)
- **Theme Style**: Warm, nature-inspired **Rural Emerald & Harvest Gold** Material 3 light theme (`useMaterial3: true`), designed for high outdoor readability and friendly accessibility for Tamil/rural users.
- **Typography**: `Plus Jakarta Sans` (`google_fonts`), paired with clear Tamil (`தமிழ்`) and English bilingual labels.
- **Core Colors**:

| Token | Hex | Usage |
| :--- | :--- | :--- |
| **Deep Emerald** | `#0F5132` | Deep brand accents, shadow tint, headers |
| **Primary Green** | `#16834A` / `#16A34A` | Primary buttons, active bottom-nav tab, Material 3 seed |
| **Leaf Green** | `#198754` | Secondary green accents, status badges |
| **Dark Green** | `#075B36` | High-contrast dark green text/icons |
| **Light Green** | `#E7F5E9` / `#DCFCE7` | Active pill backgrounds, icon containers, soft mint highlights |
| **Scaffold / Mint Bg** | `#F7FAF5` / `#F4F8F5` | App background canvas (soft off-white mint) |
| **Pure White** | `#FFFFFF` | Floating cards, bottom nav bar, dialogs |
| **Hairline Border** | `#E2EAE4` | Subtle card & nav borders |
| **Accent Yellow / Harvest Gold** | `#F5C542` / `#F59E0B` | Highlights, weather/alert badges, gold accents |
| **Splash Sky Blue** | `#7DD3FC` | Top gradient on splash screen (`#7DD3FC` → `#DCFCE7` → `#16A34A`) |
| **Text Dark** | `#122318` | Primary readable headings & body text |
| **Text Muted** | `#53695A` | Subtitles, secondary labels, timestamps |

- **Shapes & Elevation**:
  - Cards: `16px–24px` rounded corners with subtle emerald-tinted shadows (`NammaShadows.card`).
  - Floating 4-tab Bottom Navigation Bar: `28px` pill container with `#E2EAE4` border and `#E8F5E9` active tab highlight.
  - Dialogs (e.g., App Update Dialog): `24px` rounded white modal with `#DCFCE7` header icon badge and full-width emerald CTA.

### B. Existing Visual Assets (`frontend-apk/assets/`)
- `assets/images/namma_ai_logo.png` — App logo
- `assets/ui_pack/robot_mascot.gif` — Animated Namma AI mascot
- `assets/ui_pack/farmer_illustration.png` — Farmer onboarding/login illustration
- `assets/ui_pack/Airy Paddy Fields with Countryside Hut.png` — Rural paddy field banner
- `assets/ui_pack/Misty Pastoral Rice Fields and Hut.png` — Pastoral rice fields banner
- `assets/ui_pack/Serene Green Voice Assistant Landscape.png` — Voice assistant hero illustration
- `assets/ui_pack/Eco-Farming Technology Landscape.png` — Eco-farming tech illustration

### C. App Startup, Navigation Flow & Screen Logic
1. **App Launch (`NammaSplashScreen`) & Auto-Update Check**:
   - Gradient sky-to-emerald splash (`#7DD3FC` → `#DCFCE7` → `#16A34A`) with floating logo and *"Ask • Learn • Grow"*.
   - Immediately calls `GET /api/app/update` on open; if a newer APK version exists, displays **`NammaUpdateDialog`** (`lib/widgets/app_update_dialog.dart`) with version diff (`v1.0.0 → v1.x.x`), Tamil/English release notes, optional **Required Update** lock, and one-tap APK download.
2. **Language Selection (`NammaLanguageScreen`)**:
   - First-launch bilingual selector: **தமிழ் (Tamil)** or **English**.
3. **Onboarding & Auth (`NammaOnboardingScreen`)**:
   - Farmer illustration hero, Google / Firebase Sign-In or Guest mode, village & profile setup.
4. **Main Shell — 4-Tab Floating Bottom Navigation**:
   - **Home (`NammaHomeScreen`)**: Personalized Tamil/English greeting, local weather & village card, quick voice/chat prompt chips, daily rural services shortcut, recent queries, offline cache counter.
   - **Explore (`NammaExploreScreen`)**: Grid of all rural AI tools and services.
   - **History (`NammaHistoryScreen`)**: Past voice & text Q&A history (synced online + cached locally in SQLite).
   - **Profile (`namma_helplines_profile_screens.dart`)**: User village/language settings, emergency helplines (`108`, `104`, etc.), and sign-out.
5. **Dedicated Feature Screens (`frontend-apk/lib/screens/`)**:
   - **Voice Assistant (`NammaVoiceScreen`)**: Large mic pulse UI with Tamil STT (`speech_to_text`) and spoken TTS (`flutter_tts`) responses.
   - **AI Chat (`NammaChatScreen`)**: Conversational chat bubbles with quick rural prompts and voice playback.
   - **Agriculture & Welfare Schemes (`NammaAgriSchemesScreen`)**: Crop advisories (Paddy, Banana, etc.) and searchable PM-KISAN / TN welfare scheme eligibility cards.
   - **Crop Disease Inspector (`NammaDiseaseScreen`)**: Upload/capture leaf/crop photo for AI diagnosis & remedies.
   - **Document OCR (`NammaOcrScreen`)**: Scan government notices, patta/chitta, or certificates and ask AI questions about them.
   - **Health Awareness (`NammaHealthScreen`)**: First-aid/ORS guides with mandatory `108` / `104` medical helpline disclaimer.
   - **Daily Services (`NammaDailyServicesScreen`)**: Weather forecast, power supply status, bus timings, PHC clinic, and e-Sevai info.
   - **Nearby Centers (`NammaLocationScreen`)**: Nearby PHC, e-Sevai/CSC, and Uzhavar Santhai directory.
   - **Saved & Offline (`NammaSavedScreen`, `NammaOfflineScreen`)**: Bookmarked answers and offline SQLite (`namma_ai_offline.db`) mode.
   - **Notifications & Analytics (`NammaNotificationsScreen`, `NammaAnalyticsScreen`)**: Push alerts (FCM) and usage insights.

### D. Online / Offline & AI Architecture
- **Live Backend**: `https://namma-ai-xi.vercel.app` (`ZenithApiService` in `lib/services/api_service.dart`).
- **Offline Storage**: `sqflite` (`LocalDbService` in `lib/services/local_db_service.dart`) caches agriculture guides, schemes, and chat history in `namma_ai_offline.db`.
- **AI Engine (`backend-api/services/ai_service.py`)**: Google Gemini (`AI_MODEL_API_KEY`) as primary multimodal AI + Groq open-source LLM (`GROQ_API_KEY`, default `openai/gpt-oss-120b`) as automatic fallback.

---

## 3. Tech Stack & Prerequisites

| Component | Technology | Purpose |
| :--- | :--- | :--- |
| **Mobile Client (`frontend-apk/`)** | Flutter (Dart `^3.14.0`) | Android mobile application & APK builds |
| **Backend & API (`backend-api/`)** | Python 3.11, FastAPI, Uvicorn | REST API server, AI orchestration, and SQLite persistence |
| **AI & NLP** | Google Gemini + Groq Fallback | Context-aware Tamil/English Q&A, crop vision, and OCR |
| **Voice Processing** | `speech_to_text`, `flutter_tts` | On-device Tamil/English voice input and audio output |
| **Local Storage** | SQLite (`sqflite` / `sqlite3`) | Offline caching on mobile and backend database |
| **Cloud Services** | Firebase & Supabase | Auth, push notifications (FCM), and cloud data services |
| **Deployment** | Vercel (`vercel.json`) / Render (`render.yaml`) | Managed backend hosting |

---

## 4. Repository Structure

```text
namma-ai/
├── backend-api/
│   ├── routers/                # API route modules (auth, chat, agriculture, schemes, health, voice, ocr, offline, app_update, etc.)
│   ├── services/               # AI service integration (ai_service.py: Gemini + Groq fallback)
│   ├── utils/                  # Security & Firebase verification utilities
│   ├── .env.example            # Environment variable template
│   ├── database.py             # SQLite initialization & seed data
│   ├── main.py                 # FastAPI application entry point
│   ├── models.py               # Data models
│   ├── namma_routes.py         # Additional route definitions
│   ├── Procfile                # Process startup command
│   ├── requirements.txt        # Python dependencies
│   ├── schemas.py              # Pydantic request/response schemas
│   └── vercel.json             # Vercel serverless config for FastAPI
│
├── frontend-apk/
│   ├── android/                # Android Gradle & manifest configuration
│   ├── assets/                 # App logo and UI pack illustrations
│   ├── lib/
│   │   ├── screens/            # App screens (splash, language, onboarding, home, voice, chat, agri/schemes, disease, health, ocr, offline, etc.)
│   │   ├── services/           # API, auth, FCM, local SQLite, and Supabase services
│   │   ├── theme/              # NammaColors, NammaShadows, and Tamil/English strings
│   │   ├── widgets/            # Reusable widgets (app_update_dialog.dart)
│   │   └── main.dart           # Flutter entry point & startup update check
│   ├── supabase/               # Supabase functions and migrations
│   ├── test/                   # Flutter widget & integration tests
│   └── pubspec.yaml            # Flutter dependencies & assets
│
├── .gitignore
├── render.yaml                 # Render deployment config for backend-api
└── README.md
```

---

## 5. Setup & Installation

### A. Backend API (`backend-api/`)

1. **Create and activate a virtual environment**:
   ```powershell
   cd backend-api
   python -m venv venv
   .\venv\Scripts\python.exe -m pip install -r requirements.txt
   ```

2. **Configure environment variables**:
   Copy `backend-api/.env.example` to `backend-api/.env` and fill in your keys:
   ```env
   AI_MODEL_API_KEY=your_gemini_key_here
   AI_MODEL_NAME=gemini-flash-latest
   GROQ_API_KEY=your_groq_key_here
   GROQ_MODEL_NAME=openai/gpt-oss-120b
   ALLOWED_ORIGINS=*
   DATABASE_PATH=./namma_ai.db
   ```

3. **Run the FastAPI server**:
   ```powershell
   cd backend-api
   .\venv\Scripts\python.exe -m uvicorn main:app --host 0.0.0.0 --port 8000 --reload
   ```
   - Health check: `http://127.0.0.1:8000/health`
   - Interactive API docs: `http://127.0.0.1:8000/docs`
   - App update check: `http://127.0.0.1:8000/api/app/update`

---

### B. Mobile App (`frontend-apk/`)

1. **Install Flutter dependencies**:
   ```bash
   cd frontend-apk
   flutter pub get
   ```

2. **Configure Firebase**:
   - Place your `google-services.json` file inside `frontend-apk/android/app/`.

3. **Run or Build Release APK**:
   ```bash
   flutter run
   flutter build apk --release
   ```
   Output APK: `frontend-apk/build/app/outputs/flutter-apk/app-release.apk`
