# Namma AI — Flutter Application Redesign & Implementation Guide

## 1. Objective
Rebuild the existing Namma AI Android application as a production-oriented, Tamil-first rural AI assistant. Preserve working backend contracts and authentication. Replace the old UI, particularly after onboarding. This README is an implementation specification for Antigravity, not a claim that the application is already implemented.

## 2. Mandatory branding and asset rules
- The supplied `generated-image.png` is the official **in-app logo**, not the Android launcher icon. Copy it without altering its artwork to `assets/branding/in_app_logo.png`. Preserve aspect ratio with BoxFit.contain. Use it on splash, onboarding, login, About and appropriate branded headers. Do not redraw, recolor or crop it.
- The separately supplied white-background PNG is the **launcher icon only**. Map it to `assets/branding/app_icon.png` and configure Android launcher resources. Never substitute it for the in-app logo.
- The separately supplied transparent farmer–robot handshake GIF is the **shared loading animation**. Map it to `assets/branding/loading_handshake.gif`. Use it for startup and meaningful AI/API processing, with a compact inline version where appropriate. Do not use it as a launcher icon. Avoid artificial delays; stop the animation when the operation finishes or fails. Provide accessible loading text and a static fallback for reduced motion.
- Inventory existing asset files before coding. The names above are target aliases, not assertions about existing filenames. Locate each original asset and map it; report missing files instead of silently substituting generated art. The logo is the only asset available for verification while preparing this README.
- Background images are individual 9:16 decorative assets. Map existing filenames to screen IDs; do not stretch or bake text/buttons into images. Use BoxFit.cover with suitable alignment, and a solid cream fallback. Keep main content legible; use plain surfaces over busy imagery. Never use a collage as a full screen.

## 3. Design system
Primary #16834A; dark emerald #0F5132; canvas #F7FAF5; mint #E7F5E9; text #122318; muted #53695A; accent #F5C542 (sparingly, with dark text). White cards, 1px subtle borders, 16–24dp radii, 16–24dp horizontal spacing. Use Noto Sans Tamil and a compatible Latin font such as Plus Jakarta Sans, with licensed bundled fonts or system fallbacks. Body 16sp, labels 14sp, headings 24–28sp. Support system font scaling. No glow, neon, glassmorphism, excessive gradients, heavy shadows or decorative animation. Use restrained 180–260ms transitions. Minimum 48dp touch targets; check contrast and screen-reader labels.

Build reusable AppScaffold, BrandLogo, ScreenBackground, PrimaryButton, SecondaryButton, AppTextField, SectionCard, EmptyState, ErrorState, LoadingState and VoiceControl. Use SafeArea, LayoutBuilder, scrolling forms, keyboard-aware padding and responsive constraints. Backgrounds sit behind widgets in a Stack; content remains real Flutter widgets. Never use absolute pixel positioning from a mockup. Keep bottom navigation above Android gesture insets.

## 4. Screen-by-screen implementation
Each row specifies the route, foreground widgets to overlay, and functional behavior. Use localized labels and actual data, never fake production results.

