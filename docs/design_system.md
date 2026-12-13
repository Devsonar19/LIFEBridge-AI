---
name: "LIFEBridge AI"
description: "Minimalist, high-trust glassmorphism emergency-response design system with Clean White light mode, Deep Dark mode, and bilingual English/Hindi typography."
---

## Overview

LIFEBridge AI is a minimalist, high-trust emergency-response and crisis-triage interface. Built for high-stress situations on both mobile phones and desktop browsers, it pairs calm, airy **Glassmorphism** with crisp **Minimalism**: generous whitespace, translucent frosted surfaces over subtle ambient radial glows, thin line iconography, and unmistakable semantic color signals that separate critical life-safety actions from calm AI-assisted guidance.

The system defaults to **Clean White (Light Mode)** for outdoor daytime legibility during emergencies, while offering an instant **Deep Dark Mode** toggle for low-light or nighttime power-outage scenarios.

## Colors

The palette anchors on high-contrast neutral slates for calm readability, paired with four strict semantic accents that carry meaning only—never decoration:

- **Primary Action Blue:** `#2563EB` in Clean White mode and `#38BDF8` in Deep Dark mode for primary analysis and interactive controls.
- **Critical SOS Red (`#EF4444`):** Reserved exclusively for life-safety SOS banners, 112 emergency calls, and critical severity pills.
- **High Urgency Amber (`#F97316`):** Marks immediate hazards, caution alerts, and "Avoid" safety instructions.
- **Verified Helpline Emerald (`#10B981`):** Confirms officially verified emergency helplines (112, 1070) and completed safety steps.

```yaml
colors:
  critical: "#EF4444"
  critical-deep: "#B91A24"
  on-critical-deep: "#FFFFFF"
  critical-container: "#FFEDEB"
  on-critical-container: "#68000A"
  urgency: "#F97316"
  urgency-container: "#FFEDE6"
  on-urgency-container: "#552100"
  verified: "#10B981"
  verified-deep: "#006C49"
  on-verified-deep: "#FFFFFF"
  verified-container: "#BEFFDB"
  on-verified-container: "#002113"
  light:
    primary: "#2563EB"
    on-primary: "#FFFFFF"
    primary-container: "#EEF0FF"
    on-primary-container: "#002A78"
    surface: "#F8FAFC"
    surface-glass: "#FFFFFF"
    on-surface: "#0F172A"
    on-surface-muted: "#64748B"
    outline: "#CBD5E1"
  dark:
    primary: "#38BDF8"
    on-primary: "#090D12"
    primary-container: "#00354A"
    on-primary-container: "#C4E7FF"
    surface: "#090D12"
    surface-glass: "#141B24"
    on-surface: "#F8FAFC"
    on-surface-muted: "#94A3B8"
    outline: "#334155"
```

## Typography

An ultra-clean geometric sans-serif (**Inter**) handles all English UI, triage headings, and tabular coordinates/helpline numbers, paired with **Noto Sans Devanagari** for crisp bilingual Hindi (`EN / हिं`) support. All numeric figures, timestamps, and emergency numbers use `tabular-nums`.

```yaml
typography:
  display-lg:
    fontFamily: "Inter"
    fontSize: 36px
    fontWeight: 700
    lineHeight: 44px
    letterSpacing: -0.75px
  display-lg-mobile:
    fontFamily: "Inter"
    fontSize: 28px
    fontWeight: 700
    lineHeight: 34px
    letterSpacing: -0.5px
  headline-lg:
    fontFamily: "Inter"
    fontSize: 24px
    fontWeight: 600
    lineHeight: 32px
    letterSpacing: -0.4px
  headline-md:
    fontFamily: "Inter"
    fontSize: 18px
    fontWeight: 600
    lineHeight: 26px
    letterSpacing: -0.2px
  title-md:
    fontFamily: "Inter"
    fontSize: 16px
    fontWeight: 600
    lineHeight: 24px
    letterSpacing: -0.1px
  body-md:
    fontFamily: "Inter"
    fontSize: 15px
    fontWeight: 400
    lineHeight: 24px
    letterSpacing: 0px
  body-sm:
    fontFamily: "Inter"
    fontSize: 13px
    fontWeight: 400
    lineHeight: 20px
    letterSpacing: 0px
  label-lg:
    fontFamily: "Inter"
    fontSize: 14px
    fontWeight: 600
    lineHeight: 20px
    letterSpacing: 0px
  label-sm:
    fontFamily: "Inter"
    fontSize: 12px
    fontWeight: 600
    lineHeight: 16px
    letterSpacing: 0.2px
  devanagari-md:
    fontFamily: "Noto Sans Devanagari"
    fontSize: 15px
    fontWeight: 500
    lineHeight: 24px
    letterSpacing: 0px
```

