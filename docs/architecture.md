# System Architecture — LIFEBridge AI

## 1. Architectural Pattern
LIFEBridge AI follows a **Feature-First Clean Architecture** in Flutter with **BLoC (`flutter_bloc`)** for predictable state management, strict separation between AI inference and verified static data, and full cross-platform compatibility (Flutter Web + Mobile) using `Uint8List` byte streams instead of `dart:io` file paths.

```text
[ UI Layer (Glassmorphism Widgets + Dual Theme) ]
                       │
                       ▼
[ State Layer (TriageBloc / HistoryCubit / ThemeLocaleCubit) ]
                       │
         ┌─────────────┴─────────────┐
         ▼                           ▼
[ GeminiTriageService ]     [ VerifiedResourceRepository ]
 (Multimodal API +            (Static Audited JSON Registry
  Strict JSON Schema)          Mapped by Category Enum Only)
         │                           │
         └─────────────┬─────────────┘
                       ▼
           [ TriageResult Domain Model ]
                       │
         ┌─────────────┴─────────────┐
         ▼                           ▼
[ SitRepExportService ]     [ LocalHistoryStorage ]
 (WhatsApp Copy + PDF)       (SharedPreferences JSON)
```

---

## 2. Repository Directory Structure

```text
lifebridge_ai/
├── .github/
├── assets/
│   ├── data/
│   │   └── verified_helplines_in.json   # Audited static Indian helplines
│   └── demo/
│       ├── demo_flood.jpg               # Compressed < 80 KB
│       ├── demo_accident.jpg            # Compressed < 80 KB
│       └── demo_missing.jpg             # Compressed < 80 KB
├── docs/
│   ├── PRD.md
│   ├── architecture.md
│   ├── rules.md
│   ├── design_system.md
│   ├── implementation_plan.md
│   └── memory.md
├── lib/
│   ├── main.dart
│   ├── app.dart                         # MaterialApp, Theme & Locale providers
│   ├── core/
│   │   ├── config/
│   │   │   └── env_config.dart          # --dart-define API key & model config
│   │   ├── l10n/
│   │   │   └── app_strings.dart         # Bilingual EN / HI UI string catalog
│   │   ├── theme/
│   │   │   ├── app_colors.dart          # Clean White & Deep Dark tokens
│   │   │   ├── app_typography.dart      # Inter / Plus Jakarta Sans + Devanagari
│   │   │   ├── app_theme.dart           # ThemeData (light & dark)
│   │   │   └── glass_decoration.dart    # BackdropFilter + dual-layer shadows
│   │   ├── widgets/
│   │   │   ├── glass_card.dart
│   │   │   ├── urgency_badge.dart
│   │   │   ├── pinned_sos_banner.dart
│   │   │   └── ambient_background.dart
│   │   └── utils/
│   │       ├── image_compressor.dart    # Client-side resize to <=1024px
│   │       └── accessibility_helpers.dart
│   ├── features/
│   │   ├── intake/
│   │   │   ├── data/demo_scenarios.dart
│   │   │   └── presentation/
│   │   │       ├── screens/intake_screen.dart
│   │   │       └── widgets/
│   │   │           ├── multimodal_input_card.dart
│   │   │           ├── voice_recorder_button.dart
│   │   │           └── demo_scenario_strip.dart
│   │   ├── triage/
│   │   │   ├── domain/
│   │   │   │   ├── models/crisis_input.dart
│   │   │   │   ├── models/triage_result.dart
│   │   │   │   └── models/verified_resource.dart
│   │   │   ├── data/
│   │   │   │   ├── gemini_triage_service.dart
│   │   │   │   ├── triage_parser.dart   # Defensive JSON parsing + fallback
│   │   │   │   └── verified_resource_repository.dart
│   │   │   ├── bloc/
│   │   │   │   ├── triage_bloc.dart
│   │   │   │   ├── triage_event.dart
│   │   │   │   └── triage_state.dart
│   │   │   └── presentation/
│   │   │       ├── screens/triage_dashboard_screen.dart
│   │   │       └── widgets/
│   │   │           ├── incident_summary_card.dart
│   │   │           ├── visual_findings_card.dart
│   │   │           ├── action_plan_card.dart
│   │   │           ├── clarifier_chips_bar.dart
│   │   │           └── verified_resources_card.dart
│   │   ├── report/
│   │   │   ├── services/sitrep_formatter.dart
│   │   │   ├── services/pdf_export_service.dart
│   │   │   └── presentation/sitrep_sheet.dart
│   │   └── history/
│   │       ├── data/history_repository.dart
│   │       ├── cubit/history_cubit.dart
│   │       └── presentation/history_drawer.dart
├── test/
│   ├── unit/
│   │   ├── triage_parser_test.dart
│   │   ├── verified_resource_repository_test.dart
│   │   └── sitrep_formatter_test.dart
│   └── widget/
│       ├── intake_screen_test.dart
│       └── triage_dashboard_test.dart
├── .env.example
├── .gitignore
├── pubspec.yaml
└── README.md
```

---

