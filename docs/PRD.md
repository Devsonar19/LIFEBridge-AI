# Product Requirements Document (PRD) — LIFEBridge AI

## 1. Overview
- **Product Name:** LIFEBridge AI
- **Tagline:** Turning Real-World Crises into Structured Action
- **Chosen Vertical:** Crisis Response, Emergency Triage & Public Safety Assistance
- **Target Platform:** Responsive Flutter Web Application (primary hackathon demo) with full mobile layout compatibility (Android/iOS)
- **Core Mission:** Transform messy, unstructured, real-world crisis inputs—text, photographs, screenshots, and voice notes in English, Hindi, or Hinglish—into structured triage assessments, clear step-by-step safety actions, verified emergency connections, and shareable Situation Reports (SitReps).

---

## 2. Problem Statement
During real-world emergencies (floods, road accidents, medical crises, missing persons, food shortages, and public safety threats), vital information arrives fragmented across panicked voice messages, blurry photos, screenshots, and incomplete texts. People under stress struggle to:
1. Assess actual urgency and hidden hazards (e.g., submerged electrical poles in a flood photo).
2. Decide what to do immediately and what to avoid.
3. Locate the right verified emergency authority without encountering outdated or hallucinated contact numbers.
4. Relay clear, structured facts to responders, family, or local NGOs.

---

## 3. Target Personas
1. **Primary — Citizen / Bystander in Distress:** Needs zero-login, one-screen multimodal input (text/photo/voice), immediate high-contrast survival guidance in English or Hindi, and one-tap emergency dialing.
2. **Secondary — Community Volunteer / Coordinator:** Needs a clean, structured Situation Report (SitRep) with timestamps, GPS coordinates, visual findings, and verified escalation channels to coordinate local relief.
3. **Evaluator / Hackathon Judge:** Needs instant, zero-friction testing via pre-loaded realistic demo scenarios that prove genuine multimodal Gemini reasoning, safety guardrails, accessibility, and code quality.

---

## 4. Functional Requirements

### 4.1 Core MVP Features (Aligned to Hackathon Criteria)
| ID | Feature | Detailed Requirements |
|---|---|---|
| **FR-01** | **Smart Multimodal Input** | Unified intake form supporting simultaneous **text input**, **photo/screenshot upload** (gallery/file picker), **voice recording** (microphone capture with fallback to audio upload on restricted browsers), and optional **one-tap GPS coordinate capture**. |
| **FR-02** | **AI Triage & Risk Engine** | Single multimodal Gemini API call returning strict structured JSON: `crisis_category`, `urgency_level` (`CRITICAL`, `HIGH`, `MODERATE`, `LOW`), `summary`, `extracted_entities` (location, people affected, key facts), `visual_observations` (strictly what was detected in uploaded media), `missing_info_questions`, and `resource_categories`. |
| **FR-03** | **Context-Aware Action Planner** | Interactive, checkable action list split into **Do Immediately** and **Avoid** steps tailored to the specific hazards detected in both text and images. Every card displays an explicit unverified-AI disclaimer badge. |
| **FR-04** | **Verified Resource Connection** | Maps Gemini-selected category keys (never raw AI-generated phone numbers) against a local, verified directory of official Indian emergency helplines (`112`, `108`, `1070`, `1077`, `1098`, `1033`, `1091`, `101`, `100`). Provides one-tap **Call (`tel:`)** and **Find Nearby on Google Maps** actions. |
| **FR-05** | **Smart Situation Report (SitRep)** | Auto-generates a clean, formatted dispatch report containing Incident ID, Timestamp, GPS/Location, Urgency, User-Reported Facts, AI Visual Observations (marked unverified), and Checklist Status. Supports **Copy for WhatsApp/SMS** and **Export as PDF**. |
| **FR-06** | **Multilingual Support (EN / HI / Hinglish)** | Understands English, Devanagari Hindi, and Romanized Hinglish inputs (text and voice). Provides a persistent **EN / हिं** UI toggle that outputs triage summaries, action plans, and SitReps in the selected language. |

### 4.2 High-Impact Differentiators
| ID | Feature | Detailed Requirements |
|---|---|---|
| **FR-07** | **One-Tap Live Demo Scenarios** | Three bundled, compressed (<100 KB each) test scenarios on the Home Screen (*Flooded School Street + Hindi text*, *Highway Road Accident*, *Missing Child Alert*) so evaluators can trigger the live Gemini pipeline in one tap. |
| **FR-08** | **Interactive "What's Missing?" Clarifiers** | If critical triage info is absent (e.g., water depth, number of injured, landmark), Gemini returns 1–3 concise follow-up prompt chips. Tapping a chip appends context and re-runs triage seamlessly. |
| **FR-09** | **Critical-First SOS Override** | When `urgency_level == CRITICAL`, a high-contrast translucent crimson **Call 112 — National Emergency** bar pins to the top of the dashboard immediately. |
| **FR-10** | **Local Incident History** | Persists analyzed incidents locally via `shared_preferences` so users can reopen, review, or re-export past SitReps without requiring user accounts or cloud databases. |

---

## 5. Safety, Ethics & Accuracy Guardrails
1. **Zero AI-Generated Phone Numbers:** The Gemini prompt and JSON schema restrict the model to returning predefined resource enum tags only. Actual helpline numbers come exclusively from a static, audited local JSON registry.
2. **Fact vs. Inference Separation:** The UI visually separates **User-Reported Details** from **AI Visual Observations (Unverified)** and **AI-Generated Guidance — Verify with Authorities**.
3. **No Medical Diagnosis or Legal Claims:** Action plans focus on immediate physical safety, first-aid stabilization basics, and contacting qualified responders—never prescribing medication or claiming confirmed diagnoses.
4. **Graceful Failure Mode:** If the Gemini API fails, times out, or returns malformed output, the app falls back to a safe offline emergency card displaying `112` and core verified helplines rather than crashing or showing an empty error screen.

---

## 6. Non-Functional Requirements
- **Performance & Efficiency:** Compress/resize uploaded images client-side (max dimension 1024px) before transmission; execute triage in one unified multimodal request.
- **Accessibility (WCAG AA/AAA):** Dual theme (Clean White Light Mode & Deep Dark Mode) with high-contrast ink tokens, minimum `48x48 dp` touch targets, `Semantics` labels on all controls, keyboard focusability on Web, and voice-first intake.
- **Security:** API keys injected via `--dart-define=GEMINI_API_KEY=...` (never committed to Git). Input sanitization and strict payload size limits before API calls.
- **Repository Compliance:** Single Git branch (`main`), public repository, total repository size strictly under **10 MB**.

---

## 7. Out of Scope (Hackathon Boundaries)
- User authentication, accounts, or cloud database sync.
- Direct automated calling/SMS dispatch to government servers without explicit user tap.
- Real-time crowdsourced live incident mapping with moderation queues.

---

## 8. Key Assumptions
- Primary deployment target for verified emergency helplines is **India** (National Emergency Response System `112` and national/state disaster & support helplines).
- Users have intermittent or active internet connectivity for Gemini multimodal analysis; offline fallback still surfaces verified emergency numbers.
- Voice recording on Web requires browser microphone permissions (HTTPS or `localhost`); if denied, users can still submit text/images or upload an audio file.
