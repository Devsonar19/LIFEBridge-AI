# Engineering & AI Agent Rules — LIFEBridge AI

These rules govern all code generation, refactoring, Git operations, and testing in this repository.

## 1. Git & Hackathon Submission Rules (Non-Negotiable)
1. **Single Branch Only:** All commits must stay on `main`. Do NOT create feature branches, dev branches, or PR branches.
2. **Repository Size Under 10 MB:**
   - Never commit `build/`, `.dart_tool/`, `.apk`, `.ipa`, `.aab`, `.mp4`, `.mov`, or raw uncompressed images.
   - Compress every bundled demo asset in `assets/demo/` to under **100 KB** (JPEG/WebP, max 800px width).
   - Host any demonstration video externally (YouTube/Loom/Drive link) and link it inside `README.md`.
   - Run `git count-objects -vH` or `du -sh .git` before final push to verify total size is well under 10 MB.
3. **Clean Commit History:** Commit in logical, conventional milestones (`feat:`, `fix:`, `test:`, `docs:`, `style:`).

---

## 2. Security & Responsible AI Rules
1. **No Hardcoded Secrets:** Never commit API keys, tokens, or `.env` files. Read keys exclusively through `String.fromEnvironment('GEMINI_API_KEY')` and document setup in `.env.example` and `README.md`.
2. **Zero Fabricated Emergency Contacts:**
   - Never ask Gemini to generate phone numbers, NGO phone lines, or street addresses of shelters.
   - All phone numbers rendered in the UI must originate from `assets/data/verified_helplines_in.json` via `VerifiedResourceRepository`.
   - For nearby physical facilities (hospitals, shelters, police stations), launch a verified Google Maps search query URL (`https://www.google.com/maps/search/?api=1&query=...`) instead of inventing locations.
3. **Explicit Unverified AI Labeling:**
   - Never present AI visual findings or triage advice as confirmed facts.
   - Every Triage Dashboard screen must display a visible **"AI-Assisted Triage — Verify with Authorities"** indicator and keep **User-Reported Facts** visually separate from **AI Visual Observations**.
4. **Input Validation:** Cap uploaded images to 1024px max dimension (JPEG quality 75–80) and enforce reasonable audio duration limits (max 60 seconds) to prevent payload abuse and latency spikes.

---

## 3. Flutter & Dart Code Quality Rules
1. **Web-Safe Imports:** Never import `dart:io` in `lib/features/` or `lib/core/`. Use `Uint8List` and `XFile.readAsBytes()` so both Flutter Web and Mobile builds work identically.
2. **Strict Typing & Immutability:** All domain models and BLoC states must be immutable (`final` fields, `const` constructors where possible, extending `Equatable`). Avoid `dynamic` maps in UI widgets.
3. **No Business Logic in Widgets:** UI widgets only dispatch events to `TriageBloc`/`HistoryCubit` and render state. All JSON parsing, image resizing, and resource lookup logic lives in `data/` or `core/utils/`.
4. **Zero Lint Warnings:** Code must pass `flutter analyze` with zero errors and zero warnings before each phase commit.
5. **Small, Composable Widgets:** Keep widget files focused and readable; extract reusable cards (`GlassCard`, `UrgencyBadge`, `ActionPlanCard`) instead of building monolithic 600-line screens.

---

## 4. Design & Accessibility Rules
1. **Glassmorphism Fidelity:** Apply `BackdropFilter(filter: ImageFilter.blur(sigmaX: 16, sigmaY: 16))` clipped with `ClipRRect`, translucent fills, crisp `1px` borders, and dual-layer `BoxShadow` (contact + ambient). Avoid heavy overlapping blurs inside long scrolling lists to keep Web frame rates smooth.
2. **Dual-Theme Parity:** Every custom widget must read colors from `Theme.of(context)` or `AppColors` theme extensions—never hardcode `Colors.black` or `Colors.white` directly inside feature screens.
3. **Typography:** Use `GoogleFonts.inter` / `GoogleFonts.plusJakartaSans` with `GoogleFonts.notoSansDevanagari` fallback for Hindi text. Do not bundle local `.ttf` font files into the repo.
4. **Touch Targets & Semantics:**
   - Every interactive button, chip, and toggle must have a minimum hit area of `48 x 48 dp`.
   - Wrap icon-only buttons, urgency badges, and emergency call buttons with descriptive `Semantics(label: ..., button: true)` wrappers.
   - Ensure text contrast meets WCAG AA minimum (and AAA on primary body copy and SOS actions) in both Clean White and Deep Dark modes.

---

## 5. Testing Requirements
Every core logic path must have automated tests under `test/`:
1. **Unit Tests:**
   - `TriageParser`: valid JSON, JSON wrapped in markdown fences, missing optional fields, unknown enum fallback.
   - `VerifiedResourceRepository`: every enum key resolves to a verified contact; empty/invalid keys fall back to `112`.
   - `SitRepFormatter`: formats English and Hindi outputs cleanly with unverified-AI disclaimer included.
2. **Widget Tests:**
   - `IntakeScreen`: renders input controls, demo scenario cards, and language/theme toggles; validates empty-submission guard.
   - `TriageDashboardScreen`: pins red `Call 112` banner when `urgencyLevel == UrgencyLevel.critical` and displays verified badges on helplines.
3. All tests must pass via `flutter test` before submission.