| Screen / route | Foreground widgets | Logic and navigation |
|---|---|---|
| 01 Splash `/` | Official logo centered, app title, compact handshake GIF | Initialize preferences, session and cache; route to language, onboarding, login or home; handle startup failure with retry. |
| 02 Update `/update` | Version notice, Update, optional Later | Use verified version policy; block only mandatory updates; open configured store URL. |
| 03 Language `/language` | Tamil / English selection, Continue | Persist locale; Tamil default; rebuild localized UI. |
| 04 Welcome `/welcome` | Logo, short value proposition, Continue | Mark onboarding complete; route to login. |
| 05 Google login `/login` | Logo, Google sign-in, privacy link, guest option if supported | Use existing auth flow; prevent duplicate submissions; handle cancel/error. No phone/password inputs unless explicitly approved. |
| 06 Village setup `/setup` | District, village, optional location permission, Save/Skip | Validate selections; persist preferences; manual entry if location denied. |
| 07 Home `/home` | Greeting, logo, prominent mic, text question field, four category cards, recent answers | Submit question, open voice flow or module; fetch recent data with offline fallback. |
| 08 Explore `/explore` | Search, category cards, filters | Filter available modules; open selected route; clear search. |
| 09 Voice `/voice` | Mic, waveform, Tamil transcript, Stop, Edit, Submit | Request mic permission on use; idle/listening/review/submitting states; cancel safely. |
| 10 AI chat `/chat` | Message list, text composer, mic, Send, Stop | Validate nonempty input; send to AI service; show loading, retry, and cancel; retain conversation ID. |
| 11 AI result `/answer/:id` | Answer, source links, speak/stop, save, share, follow-up | Render sanitized content; use TTS; persist bookmark; share via native sheet. |
| 12 Agriculture `/agriculture` | Crop, growth stage, issue/question, Ask | Validate crop and input; send contextual query; provide advisory with uncertainty. |
| 13 Crop scan `/crop-scan` | Camera/gallery, preview, Retake, Analyze | Request permission only when needed; validate image size/type; upload with consent. |
| 14 Crop diagnosis `/crop-result/:id` | Findings, confidence if returned, next actions | Render actual model response; indicate uncertainty; advise agricultural expert verification. |
| 15 Schemes `/schemes` | Search, category filters, scheme cards | Load official/verified catalogue; cache dated results; navigate to details. |
| 16 Scheme details `/scheme/:id` | Eligibility, benefits, documents, official link | Display source and last-updated date; launch official URL; no invented benefits. |
| 17 Eligibility `/eligibility/:id` | Only required eligibility fields, Check | Validate, minimize personal data; return indicative eligibility, not approval. |
| 18 Document scan `/document-scan` | Camera/gallery, preview, Scan | Consent before upload; OCR service or supported local OCR; handle unreadable images. |
| 19 OCR result `/ocr-result/:id` | Editable extracted text, Copy, Explain | Preserve original text; allow corrections; submit selected text for explanation. |
| 20 Document explanation `/document-help/:id` | Plain-language explanation, Speak, Save | Distinguish extracted facts from AI interpretation; no fabricated official instructions. |
| 21 Healthcare `/health` | Health topics, symptom question, emergency shortcut | General information only; show urgent-care guidance for red flags; never diagnose. |
| 22 First aid `/first-aid` | Searchable verified guidance, emergency button | Use reviewed content; clearly distinguish emergency actions from AI advice. |
| 23 Emergency `/emergency` | Verified helpline cards, Call confirmation | Open native dialer after user action; verify configured numbers before release. |
| 24 Rural services `/services` | Weather, transport, electricity, service-centre cards | Route to available integrations; clearly label unavailable services. |
| 25 Service details `/service/:type` | Location/date filters, refresh, source, results | Fetch supported data; show timestamps, errors and stale cache; never fabricate live data. |
| 26 History `/history` | Search, date filter, conversation cards, delete | Paginate local/server history; confirm deletion; reopen conversation. |
| 27 Saved `/saved` | Bookmark cards, search, remove | Read local bookmarks; sync where authorized; support offline reading. |
| 28 Offline `/offline` | Download packs, size, progress, remove | Check network/storage; verify downloads; distinguish cached answers from live AI. |
| 29 Notifications `/notifications` | Notification list, read state | Request push permission contextually; open valid routes; mark read. |
| 30 Profile `/profile` | Account, language, village, Settings, Sign out | Edit allowed fields; guest upgrade if supported; confirm sign-out; isolate user data. |
| 31 Settings `/settings` | Language, voice speed, offline preferences, privacy, About | Persist changes; expose accessibility and cache controls; clear data only after confirmation. |
| 32 About `/about` | Official in-app logo, version, support/privacy links | Read actual package version and configured support links. |

## 5. Animated floating bottom navigation
Four destinations: Home, Explore, History, Profile. Use Material icons (home, explore, history, person). Create a rounded white floating bar with a thin border, no glow. Selected icon sits inside a 48dp circular mint fill with a 2dp emerald ring. Move the ring horizontally to the selected destination with AnimatedAlign or AnimatedPositioned, 260ms easeInOutCubic. Fade/scale selected icon subtly (1.0 to 1.06). Keep labels visible and stable; use selected semantics. Use equal-width Expanded destinations and derive the ring center from actual layout width. Keep page state with IndexedStack or existing stateful nested routing. Preserve tab scroll state. Hide navigation on splash, login, camera and immersive voice screens; restore it on return. Back navigation must respect each tab stack. Disable motion for reduced-motion preference. Avoid adding a second navigation system if one already exists.

## 6. Application architecture and logic
Prefer existing project conventions; otherwise separate presentation, application/state, domain and data layers. Suggested feature folders: auth, home, assistant, agriculture, schemes, documents, healthcare, services, history, offline, profile. Use one consistent state-management approach (existing solution, or Riverpod if none). Use existing router or go_router. Repository interfaces isolate network and local storage. Inject dependencies to support tests.

Startup: load locale and onboarding preferences; initialize existing authentication; restore valid session; open cache; determine destination. Do not force sign-in for supported guest browsing. Protect authenticated routes. On logout cancel requests, revoke/clear session as appropriate and clear private caches. Never log tokens or sensitive queries.

AI request: idle -> validating -> submitting -> response/error/cancelled. Trim input, attach locale and conversation ID, use existing backend endpoint; avoid duplicate requests and stale responses. Implement bounded timeout and retry for safe transient failures. Use request IDs/idempotency where supported. Display the actual response, not mock output. Preserve user draft on failure. Show loading GIF only while work is active.

