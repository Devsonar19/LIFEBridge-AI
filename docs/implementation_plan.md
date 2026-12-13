# Systematic Implementation Plan — LIFEBridge AI

Execute sequentially on the `main` branch. Complete every file, contract, and verification gate before proceeding to the next phase.

---

## Phase 0: Repository & Project Bootstrap
**Goal:** Clean, web+mobile Flutter project skeleton compliant with hackathon rules (<10 MB, single `main` branch, zero secrets).

### 0.1 Project Initialization & Hygiene
- Initialize Flutter project in workspace root (`flutter create --platforms=web,android --project-name lifebridge_ai .`).
- Configure `.gitignore` to ignore `.env`, `.env.*` (except `.env.example`), `build/`, `.dart_tool/`, `.flutter-plugins*`, `*.apk`, `*.aab`, `*.ipa`, `*.mp4`, `*.mov`.
- Create `.env.example` with `GEMINI_API_KEY` and `GEMINI_MODEL=gemini-2.5-flash`.
- Configure `analysis_options.yaml` with `flutter_lints` + strict type rules (`strict-casts: true`, `strict-inference: true`, `strict-raw-types: true`).

### 0.2 Dependencies & Assets (`pubspec.yaml`)
- Dependencies: `flutter_bloc`, `equatable`, `http`, `google_fonts`, `lucide_icons_flutter`, `flutter_animate`, `image_picker`, `file_picker`, `record`, `geolocator`, `image`, `url_launcher`, `pdf`, `printing`, `intl`, `shared_preferences`.
- Dev dependencies: `flutter_test`, `bloc_test`, `mocktail`, `flutter_lints`.
- Register `assets/data/verified_helplines_in.json` and `assets/demo/` in `pubspec.yaml`.

### 0.3 Static Verified Data & Demo Media
- Author `assets/data/verified_helplines_in.json` covering all 8 canonical Indian emergency enum keys (`NATIONAL_EMERGENCY`, `MEDICAL_AMBULANCE`, `DISASTER_MANAGEMENT`, `FIRE_RESCUE`, `HIGHWAY_ACCIDENT`, `CHILD_HELPLINE`, `WOMEN_HELPLINE`, `POLICE`).
- Generate 3 clean, realistic compressed JPEG demo images (`demo_flood.jpg`, `demo_accident.jpg`, `demo_missing.jpg`), each strictly `< 80 KB` and `<= 800px` wide.

### Gate 0 Verification
- `flutter pub get` succeeds; `flutter analyze` passes with 0 issues; total demo asset folder `< 250 KB`.

---

## Phase 1: Design System, Bilingual Catalog & Glassmorphism Shell
**Goal:** Dual-theme (Clean White + Deep Dark) visual foundation, bilingual EN/HI string system, and responsive top bar.

### 1.1 Theme & Tokens (`lib/core/theme/`)
- `app_colors.dart`: `ThemeExtension<AppColors>` holding `canvas`, `ambientGlow1`, `ambientGlow2`, `glassFill`, `glassFillElevated`, `glassBorder`, `glassHighlight`, `textPrimary`, `textSecondary`, `textMuted`, `primaryAccent`, plus semantic urgency & verified colors.
- `app_typography.dart`: `Plus Jakarta Sans`, `Inter`, and `Noto Sans Devanagari` fallback via `google_fonts`.
- `app_theme.dart`: Light (`Clean White`) & Dark (`Deep Dark`) `ThemeData` with accessible focus borders and button themes (`minSize: Size(48, 48)`).
- `glass_decoration.dart`: `BackdropFilter` blur helper + multi-layered light/dark shadow recipes.

### 1.2 Core Shell & Reusable Widgets (`lib/core/widgets/`, `lib/core/l10n/`)
- `app_strings.dart`: Complete English (`en`) and Hindi (`hi`) localization lookup helper for every UI label, disclaimer, category name, urgency label, and error message.
- `ambient_background.dart`: Base canvas + subtle radial ambient orbs.
- `glass_card.dart`: Single-blur frosted glass container (`ClipRRect` + `BackdropFilter(sigmaX: 16, sigmaY: 16)` + 1px border + dual/triple-layer shadows).
- `urgency_badge.dart`: Glowing semantic pill (`CRITICAL`, `HIGH`, `MODERATE`, `LOW`) with `Semantics`.
- `pinned_sos_banner.dart`: High-contrast crimson glass bar for `Call 112 — National Emergency` (`minHeight: 52`).
- `theme_locale_cubit.dart` + `app.dart`: Live Light/Dark toggle and `EN / हिं` toggle with `HistoryDrawer` trigger.

