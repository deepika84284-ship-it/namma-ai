# Namma AI – Rural Accessible Multimodal AI Assistant

> A voice-enabled, Tamil-first multimodal AI assistant designed for rural communities to bridge the digital divide, providing seamless access to agricultural advisory, government welfare schemes, and essential everyday services with robust offline support.

---

## 📌 1. Project Overview & Objective

### Overview
Rural communities frequently face severe barriers when trying to access critical, time-sensitive information. Complex digital portals, literacy constraints, regional language nuances, and unstable internet connectivity leave millions unable to benefit from agricultural advisory services and public welfare schemes.

**Namma AI** is built from the ground up to empower rural users by offering an intuitive, voice-first multimodal assistant. By prioritizing Tamil speech recognition and synthesis, natural language understanding, and reliable offline caching, Namma AI makes digital services as natural and accessible as speaking to a knowledgeable community guide.

### Core Objectives
- **Break Language & Literacy Barriers**: Provide a conversational Tamil voice interface (Speech-to-Text and Text-to-Speech) so users can interact without needing to read or type complex queries.
- **Democratize Agricultural Knowledge**: Deliver real-time, actionable insights on crop management, pest control, weather forecasts, and market trends.
- **Simplify Citizen Entitlements**: Enable citizens to discover, verify eligibility for, and navigate government schemes and welfare programs.
- **Ensure Resilience with Offline Support**: Store essential data and emergency contacts locally in SQLite so critical guidance remains accessible even in low-bandwidth or no-connectivity scenarios.
- **Multimodal Accessibility**: Support both voice queries and visual/text inputs for versatile interactions.

---

## ✨ 2. Core Features

- **🗣️ Tamil Voice-First Interface**:
  - High-accuracy Tamil Speech-to-Text (STT) for natural voice queries.
  - Expressive Tamil Text-to-Speech (TTS) for conversational auditory responses.
- **🌾 Agricultural Intelligence**:
  - Advisory for crop cycles, soil health, fertilizer management, and seasonal best practices.
  - Pest diagnosis guidance and weather-linked farm alerts.
- **🏛️ Government Welfare Scheme Navigator**:
  - Searchable database of state and central schemes (e.g., PM-KISAN, crop insurance, rural subsidies).
  - Simple eligibility screening through step-by-step conversational prompts.
- **💾 Offline-First Architecture**:
  - Local SQLite caching for frequently accessed advisory guides, emergency helplines, and basic scheme information when internet connectivity is unavailable.
  - Automatic synchronization with the cloud backend when connectivity is restored.
- **🤖 Intelligent Question Answering**:
  - Powered by a FastAPI backend integrated with advanced AI models / LLMs tuned for context-aware rural queries.
- **🔒 Secure Cloud Integration**:
  - Firebase Authentication for user accounts and profile management.
  - Firebase Cloud Storage for secure media and document backup.

---

## 🛠️ 3. Tech Stack & Prerequisites

### Tech Stack
| Component | Technology | Purpose |
| :--- | :--- | :--- |
| **Mobile Client** | Flutter (Dart) | Cross-platform Android mobile application development |
| **Backend & API** | Python, FastAPI | High-performance asynchronous REST API backend |
| **AI & NLP** | AI Model / LLM API | Context-aware reasoning, Q&A, and conversational intelligence |
| **Voice Processing** | Tamil STT & TTS | Speech-to-Text recognition and Text-to-Speech audio generation |
| **Offline Database** | SQLite | Local on-device storage for offline caching and instant retrieval |
| **Cloud Services** | Firebase | Cloud storage for media files and user authentication |
| **Version Control** | GitHub | Source code management and collaborative development |

