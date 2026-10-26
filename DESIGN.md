---
name: AuralVocalStudio
description: Obsidian Deep Space Acoustic Workstation Design System
colors:
  obsidian-void: "#08090C"
  obsidian-surface: "#111318"
  obsidian-elevated: "#1A1D24"
  obsidian-pressed: "#242834"
  border-inner-glow: "rgba(255, 255, 255, 0.08)"
  border-phosphor-glow: "rgba(0, 245, 212, 0.16)"
  aural-phosphor: "#00F5D4"
  vocal-warmth: "#FF5E6C"
  pitch-lock-emerald: "#00E575"
  amber-warning: "#FFB020"
  crimson-alert: "#FF3B30"
  text-primary: "#F5F6F8"
  text-secondary: "#949AA8"
  text-tertiary: "#565C6A"
typography:
  display:
    fontFamily: "SF Pro Display, -apple-system, system-ui"
    fontSize: "28px"
    fontWeight: 800
    lineHeight: 1.2
    letterSpacing: "-0.02em"
  title-1:
    fontFamily: "SF Pro Display, -apple-system, system-ui"
    fontSize: "22px"
    fontWeight: 700
    lineHeight: 1.25
    letterSpacing: "-0.015em"
  headline:
    fontFamily: "SF Pro Text, -apple-system, system-ui"
    fontSize: "17px"
    fontWeight: 600
    lineHeight: 1.3
    letterSpacing: "-0.01em"
  body:
    fontFamily: "SF Pro Text, -apple-system, system-ui"
    fontSize: "15px"
    fontWeight: 400
    lineHeight: 1.4
    letterSpacing: "0em"
  telemetry-mono:
    fontFamily: "SF Mono, Menlo, monospace"
    fontSize: "13px"
    fontWeight: 600
    lineHeight: 1.2
    letterSpacing: "0.02em"
  pitch-hero-mono:
    fontFamily: "SF Mono, Menlo, monospace"
    fontSize: "52px"
    fontWeight: 800
    lineHeight: 1.0
    letterSpacing: "-0.03em"
rounded:
  sm: "8px"
  md: "14px"
  lg: "18px"
  pill: "9999px"
spacing:
  xs: "6px"
  sm: "10px"
  md: "16px"
  lg: "24px"
  xl: "32px"
components:
  button-primary:
    backgroundColor: "{colors.aural-phosphor}"
    textColor: "{colors.obsidian-void}"
    rounded: "{rounded.md}"
    height: "54px"
    padding: "0 24px"
  button-tactile-pad:
    backgroundColor: "{colors.obsidian-elevated}"
    textColor: "{colors.text-primary}"
    rounded: "{rounded.md}"
    height: "50px"
    padding: "0 16px"
  button-tactile-pad-active:
    backgroundColor: "{colors.obsidian-pressed}"
    textColor: "{colors.text-primary}"
    rounded: "{rounded.md}"
    height: "50px"
    padding: "0 16px"
  card-obsidian-frosted:
    backgroundColor: "{colors.obsidian-surface}"
    textColor: "{colors.text-primary}"
    rounded: "{rounded.lg}"
    padding: "16px"
---

# AuralVocal Studio Design System

## Overview
AuralVocal Studio (AVS) is an acoustic workstation integrating ear training and vocal motor reproduction into a unified physiological closed loop (`Listen` → `Internalize (Audiate)` → `Sing`). 

This design system replaces flat, harsh retro-skeuomorphism with the **Obsidian Deep Space OLED** visual world:
- Multi-tier OLED depth layered over native iOS ultra-thin material (`UIBlurEffect(style: .systemUltraThinMaterialDark)`).
- Subdued 0.5pt inner glow rim hairlines.
- Muscular SF Pro display hierarchy paired with surgical SF Mono telemetry.
- Restrained dual-color signal system: **Aural Phosphor** (`#00F5D4`) for listening/auditory perception and **Vocal Warmth** (`#FF5E6C`) for physical singing reproduction.
- Native big-touch ergonomics with minimum 50pt touch targets and physical spring haptics (`UIImpactFeedbackGenerator`).

---

## Colors

### Obsidian OLED Canvas Hierarchy
The interface abandons dead `#000000` pitch black in favor of deep, refined obsidian strata that preserve OLED battery efficiency while establishing sculptural depth:

| Level | Token | Hex | Role & Application |
| :--- | :--- | :--- | :--- |
| **L0 (Root)** | `obsidianVoid` | `#08090C` | Global canvas background across all view controllers |
| **L1 (Cards/Panels)** | `obsidianSurface` | `#111318` | Floating frosted cards, blurred headers, instrument racks |
| **L2 (Controls)** | `obsidianElevated` | `#1A1D24` | 50pt tactile buttons, launcher pads, segmented selectors |
| **L3 (Pressed/Active)** | `obsidianPressed` | `#242834` | Depressed tactile button state, active keyboard tiles |

### Luminous Signal Accents
Harsh multi-color neon clutter is eliminated. The application commits to a strict two-pole acoustic signal system plus two universal status indicators:

- **Aural Phosphor (`#00F5D4`)**: The auditory pole. Governs reference pitch generation, cello drone resonance, interval ear-mode cues, and perception accuracy indicators. Glow effect uses soft Gaussian bloom (`radius: 8..12`, `opacity: 0.25..0.35`).
- **Vocal Warmth (`#FF5E6C`)**: The vocal motor pole. Governs real-time microphone capture, 60FPS vocal fundamental frequency trace, singing prompt states, and vocal motor accuracy indicators.
- **Pitch Lock Emerald (`#00E575`)**: Acoustic target lock. Illuminates when the user's vocal pitch matches the target within the calibrated tolerance ($\pm 35$ cents or strict $\pm 15$ cents).
- **Amber Warning (`#FFB020`)**: Ambient acoustic noise warning or pitch approaching boundary.
- **Crimson Alert (`#FF3B30`)**: Severe pitch discrepancy or audio engine clipping.

### Semantic Typography Colors
- **Primary Label (`textPrimary`, `#F5F6F8`)**: Optic high-contrast white with subtle cool balance, meeting WCAG AAA (contrast ratio > 15:1 against Obsidian Void).
- **Secondary Label (`textSecondary`, `#949AA8`)**: Desaturated atmospheric silver for subtitles, descriptive guidance, and inactive states (contrast ratio > 6:1).
- **Tertiary / Muted (`textTertiary`, `#565C6A`)**: Steely graphite for unselected tab glyphs, inactive grid boundaries, and decorative division strokes.

---

## Typography

The typographic system pairs the humanist power of Apple's **SF Pro** for structural narrative with surgical **SF Mono** for acoustic telemetry:

### SF Pro Scale (Structure & Direction)
- **Display Large**: 28pt / Heavy / Tracking `-0.02em` — Module entrance headers and calibration screens.
- **Title 1**: 22pt / Bold / Tracking `-0.015em` — Screen navigation titles and major section anchors.
- **Headline**: 17pt / Semibold / Tracking `-0.01em` — Card titles, primary action buttons, dialog prompts.
- **Body**: 15pt / Regular / Tracking `0.0em` — Pedagogical instructions and clinical explanations.
- **Subheadline**: 13pt / Medium / Tracking `0.0em` — Step titles, secondary metadata rows.
- **Footnote / Caption**: 11pt / Regular / Tracking `0.01em` — Physiological range constraints and legal disclaimers.

### SF Mono Scale (Acoustic Instrumentation)
- **Hero Pitch**: 52pt / Heavy / Tracking `-0.03em` — Real-time detected pitch symbol (e.g. `C4`, `F#3`).
- **Telemetry Medium**: 13pt / Semibold / Tracking `0.02em` — Cents deviation (`+12c`), frequency (`440.0 Hz`), timer (`02:45`).
- **Telemetry Micro**: 11pt / Bold / Tracking `0.04em` — Status tags, module index tags (`01`, `02`), scale degrees (`1 Do`, `5 Sol`).

---

## Layout

### Grid & Spacing Rhythm
- **Base Grid**: 4pt / 8pt rhythmic increments.
- **Screen Padding**: 16pt lateral margin for compact devices, 20pt on standard iPhone Pro viewports.
- **Section Rhythm**: 24pt vertical breathing separation between functional instrument racks.
- **Safe Area Insets**: Strict conformance to iOS safe-area layout guides; zero interactive content obscured by the Dynamic Island or Home Indicator bar.

### Ergonomics & Touch Target Floor
- **Universal Height Floor**: Every interactive touch target has a minimum height of **50pt** (exceeding standard 44pt HIG minimum).
- **Primary Action Height**: Primary workout CTAs (`Continue Daily Session`, `Lock In Pitch`, `Start Ear Mode`) have a fixed height of **54pt** for effortless one-handed thumb interaction while holding an acoustic posture.
- **Separation**: Minimum 10pt gutter between adjacent interactive touch targets to prevent accidental triggers during vocal exercises.

---