### Gate 1 Verification
- `flutter analyze` passes; responsive glass shell renders cleanly at `390px` mobile and `1280px` desktop widths.

---

## Phase 2: Multimodal Crisis Intake & Live Demo Scenarios
**Goal:** Zero-login, one-screen multimodal intake supporting text, photo, voice recording / audio upload, GPS coordinates, and 3 one-tap demo presets.

### 2.1 Utilities & Data (`lib/core/utils/`, `lib/features/intake/data/`)
- `image_compressor.dart`: Pure Dart `image` package pipeline resizing uploaded bytes to max `1024px` dimension, JPEG quality `78`, returning compressed `Uint8List`.
- `demo_scenarios.dart`: 3 realistic presets (*Flooded School Street [Hindi/EN]*, *Highway Road Accident [EN]*, *Missing Child Alert [Hinglish]*) loading bundled compressed asset bytes + realistic descriptions.

### 2.2 Intake UI (`lib/features/intake/presentation/`)
- `voice_recorder_button.dart`: `record` microphone toggle with duration timer, 60s max cap, pulsing recording ring, and graceful Web permission error handling + `file_picker` audio upload fallback.
- `multimodal_input_card.dart`: Multiline emergency text input, attachment preview strip (photo thumbnail, voice pill, GPS coordinate pill with remove `×` buttons), `48x48+` tactile glass action buttons (**Photo**, **Voice**, **Upload Audio**, **GPS**), and primary **Analyze Crisis** CTA.
- `demo_scenario_strip.dart`: Responsive horizontal/wrap strip of 3 one-tap scenario cards.
- `intake_screen.dart`: Centered `maxWidth: 760` layout with safety footer.

### Gate 2 Verification
- Demo presets populate text + compressed image preview; empty submission shows accessible validation message; `flutter analyze` passes.

---

## Phase 3: Gemini Multimodal Engine & Verified Resource Mapper
**Goal:** Single-call multimodal Gemini integration with strict JSON contract, defensive parsing, and zero-hallucination verified helpline lookup.

### 3.1 Domain Models (`lib/features/triage/domain/models/`)
- `crisis_input.dart`: Immutable `Equatable` holding `text`, `imageBytes`, `imageMimeType`, `audioBytes`, `audioMimeType`, `latitude`, `longitude`, `languageCode`, `clarificationContext`.
- `verified_resource.dart`: `ResourceCategory` enum + `VerifiedResource` model (`id`, `serviceNameEn`, `serviceNameHi`, `phoneNumber`, `categoryLabelEn`, `categoryLabelHi`, `descriptionEn`, `descriptionHi`).
- `triage_result.dart`: Immutable `Equatable` holding `id`, `createdAt`, `crisisCategory`, `urgencyLevel`, `urgencyReason`, `title`, `userReportedSummary`, `visualObservations`, `extractedEntities`, `doNowSteps`, `avoidSteps`, `missingInfoPrompts`, `resourceCategories`, `nearbyMapsQueries`, `confidenceNote`, `languageCode`, `inputSnapshot`.

