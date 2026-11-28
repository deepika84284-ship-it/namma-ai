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

## 2. Core Features

- **Tamil Voice-First Interface**: Tamil Speech-to-Text (`speech_to_text`) and Text-to-Speech (`flutter_tts`) for hands-free interaction.
- **AI Chat & Multimodal Q&A**: Context-aware FastAPI backend powered by Gemini (`AI_MODEL_API_KEY` / `AI_MODEL_NAME`) for rural, agriculture, health, and scheme queries.
- **Agricultural & Crop Disease Support**: Crop advisory, disease guidance, and daily services (weather, power status, bus timings, PHC, e-Sevai).
- **Government Welfare Schemes**: Browse and query rural and agricultural welfare schemes.
- **Document OCR & Saved Items**: Scan/process documents via `/ocr` and bookmark important responses.
- **Offline-First Storage**: On-device SQLite caching (`sqflite`) paired with backend SQLite persistence (`namma_ai.db`).
- **Auth, Notifications & Cloud Sync**: Firebase Authentication, Firebase Cloud Messaging (FCM), and Supabase integration.

---

## 3. Tech Stack & Prerequisites

### Tech Stack
| Component | Technology | Purpose |
| :--- | :--- | :--- |
| **Mobile Client (`frontend-apk/`)** | Flutter (Dart) | Android mobile application & APK builds |
| **Backend & API (`backend-api/`)** | Python, FastAPI, Uvicorn | REST API server, AI orchestration, and SQLite persistence |
| **AI & NLP** | Gemini API (`AI_MODEL_NAME`) | Context-aware Q&A and conversational assistance |
| **Voice Processing** | `speech_to_text`, `flutter_tts` | On-device Tamil/English voice input and audio output |
| **Local Storage** | SQLite (`sqflite` / `sqlite3`) | Offline caching on mobile and backend database |
| **Cloud Services** | Firebase & Supabase | Auth, push notifications (FCM), and cloud data services |
| **Deployment** | Render (`render.yaml`, `Procfile`) | Managed backend hosting |

### Prerequisites
- **Python**: 3.10 or higher
- **Flutter SDK**: 3.19.0 or higher (Dart SDK `^3.14.0` per `frontend-apk/pubspec.yaml`)
- **Android SDK / Command-Line Tools**: For building and running Android APKs
- **Git**: For version control

---

## 4. Repository Structure

```text
namma-ai/
├── backend-api/
│   ├── routers/                # API route modules (auth, chat, agriculture, schemes, health, voice, ocr, offline, etc.)
│   ├── services/               # AI service integration (ai_service.py)
│   ├── utils/                  # Security & Firebase verification utilities
│   ├── .env.example            # Environment variable template
│   ├── database.py             # SQLite initialization & helpers
│   ├── main.py                 # FastAPI application entry point
│   ├── models.py               # Data models
│   ├── namma_routes.py         # Additional route definitions
│   ├── Procfile                # Process startup command
│   ├── requirements.txt        # Python dependencies
│   └── schemas.py              # Pydantic request/response schemas
│
├── frontend-apk/
│   ├── android/                # Android Gradle & manifest configuration
│   ├── assets/                 # Images and UI pack illustrations
│   ├── lib/
│   │   ├── screens/            # App screens (home, voice, chat, agri/schemes, disease, health, ocr, offline, etc.)
│   │   ├── services/           # API, auth, FCM, local SQLite, and Supabase services
│   │   ├── theme/              # App theme configuration
│   │   └── main.dart           # Flutter entry point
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

1. **Navigate to the backend directory**:
   ```bash
   cd backend-api
   ```

2. **Create and activate a virtual environment**:
   ```powershell
   # Windows (PowerShell)
   python -m venv venv
   .\venv\Scripts\Activate.ps1
   ```
   ```bash
   # Linux / macOS
   python3 -m venv venv
   source venv/bin/activate
   ```

3. **Install dependencies**:
   ```bash
   pip install -r requirements.txt
   ```

4. **Configure environment variables**:
   Copy `.env.example` to `.env` and fill in your credentials:
   ```bash
   cp .env.example .env
   ```
   Key variables in `backend-api/.env.example`:
   ```env
   AI_MODEL_API_KEY=your_ai_key_here
   AI_MODEL_NAME=gemini-2.5-flash
   FIREBASE_CREDENTIALS_PATH=./firebase-admin.json
   JWT_SECRET=change-this-to-a-long-random-secret
   ALLOWED_ORIGINS=http://localhost,http://127.0.0.1,http://10.0.2.2
   DATABASE_PATH=./namma_ai.db
   ```

5. **Run the FastAPI server**:
   ```bash
   uvicorn main:app --host 0.0.0.0 --port 8000 --reload
   ```
   - Health check: `http://localhost:8000/health`
   - Interactive API docs: `http://localhost:8000/docs`

---

### B. Mobile App (`frontend-apk/`)

1. **Navigate to the mobile directory**:
   ```bash
   cd frontend-apk
   ```

2. **Install Flutter dependencies**:
   ```bash
   flutter pub get
   ```

3. **Configure Firebase (if using Auth / FCM)**:
   - Place your `google-services.json` file inside `frontend-apk/android/app/`.

4. **Verify toolchain**:
   ```bash
   flutter doctor
   ```

5. **Run in debug mode**:
   ```bash
   flutter run
   ```

6. **Build release APK**:
   ```bash
   flutter build apk --release
   ```
   The generated APK will be output to:
   `frontend-apk/build/app/outputs/flutter-apk/app-release.apk`

---

## 6. Deployment (`render.yaml`)

`render.yaml` is configured to deploy `backend-api` as a Python web service on Render:
- **Root Directory**: `backend-api`
- **Build Command**: `pip install -r requirements.txt`
- **Start Command**: `uvicorn main:app --host 0.0.0.0 --port $PORT`
- **Health Check Path**: `/health`