## Elevation & Depth

Visual depth is achieved through physical material simulation and soft lighting rather than harsh drop shadows or flat cartoon borders:

### Material Stack
1. **Base Layer**: Obsidian Void Canvas (`#08090C`).
2. **Frosted Plaque (L1)**: `UIVisualEffectView(effect: UIBlurEffect(style: .systemUltraThinMaterialDark))` with an overlay tint of `#111318` at 70% opacity.
3. **0.5pt Inner Glow Rim**: A subtle inner stroke `layer.borderColor = UIColor.white.withAlphaComponent(0.08).cgColor` and `layer.borderWidth = 0.5`.
4. **Tactile Elevation (L2)**: Raised control surfaces have a 0.5pt top highlight hairline (`UIColor.white.withAlphaComponent(0.12)`) and a subtle ambient shadow (`color: black, alpha: 0.35, radius: 4, y: 2`).

---

## Shapes

- **Instrument Rack Cards**: 16pt continuous curvature (`cornerCurve = .continuous`).
- **Tactile Buttons & Launcher Pads**: 14pt continuous curvature.
- **Status Badges & Chips**: 25pt full-pill capsular shape.
- **Oscilloscope Well & Pitch Canvas**: 16pt continuous curvature with clipped contents.

---

## Components

### 1. AvsObsidianCardView
A frosted glass container combining `UIBlurEffect(style: .systemUltraThinMaterialDark)` with a 0.5pt luminous inner rim. Replaces the old wooden/industrial screws with sleek, modern Apple-grade material aesthetics.

### 2. AvsTactilePadButton (Min-Height 50pt)
An ergonomic touch pad with tactile micro-depth:
- Resting: `#1A1D24` background, 0.5pt top bevel hairline, ambient drop shadow.
- Pressed / Highlighted: Spring scale down to `0.96` (damping: 0.65, initial velocity: 0.5), color shift to `#242834`, and instant `UIImpactFeedbackGenerator(style: .medium)` haptic tick.
- Target height: 50pt (launcher pads: 100pt height).

### 3. AvsCentsGaugeBarView
Precision cents deviation meter ($\pm 50$ cents):
- Track: `#1A1D24` recessed well with 4pt corner radius.
- In-Tune Window ($\pm 15$ to $\pm 35$ cents): Soft emerald glow zone.
- Needle: Smooth spring-animated indicator transitioning from Vocal Warmth (`#FF5E6C`) during adjustment to Pitch Lock Emerald (`#00E575`) when target is locked.

### 4. RealTimePitchCanvasView (60FPS Acoustic Waveform)
High-performance Core Animation canvas driven by `CADisplayLink`:
- Target Pitch Rails: Translucent Aural Phosphor goal zones with subtle animated shimmer.
- Vocal Pitch Trace: 60FPS fluid spline curve rendered in Vocal Warmth (`#FF5E6C`), featuring an illuminated leading particle and exponential history trail decay.
- Pitch Grid: Subdued 0.5pt grid lines at exact semitone frequencies with monospaced note labels (`C4`, `D4`, `E4`).

### 5. AvsObsidianTabBar
Root navigation bar with translucent ultra-thin frosted backing, a 0.5pt top separator rim, and glowing Aural Phosphor active tab indicators with `UISelectionFeedbackGenerator` haptics on switch.

---

## Do's and Don'ts

### Do's
- **DO** use `UIBlurEffect(style: .systemUltraThinMaterialDark)` for floating headers, navigation backgrounds, and modal cards.
- **DO** enforce minimum 50pt height for all interactive buttons.
- **DO** use SF Pro for titles and editorial copy, reserving SF Mono strictly for numeric telemetry, note symbols, and frequencies.
- **DO** fire appropriate haptic feedback (`UIImpactFeedbackGenerator` / `UINotificationFeedbackGenerator`) on all primary touch interactions.
- **DO** preserve high contrast (> 4.5:1) for all typography against dark obsidian backgrounds.

### Don'ts
- **DON'T** use flat `#000000` pitch black; use layered obsidian grays (`#08090C`, `#111318`, `#1A1D24`).
- **DON'T** use harsh skeuomorphic corner screws or unblurred retro industrial bezels.
- **DON'T** use multi-color neon clutter; restrict signal colors strictly to Aural Phosphor, Vocal Warmth, and Lock Emerald.
- **DON'T** use gradient text or colored card side borders.
- **DON'T** make touch targets smaller than 50pt in interactive workout workflows.
- **DON'T** use monospace font for ordinary button labels or general body text.
