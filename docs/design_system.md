# Design System & UI Specification — LIFEBridge AI

## 1. Visual Direction
- **Aesthetic:** Minimalist **Glassmorphism** with **Clean White (Light)** and **Deep Dark** dual themes.
- **Design Philosophy:** Calm clarity under crisis. Frosted glass surfaces with multi-layered elevation shadows create clear visual hierarchy, while high-contrast typography and disciplined semantic color accents ensure critical actions (`Call 112`, `Do Immediately`, `Verified Helpline`) stand out within 2 seconds.
- **Responsive Targets:** Mobile-first (`360px–480px`) scaling smoothly into centered max-width (`760px` intake / `960px` dashboard) layouts on tablet and desktop web.

---

## 2. Dual-Theme Color Tokens

### 2.1 Clean White (Light Mode — Default)
| Token | Value | Usage |
|---|---|---|
| `canvas` | `#F8FAFC` | Base background behind ambient radial mesh |
| `ambientGlow1` | `rgba(56, 189, 248, 0.14)` | Subtle top-left sky radial orb |
| `ambientGlow2` | `rgba(99, 102, 241, 0.08)` | Subtle bottom-right soft indigo orb |
| `glassFill` | `rgba(255, 255, 255, 0.72)` | Primary frosted glass card fill |
| `glassFillElevated` | `rgba(255, 255, 255, 0.86)` | Inputs, sticky bars, active pills |
| `glassBorder` | `rgba(15, 23, 42, 0.08)` | 1px crisp outer card border |
| `glassHighlight` | `rgba(255, 255, 255, 0.90)` | Subtle inner top-edge sheen |
| `textPrimary` | `#0F172A` | Headlines, body text (WCAG AAA) |
| `textSecondary` | `#475569` | Metadata, subtitles, timestamps |
| `textMuted` | `#64748B` | Disclaimers, placeholders |
| `primaryAccent` | `#2563EB` | Primary CTA ("Analyze Crisis"), active toggles |

### 2.2 Deep Dark Mode
| Token | Value | Usage |
|---|---|---|
| `canvas` | `#090D12` | Deep obsidian background |
| `ambientGlow1` | `rgba(56, 189, 248, 0.12)` | Subtle top-left cyan ambient orb |
| `ambientGlow2` | `rgba(239, 68, 68, 0.07)` | Subtle warm ambient balance orb |
| `glassFill` | `rgba(20, 27, 36, 0.68)` | Primary dark frosted glass card fill |
| `glassFillElevated` | `rgba(30, 41, 59, 0.78)` | Inputs, sticky bars, active pills |
| `glassBorder` | `rgba(255, 255, 255, 0.12)` | 1px luminous hairline glass border |
| `glassHighlight` | `rgba(255, 255, 255, 0.16)` | Subtle top specular edge |
| `textPrimary` | `#F8FAFC` | Headlines, body text (WCAG AAA) |
| `textSecondary` | `#CBD5E1` | Metadata, subtitles |
| `textMuted` | `#94A3B8` | Disclaimers, placeholders |
| `primaryAccent` | `#38BDF8` | Primary CTA, active focus rings |

### 2.3 Semantic Urgency & Safety Tokens (Both Themes)
| Role | Hex | Light Tint Fill | Dark Tint Fill |
|---|---|---|---|
| **CRITICAL / SOS** | `#EF4444` | `rgba(239, 68, 68, 0.12)` | `rgba(239, 68, 68, 0.20)` |
| **HIGH URGENCY** | `#F97316` | `rgba(249, 115, 22, 0.12)` | `rgba(249, 115, 22, 0.20)` |
| **MODERATE** | `#CA8A04` / `#EAB308` | `rgba(234, 179, 8, 0.14)` | `rgba(234, 179, 8, 0.20)` |
| **LOW / VERIFIED** | `#059669` / `#10B981` | `rgba(16, 185, 129, 0.12)` | `rgba(16, 185, 129, 0.20)` |

---

## 3. Glassmorphism & Detailed Shadow Recipes

### 3.1 Standard Frosted Glass Card (`GlassCard`)
- **Border Radius:** `20px` (`BorderRadius.circular(20)`)
- **Blur Filter:** `ImageFilter.blur(sigmaX: 18, sigmaY: 18)`
- **Border:** `1.0px solid glassBorder`
- **Multi-Layered Shadow (Light Mode):**
  1. Tight Contact Shadow: `BoxShadow(color: Color(0x0F0F172A), blurRadius: 4, offset: Offset(0, 2))`
  2. Mid Elevation Shadow: `BoxShadow(color: Color(0x120F172A), blurRadius: 16, spreadRadius: -2, offset: Offset(0, 8))`
  3. Wide Ambient Diffusion: `BoxShadow(color: Color(0x0D1E293B), blurRadius: 36, spreadRadius: -4, offset: Offset(0, 20))`
- **Multi-Layered Shadow (Dark Mode):**
  1. Tight Contact Shadow: `BoxShadow(color: Color(0x66000000), blurRadius: 6, offset: Offset(0, 2))`
  2. Deep Ambient Shadow: `BoxShadow(color: Color(0x80000000), blurRadius: 28, spreadRadius: -4, offset: Offset(0, 14))`

