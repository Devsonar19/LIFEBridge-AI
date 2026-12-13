# Project Memory & Context — LIFEBridge AI

Persistent working context for developers and AI coding agents. Update this file at the end of every build phase.

## 1. Project Identity
- **App Name:** LIFEBridge AI
- **Hackathon Vertical:** Real-World Crisis Response & Emergency Triage
- **Stack:** Flutter (Web + Android responsive), Dart, `flutter_bloc`, Gemini API (`http` REST), `google_fonts`, `lucide_icons_flutter`, `pdf`, `printing`
- **Design Language:** Minimalist Glassmorphism — Clean White (Light) & Deep Dark dual themes, detailed multi-layered shadows, clean sans-serif + Devanagari fonts.

---

## 2. Hard Hackathon Constraints (Always Verify)
- **Git Branch:** Single branch ONLY (`main`). Never branch.
- **Repo Size:** Strictly under **10 MB** total (`.git` + workspace).
- **Visibility:** Public GitHub repository.
- **Submission Attempts:** Max 2 attempts — verify everything thoroughly before submitting.
- **AI Responsibility:**
  - Zero AI-generated phone numbers (static JSON enum lookup only).
  - Clearly label all AI observations and action plans as unverified guidance.
- **Evaluation Priorities:** Code Quality, Security, Efficiency, Testing, Accessibility, Problem Statement Alignment.

---

## 3. Locked Technical Decisions
| Area | Locked Choice | Rationale |
|---|---|---|
| State Management | `flutter_bloc` (`TriageBloc`, `HistoryCubit`, `ThemeLocaleCubit`) | Clean separation, testable via `bloc_test`, predictable states. |
| Media Handling | `Uint8List` across all layers (no `dart:io` in `lib/`) | Guarantees identical execution on Flutter Web and Android. |
| Gemini Invocation | Single multimodal REST request returning structured JSON | Lowest latency, lowest token usage, single point of validation, strict schema control. |
| Secret Management | `--dart-define=GEMINI_API_KEY=...` | Zero risk of committing keys to public GitHub repo. |
| Font Loading | `google_fonts` (`Plus Jakarta Sans`, `Inter`, `Noto Sans Devanagari`) | Crisp bilingual typography without bloating repo size with `.ttf` files. |
| Local Persistence | `shared_preferences` (JSON serialized list) | Zero backend setup, works seamlessly on Web (`localStorage`) and Mobile. |

---

## 4. Verified Helpline Enum Contract (India)
Gemini may ONLY return these keys in `resource_categories`:
- `NATIONAL_EMERGENCY` -> `112`
- `MEDICAL_AMBULANCE` -> `108`
- `DISASTER_MANAGEMENT` -> `1070` / `1077`
- `FIRE_RESCUE` -> `101`
- `HIGHWAY_ACCIDENT` -> `1033`
- `CHILD_HELPLINE` -> `1098`
- `WOMEN_HELPLINE` -> `1091`
- `POLICE` -> `100`

---

## 5. Known Technical Edge Cases & Mitigations
1. **Flutter Web Voice Recording:** Browser requires HTTPS or `localhost` for mic access. Always wrap `record` calls in `try/catch` and show a friendly snackbar + audio file upload fallback (`file_picker`) if permission is denied—never block text/photo submission.
2. **Flutter Web `tel:` Links:** On desktop browsers, `tel:112` may prompt an external app picker; always display the phone number visibly in large bold text alongside a one-tap copy fallback if needed.
3. **Gemini JSON Fence Artifacts:** Even with `responseMimeType: 'application/json'`, occasionally models wrap output in ```` ```json ... ``` ````. `TriageParser` must strip code fences defensively before `jsonDecode`.
4. **BackdropFilter Performance on Web:** Avoid nesting multiple `BackdropFilter` widgets inside a single card. Use one blur layer per `GlassCard`.
5. **Active Gemini Model ID:** Keep `GEMINI_MODEL` configurable via `--dart-define` (default `gemini-2.5-flash`) and verify against active Gemini API models.

---

## 6. Phase Progress Tracker
- [x] Phase 0: Repository & Project Bootstrap
- [x] Phase 1: Design System & Glassmorphism Shell
- [x] Phase 2: Multimodal Crisis Intake & Live Demo Scenarios
- [x] Phase 3: Gemini Multimodal Engine & Verified Resource Mapper
- [x] Phase 4: Triage Dashboard, Clarifier Loop & SitRep Export
- [x] Phase 5: Local History, Bilingual Polish & Accessibility Audit
- [x] Phase 6: Automated Testing, Optimization & Submission

---

## 7. Run & Test Commands Reference
```bash
# Run on Chrome (Web) with Gemini API key
flutter run -d chrome --dart-define=GEMINI_API_KEY=YOUR_KEY_HERE

# Static analysis
flutter analyze

# Automated unit & widget tests
flutter test

# Production web build check
flutter build web --release --dart-define=GEMINI_API_KEY=YOUR_KEY_HERE

# Verify repo size is well under 10 MB
du -sh .git
```
