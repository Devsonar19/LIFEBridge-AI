# LIFEBridge AI — Turning Real-World Crises into Structured Action

[![Launch Live App](https://img.shields.io/badge/Launch_Live_App-LIFEBridge_AI-C2410C?style=for-the-badge&logo=render&logoColor=white)](https://lifebridge-ai-3d0j.onrender.com/)

**Live Web App:** [Open LIFEBridge AI on Render](https://lifebridge-ai-3d0j.onrender.com/)  
**Vertical:** Crisis Response, Emergency Triage & Public Safety Assistance  
**Platform:** Responsive Flutter Web & Mobile (Android/iOS)  
**AI Engine:** Google Gemini Multimodal API (`gemini-2.5-flash` via strict JSON schema)

---

## 1. Problem Statement
During real-world emergencies—floods, road accidents, medical crises, missing persons, food shortages, and public safety threats—vital information arrives fragmented across panicked voice messages, blurry photos, screenshots, and incomplete texts in English, Hindi, or Hinglish. People under stress struggle to assess hidden hazards, decide immediate safe steps, find **verified** emergency helplines without hallucinated numbers, and relay clear facts to responders.

---

## 2. Key Capabilities
- **Zero-Login Multimodal Intake:** Unified screen combining free-form text (EN / HI / Hinglish), photo/screenshot upload (client-side resized to `<= 1024px` JPEG), voice recording (with audio file upload fallback), and one-tap GPS capture.
- **Single-Call Gemini Multimodal Triage:** Sends all attached inputs in one structured `generateContent` call with strict `responseSchema`, returning `crisis_category`, `urgency_level`, `user_reported_summary`, `visual_observations`, `extracted_entities`, `do_now_steps`, `avoid_steps`, `missing_info_prompts`, and `resource_categories`.
- **Zero-Hallucination Verified Helplines (India):** Gemini only outputs predefined enum tags (`NATIONAL_EMERGENCY`, `MEDICAL_AMBULANCE`, `DISASTER_MANAGEMENT`, `FIRE_RESCUE`, `HIGHWAY_ACCIDENT`, `CHILD_HELPLINE`, `WOMEN_HELPLINE`, `POLICE`). Actual phone numbers (`112`, `108`, `1070`, `1077`, `101`, `1033`, `1098`, `1091`, `100`) come exclusively from [`assets/data/verified_helplines_in.json`](assets/data/verified_helplines_in.json).
- **Critical-First SOS Override:** When `urgency_level == CRITICAL`, a high-contrast crimson **Call 112 — National Emergency** banner pins to the top of the dashboard.
- **Fact vs. Inference Separation:** Visually separates **User-Reported Details** from **AI Visual Observations (Unverified)** and labels all triage guidance with **"AI-Assisted Triage — Verify with Authorities"**.
- **Interactive Clarifiers & Checklists:** Tap `"What's Missing?"` prompt chips to refine triage; check off **Do Immediately** and **Avoid** items.
- **Smart SitRep Export:** Generates structured English/Hindi Situation Reports ready for **Copy for WhatsApp / SMS** and **A4 PDF Export**.
- **Dual Theme & Bilingual Toggle:** Warm Alabaster (Light) and Warm Obsidian (Dark) glassmorphism themes passing WCAG AA/AAA contrast ratios, plus live **EN / हिं** UI & AI output switching.
- **Local Incident History:** Saves recent reports locally via `shared_preferences` with zero accounts or backend setup.
- **Live Demo Scenarios:** Three compressed (`< 80 KB`) one-tap presets (*Flooded School Street*, *Highway Road Accident*, *Missing Child Alert*) for instant testing.

---

## 3. Architecture Overview
```text
[ UI Layer (Glassmorphism Widgets + Clean White / Deep Dark) ]
                       │
                       ▼
[ State Layer (TriageBloc / HistoryCubit / ThemeLocaleCubit) ]
                       │
         ┌─────────────┴─────────────┐
         ▼                           ▼
[ GeminiTriageService ]     [ VerifiedResourceRepository ]
 (Single Multimodal Call +    (Static Audited JSON Registry
  Strict JSON Schema)          Mapped by Category Enum Only)
         │                           │
         └─────────────┬─────────────┘
                       ▼
           [ TriageResult Domain Model ]
                       │
         ┌─────────────┴─────────────┐
         ▼                           ▼
[ SitRepFormatter + PDF ]   [ HistoryRepository (Local) ]
```

See full project documentation inside [`docs/`](docs/):
- [`docs/PRD.md`](docs/PRD.md)
- [`docs/architecture.md`](docs/architecture.md)
- [`docs/design_system.md`](docs/design_system.md)
- [`docs/implementation_plan.md`](docs/implementation_plan.md)
- [`docs/rules.md`](docs/rules.md)
- [`docs/memory.md`](docs/memory.md)

---

## 4. Safety, Security & Accuracy Guardrails
1. **No AI-Generated Phone Numbers:** Strict schema enum restriction + static local JSON lookup with guaranteed `112` fallback.
2. **Explicit Unverified Labeling:** Every triage dashboard & SitRep clearly separates user facts from AI observations and carries verification disclaimers.
3. **No Medical Diagnosis:** Guidance focuses exclusively on immediate physical safety and connecting to qualified responders.
4. **Input, URI & Proxy Hardening:** Rejects control characters (`InputSanitizer`), enforces `<= 1024px` images and `<= 4 MB` audio, validates `tel:` numbers and HTTPS proxy origins (`EmergencyLauncher`, `GeminiTriageService`), and serves Web builds with hardened Nginx headers ([`nginx.conf`](nginx.conf)).
5. **Offline Emergency Fallback:** On network or missing-key failures, the dashboard renders a Safe Emergency Fallback screen with one-tap `112` / `108` calling and retry options.

---

## 5. Setup & Run Instructions

### Prerequisites
- Flutter SDK (`3.x` / Dart `3.12+`)
- A Google Gemini API key from [Google AI Studio](https://aistudio.google.com/)

### Run Locally (Flutter Web)
```bash
flutter pub get
flutter run -d chrome --dart-define=GEMINI_API_KEY=YOUR_KEY_HERE
```

Optional model override:
```bash
flutter run -d chrome \
  --dart-define=GEMINI_API_KEY=YOUR_KEY_HERE \
  --dart-define=GEMINI_MODEL=gemini-2.5-flash
```

### Static Analysis, CI & Automated Verification
The [`.github/workflows/ci.yml`](.github/workflows/ci.yml) workflow enforces formatting, strict static analysis (`flutter analyze --fatal-infos`), and 50 unit, widget, security, PDF export, WCAG contrast, and accessibility guideline tests (`86.6%` line coverage):
```bash
dart format --output=none --set-exit-if-changed lib test
flutter analyze --fatal-infos
flutter test --coverage
flutter build web --release --dart-define=GEMINI_API_KEY=YOUR_KEY_HERE
```

---

## 6. Key Assumptions & Live Deployment
- Verified emergency numbers target **India** (`112`, `108`, `1070`, `1077`, `101`, `1033`, `1098`, `1091`, `100`).
- Browser voice recording requires `localhost` or HTTPS; audio file upload and text/photo intake remain available on restricted browsers.
- **Production Live Link:** [https://lifebridge-ai-3d0j.onrender.com/](https://lifebridge-ai-3d0j.onrender.com/) (served over HTTPS via Docker + hardened Nginx [`Dockerfile`](Dockerfile)).