### 3.2 Data Services & BLoC (`lib/features/triage/data/`, `lib/features/triage/bloc/`)
- `verified_resource_repository.dart`: Loads and caches `assets/data/verified_helplines_in.json`, resolves enum keys cleanly, and enforces `NATIONAL_EMERGENCY` (`112`) fallback when empty/unknown.
- `triage_parser.dart`: Strips markdown code fences (` ```json `), decodes JSON safely, validates enums with safe defaults, and throws `TriageParseException` only on unrecoverable payloads.
- `gemini_triage_service.dart`: Direct `http` call to Gemini `v1beta/models/{model}:generateContent` with `systemInstruction`, multimodal `parts` (prompt + image `inlineData` + audio `inlineData` + GPS + target language), `generationConfig.responseMimeType = 'application/json'`, `responseSchema`, and `30s` timeout.
- `triage_bloc.dart`: Handles `TriageSubmitted`, `TriageClarificationSubmitted`, `TriageLoadedFromHistory`, `TriageReset`; emits progressive loading status messages and safe offline emergency fallback on `TriageError`.

### Gate 3 Verification
- Unit tests verify `TriageParser` and `VerifiedResourceRepository`; `TriageBloc` handles success, clarification refinement, missing API key, and network errors gracefully.

---

## Phase 4: Triage Dashboard, Clarifier Loop & SitRep Export
**Goal:** Structured action dashboard, visual findings separation, interactive checklists, clarifiers, verified helplines, and WhatsApp/PDF SitRep export.

### 4.1 Dashboard Widgets (`lib/features/triage/presentation/`)
- `incident_summary_card.dart`: `UrgencyBadge`, category pill, headline, user-reported summary, extracted entity chips, and *"AI-Assisted Triage — Verify with Authorities"* badge.
- `visual_findings_card.dart`: Displays uploaded photo thumbnail + bulleted observations labeled *"Detected from image (Unverified)"*.
- `action_plan_card.dart`: Interactive checkable **Do Immediately** and **Avoid** step lists tracking completion state for SitRep inclusion.
- `clarifier_chips_bar.dart`: Renders `missing_info_prompts` chips; tapping opens inline context input + **Update Analysis** button triggering `TriageClarificationSubmitted`.
- `verified_resources_card.dart`: Verified helpline cards with **Verified** emerald badge, visible large phone number, one-tap `tel:` launch + clipboard copy fallback, and Google Maps search query chips (`https://www.google.com/maps/search/?api=1&query=...`).
- `triage_dashboard_screen.dart`: Responsive `maxWidth: 960` dashboard with conditional `PinnedSosBanner` (`CRITICAL`), floating bottom glass bar (**Generate Shareable SitRep** + **New Report**), and offline emergency fallback card on `TriageError`.

### 4.2 SitRep Export (`lib/features/report/`)
- `sitrep_formatter.dart`: Formats structured English or Hindi WhatsApp/SMS dispatch report including Incident ID, timestamp, GPS/location, urgency, user-reported facts, unverified AI visual findings, checklist status, and verified helplines.
- `pdf_export_service.dart`: Generates clean, printable/downloadable A4 SitRep PDF via `pdf` + `printing`.
- `sitrep_sheet.dart`: Modal sheet / dialog with live formatted preview, **Copy for WhatsApp / SMS** with confirmation snackbar, and **Export PDF**.

### Gate 4 Verification
- Full UI flow Intake -> Dashboard -> Checklist -> Clarifier -> SitRep Copy & PDF Export works on Web & mobile layouts with zero console or analyzer errors.

---

## Phase 5: Local History, Bilingual Polish & Accessibility Audit
**Goal:** Persistent local incident history, complete EN/HI UI parity, and WCAG AA/AAA accessibility compliance.

### 5.1 Local History (`lib/features/history/`)
- `history_repository.dart`: Saves/loads up to 25 recent `TriageResult` entries in `shared_preferences` (JSON encoded, stripping oversized raw audio bytes if needed while keeping lightweight thumbnail/summary).
- `history_cubit.dart`: Manages history list (`loadHistory`, `saveIncident`, `deleteIncident`, `clearAll`).
- `history_drawer.dart`: Frosted glass side drawer listing saved incidents with urgency dot, title, timestamp, reopen action, and delete button.

### 5.2 Bilingual & Accessibility Audit
- Verify every button, header, tooltip, error banner, and disclaimer switches cleanly between `EN` and `हिं`.
- Audit all interactive elements for `minWidth/minHeight >= 48dp`, `Semantics` labels, keyboard tab traversal, reduced-motion respect (`MediaQuery.disableAnimationsOf`), and Light/Dark contrast.

### Gate 5 Verification
- Reloading preserves local history; EN/HI toggle updates all chrome and dashboard labels; zero analyzer warnings.

---

## Phase 6: Automated Testing, Optimization & Final Audit
**Goal:** Complete test coverage, production web build verification, comprehensive `README.md`, and repo compliance audit.

### 6.1 Automated Test Suite (`test/`)
- `test/unit/triage_parser_test.dart`: Valid JSON, markdown-fenced JSON, partial fields, unknown enum fallback, malformed payload exception.
- `test/unit/verified_resource_repository_test.dart`: Every enum key resolves; empty/unknown keys fall back to `NATIONAL_EMERGENCY` (`112`).
- `test/unit/sitrep_formatter_test.dart`: EN & HI formatting, checklist status, unverified disclaimer presence.
- `test/widget/intake_screen_test.dart`: Controls, 3 demo cards, empty-submission validation, EN/HI & Light/Dark toggles.
- `test/widget/triage_dashboard_test.dart`: Conditional `CRITICAL` red `Call 112` banner, unverified disclaimer badge, verified helpline badges.

### 6.2 Documentation & Submission Audit
- Write root `README.md` covering problem, chosen vertical, architecture diagram, safety guardrails, setup (`--dart-define=GEMINI_API_KEY=...`), test commands, assumptions, and demo link placeholder.
- Run `flutter test`, `flutter analyze`, and `flutter build web --release`.
- Verify single `main` branch, no secrets committed, and repository size strictly `< 10 MB`.