### 3.2 Primary CTA Button Shadow
- Accent Glow Shadow: `BoxShadow(color: primaryAccent.withValues(alpha: 0.32), blurRadius: 20, spreadRadius: -2, offset: Offset(0, 10))`

---

## 4. Typography (`google_fonts`)
- **Display & UI Font:** `Plus Jakarta Sans` (headings, pills, buttons) + `Inter` (body, forms, reports).
- **Hindi Script Pairing:** `Noto Sans Devanagari` applied seamlessly when locale is `hi` or Devanagari characters are displayed.
- **Scale:**
  - `Display / Screen Title`: `24px`, SemiBold (`w600`), letter-spacing `-0.4`
  - `Card Header`: `16px`, SemiBold (`w600`), letter-spacing `-0.2`
  - `Body Primary`: `15px`, Regular (`w400`), line-height `1.5`
  - `Body Compact / List`: `14px`, Regular (`w400`), line-height `1.45`
  - `Badge / Pill`: `12px`, Bold (`w700`), letter-spacing `+0.6`, UPPERCASE
  - `Caption / Disclaimer`: `12px`, Medium (`w500`)

---

## 5. Layout & Screen Blueprints

### Screen 1: Crisis Intake (Home)
1. **Top Glass Header Bar:** Left: `LIFEBridge AI` minimalist logo mark + wordmark. Right: `EN / हिं` glass segmented pill, Light/Dark icon toggle (`LucideIcons.sun` / `LucideIcons.moon`), History icon button (`LucideIcons.history`).
2. **Hero Glass Input Card:**
   - Multiline borderless-style input field (*"Describe the emergency in English, Hindi, or Hinglish..."*).
   - Attachment preview strip (shows compressed photo thumbnail, voice note duration pill, or GPS coordinate pill with dismiss `×` buttons).
   - 3 tactile glass icon buttons (`minHeight: 48px`): **Photo** (`camera`), **Voice** (`mic`), **GPS** (`mapPin`).
   - Full-width Primary CTA: **Analyze Crisis** with colored drop shadow.
3. **Demo Scenario Strip ("Try a Live Scenario"):**
   - 3 horizontal glass mini-cards with icon, title, and language/modality tag:
     1. *Flooded School Street* (Photo + Hindi/EN)
     2. *Highway Road Accident* (Photo + EN)
     3. *Missing Child Alert* (Photo + Hinglish)
4. **Bottom Safety Notice:** Quiet muted line: *"AI assists triage. In life-threatening emergencies, call 112 immediately."*

### Screen 2: Triage & Action Dashboard
1. **Pinned Critical SOS Banner (Conditional — `CRITICAL` only):** Translucent crimson glass bar (`#EF4444`) with subtle red glow shadow: **Call 112 — National Emergency** (`minHeight: 52px`).
2. **Incident Summary Card:**
   - Top row: Glowing `UrgencyBadge` (`CRITICAL` / `HIGH` / `MODERATE` / `LOW`) + Category glass pill.
   - Incident headline + clean user-reported summary.
   - Extracted entity chips: Location, People Affected, Primary Hazards.
   - Subtle info pill: *"AI-Assisted Triage — Verify with Authorities"*.
3. **AI Visual Findings Card (Shown when image uploaded):**
   - Thumbnail of uploaded photo alongside bulleted AI visual detections, labeled *"Detected from image (Unverified)"*.
4. **Immediate Action Plan Card:**
   - Interactive checkable list split into **Do Immediately** (emerald check icons) and **Avoid** (amber/red warning icons).
5. **"What's Missing?" Clarifier Bar (Shown if `missing_info_prompts` non-empty):**
   - Horizontal glass chips; tapping opens a compact inline text input + **Update Analysis** button.
6. **Verified Emergency Resources Card:**
   - Clean list tiles for each matched official helpline showing Service Name, large bold number, emerald **`Verified`** pill, one-tap **Call** button, and **Nearby on Maps** chips.
7. **Floating Bottom Glass Bar:** Full-width **Generate Shareable SitRep** button + secondary **New Report** icon button.

### Screen 3: Smart SitRep Modal Sheet & History Drawer
- **SitRep Bottom Sheet / Dialog:** Clean monospace-accented structured preview card with **Copy for WhatsApp / SMS** (shows confirmation toast) and **Export PDF** buttons.
- **History Drawer:** Clean frosted side panel listing past incidents by urgency color dot, headline, and relative timestamp.

---

## 6. Motion & Micro-Interactions (`flutter_animate`)
- Staggered `fadeIn(220ms) + slideY(begin: 0.06)` entrance for Dashboard cards.
- Gentle shimmer skeleton inside `GlassCard` placeholders while Gemini analyzes input.
- Subtle pulse ring on active voice recording button and `CRITICAL` SOS call icon.
- Respect `MediaQuery.disableAnimationsOf(context)` for reduced-motion accessibility.