## 3. Core Dependencies (`pubspec.yaml`)
- **State Management:** `flutter_bloc`, `equatable`
- **AI Integration:** Direct `http` REST integration with Gemini API `v1beta/models/{model}:generateContent` (configured via `EnvConfig`) for strict `responseMimeType`, `responseSchema`, `systemInstruction`, and multimodal `inlineData` support.
- **UI & Typography:** `google_fonts`, `lucide_icons_flutter`, `flutter_animate`
- **Multimodal Intake:** `image_picker`, `file_picker` (audio fallback on restricted browsers), `record`, `geolocator`, `image` (pure Dart client-side image resizing for Web + Mobile)
- **Actions & Reporting:** `url_launcher`, `pdf`, `printing`, `intl`, `shared_preferences`
- **Testing:** `flutter_test`, `bloc_test`, `mocktail`

---

## 4. Gemini API Integration & Strict Schema

### 4.1 Configuration (`env_config.dart`)
```dart
class EnvConfig {
  static const String geminiApiKey = String.fromEnvironment('GEMINI_API_KEY');
  static const String geminiModel = String.fromEnvironment(
    'GEMINI_MODEL',
    defaultValue: 'gemini-2.5-flash',
  );
  static bool get hasApiKey => geminiApiKey.trim().isNotEmpty;
}
```

### 4.2 Single-Call Multimodal Strategy
All attached modalities—user text, resized image bytes (`image/jpeg`), optional voice audio bytes (`audio/mp4`, `audio/wav`, `audio/webm`, `audio/mpeg`), optional GPS coordinates, and target output language (`en` or `hi`)—are sent in **one single `generateContent` request** with `responseMimeType: 'application/json'` and `responseSchema`.

### 4.3 Strict JSON Response Contract
```json
{
  "crisis_category": "FLOOD | MEDICAL | ROAD_ACCIDENT | MISSING_PERSON | FOOD_SHORTAGE | FIRE | PUBLIC_SAFETY | OTHER",
  "urgency_level": "CRITICAL | HIGH | MODERATE | LOW",
  "urgency_reason": "Short factual explanation of why this urgency level was chosen.",
  "title": "Concise 5-8 word incident headline in selected language",
  "user_reported_summary": "Clean summary strictly of what the user stated.",
  "visual_observations": [
    "Specific hazard or detail directly visible in the uploaded image (empty array if no image)."
  ],
  "extracted_entities": {
    "location_text": "Extracted landmark/area or 'Not specified'",
    "people_affected": "Estimated count or group (e.g., 'Children near school') or 'Unknown'",
    "primary_hazards": ["Rising floodwater", "Blocked road", "Nearby electrical pole"]
  },
  "do_now_steps": [
    "Clear, numbered immediate safety action 1",
    "Clear, numbered immediate safety action 2"
  ],
  "avoid_steps": [
    "Specific hazard to avoid 1"
  ],
  "missing_info_prompts": [
    "Approx. water depth?",
    "Exact school name or street?"
  ],
  "resource_categories": [
    "NATIONAL_EMERGENCY",
    "DISASTER_MANAGEMENT",
    "CHILD_HELPLINE"
  ],
  "nearby_maps_queries": [
    "nearest hospital",
    "disaster relief shelter"
  ],
  "confidence_note": "Brief note on any uncertainty or blurred visual input."
}
```

---

## 5. Verified Resource Mapping (Zero Hallucination Design)
Gemini **only** returns enum strings in `resource_categories`. `VerifiedResourceRepository` maps those keys to `assets/data/verified_helplines_in.json`:

| Enum Key | Official Service (India) | Number | Category |
|---|---|---|---|
| `NATIONAL_EMERGENCY` | National Emergency Response (ERSS) | `112` | Police / Fire / Medical |
| `MEDICAL_AMBULANCE` | Emergency Ambulance Service | `108` | Medical |
| `DISASTER_MANAGEMENT` | State / District Disaster Relief | `1070` / `1077` | Flood / Natural Disaster |
| `FIRE_RESCUE` | Fire & Rescue Services | `101` | Fire |
| `HIGHWAY_ACCIDENT` | National Highway Helpline | `1033` | Road Accident |
| `CHILD_HELPLINE` | Childline India | `1098` | Missing / At-Risk Child |
| `WOMEN_HELPLINE` | Women Helpline | `1091` | Public Safety |
| `POLICE` | Police Control Room | `100` | Law & Order |

*Fallback Rule:* If `resource_categories` is empty or contains unknown keys, the repository automatically includes `NATIONAL_EMERGENCY` (`112`).

---

## 6. Error Handling & Resilience
1. **Malformed / Partial JSON:** `TriageParser` strips markdown fences if present, validates enums against whitelists, provides safe defaults for missing optional arrays, and throws a typed `TriageParseException` only on completely unrecoverable payloads.
2. **Network / API Key Errors:** Emits `TriageError` state that still renders a **Safe Offline Emergency Card** with one-tap `112` and `108` call buttons plus a **Retry** action.
3. **Web Platform Guards:** Uses `Uint8List` everywhere; never imports `dart:io` in shared UI or service files so `flutter build web` compiles cleanly without conditional import crashes.