## Layout & Spacing

Mobile-first single-column flow (`390px` viewport) that scales smoothly to a centered, breathable responsive web layout (`max-w-5xl` on desktop `1280px`) with a two-column triage grid on larger viewports. All interactive controls and touch targets enforce a **minimum 48px height/hit area** (`min-h-12`) for stress-tested accessibility.

```yaml
spacing:
  gutter-xs: 4px
  gutter-sm: 8px
  gutter-md: 16px
  gutter-lg: 24px
  gutter-xl: 32px
  section: 40px
  page-margin: 20px
```

## Elevation & Depth

Depth is achieved through **layered frosted glassmorphism** rather than heavy opaque borders:

- **Clean White (Light Mode):** Translucent white glass cards (`bg-light-surface-glass/75 backdrop-blur-xl`) over a subtle soft-blue/cool-gray ambient radial mesh glow (`#F8FAFC` base). Framed by a 1px crisp translucent slate border (`border border-light-on-surface/10`) and a multi-layered floating shadow (tight contact shadow `0 2px 6px rgba(15, 23, 42, 0.04)` + wide diffused ambient shadow `0 18px 40px -12px rgba(15, 23, 42, 0.08)`).
- **Deep Dark Mode:** Obsidian `#090D12` canvas with dark frosted glass (`bg-dark-surface-glass/70 backdrop-blur-xl`), a subtle 1px luminous top-edge glass highlight (`border border-white/10 shadow-[inset_0_1px_0_rgba(255,255,255,0.12),0_20px_44px_-12px_rgba(0,0,0,0.65)]`).
- **SOS Banner Glow:** The pinned Call 112 banner uses translucent crimson glass with a soft red ambient drop shadow (`shadow-[0_12px_28px_-6px_rgba(239,68,68,0.28)]`).

## Shapes

Generous, calm geometry built on **20px rounded glass cards** (`rounded-xl`), **12px–14px inner controls** (`rounded-lg`), and **full-pill status badges and toggles** (`rounded-full`).

```yaml
rounded:
  sm: 8px
  DEFAULT: 12px
  md: 14px
  lg: 16px
  xl: 20px
  full: 9999px
```

## Motion & Micro-interaction

Fast, reassuring, and zero-distraction. Button presses and theme/language toggles respond immediately (`120ms`), while glass cards settle smoothly (`220ms`). No decorative looping animations; only an optional subtle SOS status indicator where critical life-safety urgency applies.

```yaml
motion:
  state-change:
    duration: 120ms
    delay: 0ms
    timingFunction: ease-out
  surface-enter:
    duration: 220ms
    delay: 0ms
    timingFunction: cubic-bezier(0.2, 0, 0, 1)
  surface-exit:
    duration: 150ms
    delay: 0ms
    timingFunction: cubic-bezier(0.3, 0, 1, 1)
```

## Voice & Content Strategy

- **Tone of voice:** Calm, direct, authoritative, and empathetic. Never alarmist, never verbose.
- **Capitalisation:** Sentence case for instructions and summaries; Title Case for screen titles, action buttons, and helpline names.
- **Button and action labels:** Clear verb-first actions (`Analyze Crisis`, `Call 112 Now`, `Share Situation Report`, `Attach GPS`).
- **Bilingual parity:** Seamless switching between English (`EN`) and Hindi (`हिं`) with clear, natural crisis terminology.

## Components

Component implementations live as individual HTML sticker sheet files in
`components/`. Each file contains the canonical, styled HTML components with
`<!-- COMPONENT: name -->` comment markers. Read each file before use.

- **Badge** → `@components/badge.html` — `badge-numeric`, `badge-dot`
- **Button** → `@components/button.html` — `button-primary`, `button-icon`, `button-with-icon`
- **Card** → `@components/card.html` — `card-elevated`, `card-action`, `card-interactive`, `card-interactive-2`
- **Input Field** → `@components/input-field.html` — `input-field-text`, `input-field-icon`