### Prerequisites
Before setting up the project, ensure you have the following installed on your workstation:
- **Flutter SDK**: Version 3.19.0 or higher ([Flutter Install Guide](https://docs.flutter.dev/get-started/install))
- **Dart SDK**: Bundled with Flutter
- **Android Command-Line Tools & SDK**: For building and signing APKs (`sdkmanager`, `flutter build apk`)
- **Python**: Version 3.10 or higher ([Python Downloads](https://www.python.org/downloads/))
- **Git**: For source code version control
- **Physical Android Device** (with USB debugging enabled) or a configured command-line emulator instance for testing

---

## 📁 4. Project Structure

```text
namma-ai/
├── backend/
│   ├── app/
│   │   ├── api/
│   │   │   ├── v1/
│   │   │   │   ├── endpoints/
│   │   │   │   │   ├── agriculture.py
│   │   │   │   │   ├── chat.py
│   │   │   │   │   ├── schemes.py
│   │   │   │   │   └── voice.py
│   │   │   │   └── api.py
│   │   ├── core/
│   │   │   ├── config.py
│   │   │   └── security.py
│   │   ├── db/
│   │   │   └── session.py
│   │   ├── services/
│   │   │   ├── ai_service.py
│   │   │   ├── stt_service.py
│   │   │   └── tts_service.py
│   │   └── main.py
│   ├── tests/
│   ├── .env.example
│   ├── Dockerfile
│   ├── requirements.txt
│   └── README.md
│
├── mobile/
│   ├── android/
│   ├── assets/
│   │   ├── icons/
│   │   ├── images/
│   │   └── audio/
│   ├── lib/
│   │   ├── core/
│   │   │   ├── constants/
│   │   │   ├── theme/
│   │   │   └── utils/
│   │   ├── data/
│   │   │   ├── datasources/
│   │   │   │   ├── local/          # SQLite database helpers
│   │   │   │   └── remote/         # FastAPI & Firebase connectors
│   │   │   ├── models/
│   │   │   └── repositories/
│   │   ├── domain/
│   │   │   ├── entities/
│   │   │   └── usecases/
│   │   ├── presentation/
│   │   │   ├── controllers/
│   │   │   ├── screens/
│   │   │   │   ├── home/
│   │   │   │   ├── voice_chat/
│   │   │   │   ├── agriculture/
│   │   │   │   └── schemes/
│   │   │   └── widgets/
│   │   └── main.dart
│   ├── pubspec.yaml
│   └── README.md
│
├── .gitignore
├── LICENSE
└── README.md
```

---

## 🚀 5. Setup & Installation Instructions

### A. Backend Setup (FastAPI & Python AI Engine)

1. **Clone the repository**:
   ```bash
   git clone https://github.com/your-username/namma-ai.git
   cd namma-ai/backend
   ```

2. **Create and activate a virtual environment**:
   ```bash
   # Windows (PowerShell)
   python -m venv venv
   .\venv\Scripts\Activate.ps1

   # Linux / macOS
   python3 -m venv venv
   source venv/bin/activate
   ```

3. **Install dependencies**:
   ```bash
   pip install -r requirements.txt
   ```

4. **Configure Environment Variables**:
   Create a `.env` file from `.env.example`:
   ```bash
   cp .env.example .env
   ```
   Populate your API keys and configuration values:
   ```env
   AI_MODEL_API_KEY=your_ai_key_here
   TAMIL_STT_API_KEY=your_stt_key_here
   TAMIL_TTS_API_KEY=your_tts_key_here
   FIREBASE_CREDENTIALS_PATH=./firebase-admin.json
   ```

5. **Start the FastAPI Development Server**:
   ```bash
   uvicorn app.main:app --host 0.0.0.0 --port 8000 --reload
   ```
   Interactive API documentation will be available at `http://localhost:8000/docs`.

---

### B. Mobile App Setup (Flutter)

1. **Navigate to the mobile directory**:
   ```bash
   cd ../mobile
   ```

2. **Install Flutter dependencies**:
   ```bash
   flutter pub get
   ```

3. **Configure Firebase**:
   - Download `google-services.json` from the Firebase Console for your Android app.
   - Place `google-services.json` into the `mobile/android/app/` directory.

4. **Verify Environment**:
   Run Flutter doctor to verify that Flutter and Android command-line toolchains are healthy:
   ```bash
   flutter doctor
   ```

5. **Run the App in Debug Mode**:
   Connect an Android device with USB debugging enabled and execute:
   ```bash
   flutter run
   ```

6. **Build Release APK**:
   To package an optimized standalone APK:
   ```bash
   flutter build apk --release
   ```
   The generated APK will be output to:
   `mobile/build/app/outputs/flutter-apk/app-release.apk`

---

## 🗺️ 6. Next Steps & Roadmap

- [ ] **Phase 1: Foundation & Voice Prototyping**
  - Implement basic Tamil STT / TTS pipeline integration.
  - Setup core FastAPI gateway and local SQLite cache structure.
- [ ] **Phase 2: Domain-Specific Intelligence**
  - Build curated Tamil prompt templates and retrieval mechanisms for agriculture and government schemes.
  - Integrate image-based crop disease inspection (multimodal visual inputs).
- [ ] **Phase 3: Robust Offline Capabilities**
  - Implement compressed on-device SQLite databases for key agricultural handbook data and welfare schematics.
  - Add offline voice command matching for emergency utilities.
- [ ] **Phase 4: Field Testing & Optimization**
  - Deploy and test with rural user groups for voice dialect recognition accuracy.
  - Optimize APK size and low-RAM device performance.
- [ ] **Phase 5: Multi-Dialect & Regional Expansion**
  - Refine speech models to support regional Tamil dialects and idioms.
  - Explore expansion into neighboring regional languages.

---

## 🤝 Contributing
Contributions are welcome! Please follow standard GitHub workflow:
1. Fork the repository.
2. Create your feature branch (`git checkout -b feature/AmazingFeature`).
3. Commit your changes (`git commit -m 'Add some AmazingFeature'`).
4. Push to the branch (`git push origin feature/AmazingFeature`).
5. Open a Pull Request.

---

## 📄 License
This project is licensed under the MIT License - see the `LICENSE` file for details.
#   n a m m a - a i  
 