Voice: use the existing speech stack or compatible Flutter STT/TTS packages. Prefer ta-IN and en-IN where available. Check availability rather than assuming Tamil offline recognition. Show editable transcript. Stop listening before TTS, release resources on screen disposal, and stop speech when user requests. Provide keyboard alternative and clear permission-denied state.

## 7. Backend integration
Inspect current FastAPI routes, OpenAPI schema if available, auth configuration, request/response models, and existing Flutter services before editing. Preserve real endpoints, auth headers and response contracts. Do not invent endpoint URLs. If Gemini/Groq and Firebase are already configured, preserve them; otherwise treat integration as a separate task requiring configuration. Keep LLM secrets server-side; never embed them in Flutter or README. Fallback between model providers only on supported server-side transient failures, with bounded attempts. Do not send private documents to an alternative provider without appropriate consent and policy.

Define typed DTOs from actual contracts. Centralize base URL via environment/build configuration, HTTPS in production, token attachment and refresh, error mapping, timeout/cancellation. Handle 401, 403, 429, 5xx and offline separately. Redact sensitive logging. Where backend support is missing, report the dependency and disable the feature gracefully instead of simulating successful data.

## 8. Offline, privacy and reliability
Use existing persistence or SQLite for conversations/bookmarks and approved offline packs. Store credentials in secure storage, not plain preferences. Cache records with owner ID, timestamps and schema version. Never expose one account's cache to another. Clearly mark offline/stale content; cloud AI is unavailable offline unless a real local model exists. Queue only explicitly supported operations and avoid silently uploading private content on reconnection. Provide delete/export controls where supported. Request camera, mic, location and notifications only in relevant flows. Do not require unnecessary permissions.

## 9. Asset integration
After verifying actual files, organize as:

```text
assets/
  branding/
    in_app_logo.png
    app_icon.png
    loading_handshake.gif
  backgrounds/
    splash.png
    home.png
    ... (one verified file per available screen)
```

Register existing directories in pubspec.yaml:

```yaml
flutter:
  assets:
    - assets/branding/
    - assets/backgrounds/
```

Do not register nonexistent directories. Configure launcher icon tooling using the existing compatible package or native Android resources. Display the GIF via Flutter Image.asset with BoxFit.contain and a static error fallback. Check actual GIF transparency, resolution, loop, file size and frame timing before release. Do not upscale low-resolution art and call it HD. Use device profiling to assess decoding and memory. Native Android launch splash should use a static logo; show GIF only in Flutter after startup.

## 10. Implementation order and acceptance criteria
1. Audit existing source, assets, API contracts and dependencies; list missing items and preserve working behavior.
2. Implement theme, localization, shared components, asset registry and routing.
3. Rebuild startup/auth screens, then Home/Explore and animated bottom navigation.
4. Implement assistant, voice, agriculture, schemes, document and health flows with actual services.
5. Implement history, offline, settings and profile; validate permission and failure states.
6. Run `flutter pub get`, `dart format .`, `flutter analyze`, `flutter test`, then `flutter build apk --release` with existing signing configuration. Do not expose signing secrets.
7. Test on actual Android devices: small and large screens, Tamil text scaling, keyboard, back navigation, rotation policy, slow network, offline, permissions, login cancellation, loading GIF alpha and smoothness, ring animation, accessibility and release startup.

Acceptance: every visible button works or has an explicit unavailable state; no clipped Tamil labels; no glow; consistent typography; no mock live data; correct logo/icon/GIF distinction; navigation preserves state; no infinite loaders; meaningful errors and retries; APK build succeeds and device tests are documented. Report actual test results separately from pending tests.

## 11. Antigravity implementation prompt
Read this README fully and inspect the existing Namma AI Flutter project before making changes. Implement the entire redesign, especially all screens after onboarding, preserving existing backend and authentication. Use the supplied official in-app logo everywhere branding is needed, the separate white PNG only for launcher resources, and the separate transparent handshake GIF for loading. Map every real asset to its correct screen. Build functional Flutter overlays, not flattened screenshots. Implement the animated circular bottom navigation, localization, real API logic, responsive layout and accessibility. Avoid glow, heavy shadows, fake results and unnecessary UI decoration. Work in incremental changes, run tests and report missing dependencies, modified files and actual build/device-test results. Do not claim successful integration or APK generation without verifying it.

## 12. Scope and limitations
This is a standalone README reconstructed from the conversation requirements. The previous README, original asset ZIP, launcher PNG, GIF, source code and API contracts were not available in the current working directory. Screen IDs, target filenames, animation timing and architecture defaults are proposed implementation decisions. Verify them against the actual project. No Flutter build or device test has been performed in preparing this document.
