# AuralVocal Studio — English UI/UX & Industrial DAW Design Specification

## 0. Agent Execution Directives (For Antigravity)
- **Framework**: 100% Programmatic UIKit (`UIViewController`, `UIView`, `NSLayoutConstraint`, `CAShapeLayer`, `CAGradientLayer`, `CADisplayLink`). **ZERO SwiftUI, ZERO Storyboards/XIBs**[cite: 1, 7].
- **Language Policy**: **100% English UI**. Strip and replace ALL Chinese characters in user-facing labels, buttons, alerts, navigation titles, tab items, and telemetry seed data.
- **Visual Aesthetic**: **Dark Hardware Synthesizer & DAW Rack System** (inspired by Teenage Engineering, FabFilter, and Moog Dark Series)[cite: 1]. Use subtle top-lit metallic bevels, glowing LED status dots, recessed oscilloscope wells, and strictly monospaced numerical readouts[cite: 1].

---

## 1. Global Design System & Tokens (`AvsDesignTheme.swift`)

Create a new file `AvsDesignTheme.swift` to centralize all colors, fonts, and reusable hardware-styled UIView factories.

### 1.1 Color Palette (Dark Studio Hardware Tokens)[cite: 1]
| Token Name | Hex | RGB | Usage |
| :--- | :--- | :--- | :--- |
| `studioVoidBg` | `#0B0D14` | `(11, 13, 20)` | Root `UIViewController.view` background[cite: 1] |
| `rackChassisSurface` | `#131722` | `(19, 23, 34)` | Primary rack card & module container background[cite: 1] |
| `oscilloscopeWellBg` | `#080A0F` | `(8, 10, 15)` | Recessed canvas background for 60FPS pitch & dB meters |
| `rackElevatedControl` | `#1C2230` | `(28, 34, 48)` | Interactive hardware buttons, keycaps, segmented controls |
| `bezelBorderStroke` | `#2A3142` | `(42, 49, 66)` | 1.0pt outer structural border for cards and buttons[cite: 1] |
| `bezelTopHighlight` | `#3A4359` | `(58, 67, 89)` | Top 1.0pt inner highlight for hardware 3D tactile depth |
| `auralCyan` | `#00F2FE` | `(0, 242, 254)` | Stage A (Ear Mode) accent, active target block, primary CTA[cite: 1] |
| `vocalCoral` | `#FF5E62` | `(255, 94, 98)` | Stage B (Vocal Mode) accent, 60FPS live vocal trace, mic active[cite: 1] |
| `pitchLockedEmerald` | `#00E676` | `(0, 230, 118)` | In-tune indicator (±35c), locked target blocks, passed nodes[cite: 1] |
| `amberWarning` | `#FFB300` | `(255, 179, 0)` | Pitch drifting warning, Ear-vs-Voice discrepancy alert |
| `crimsonError` | `#FF3B30` | `(255, 59, 48)` | Wrong ear answer, clipping/noise floor alert[cite: 1] |
| `textPrimary` | `#F5F7FA` | `(245, 247, 250)` | Primary headers, note names, active button titles |
| `textSecondary` | `#9BA3B5` | `(155, 163, 181)` | Subtitles, instructions, axis labels |
| `textMuted` | `#5C6478` | `(92, 100, 120)` | Disabled states, locked nodes, background grid labels |

### 1.2 Typography Hierarchy & Anti-Jitter Rules[cite: 1]
- **Hero Pitch Readout**: `UIFont.monospacedSystemFont(ofSize: 56, weight: .heavy)` (Onboarding live note `A2`, `E4`)[cite: 1, 4].
- **Screen Header**: `UIFont.systemFont(ofSize: 22, weight: .bold)` (Tracking: `-0.3pt`).
- **Rack Module Header**: `UIFont.monospacedSystemFont(ofSize: 11, weight: .bold)` (UPPERCASE, Tracking: `+1.2pt`, Color: `auralCyan`).
- **Body / Prompt Text**: `UIFont.systemFont(ofSize: 15, weight: .medium)` (Line spacing: `4pt`).
- **Hardware Key / Option Title**: `UIFont.systemFont(ofSize: 15, weight: .bold)` + Subtitle `UIFont.monospacedSystemFont(ofSize: 11, weight: .regular)`.
- **Real-Time Telemetry (Hz / Cents / dB / %)**: MUST use `UIFont.monospacedSystemFont(ofSize: 12, weight: .semibold)` to prevent horizontal layout jitter at 60FPS[cite: 1].

### 1.3 Reusable Hardware UI Components (Implement in `AvsDesignTheme.swift`)
1. **`AvsRackPanelView: UIView`**:
   - Corner radius: `14pt`, Background: `rackChassisSurface`, Border: `1pt bezelBorderStroke`.
   - Includes optional 4 corner screw micro-dots (`2x2pt` circles in `textMuted` at `8pt` inset) and a top status header bar.
2. **`AvsLedBadgeView: UIView`**:
   - Pill-shaped badge (`height: 24pt`, `cornerRadius: 12pt`) with a glowing `6x6pt` LED circle (`shadowColor = ledColor`, `shadowRadius = 4`, `shadowOpacity = 0.8`) and monospaced uppercase status text.
3. **`AvsHardwarePadButton: UIButton`**:
   - Tactile synthesizer pad style: `cornerRadius = 12pt`, `backgroundColor = rackElevatedControl`, `borderWidth = 1.2pt`.
   - Implements `isHighlighted` spring scale animation (`transform = CGAffineTransform(scaleX: 0.97, y: 0.97)` for `0.08s`) and `UIImpactFeedbackGenerator(style: .light)`.

---

## 2. Screen-by-Screen English UI & Layout Specification (All 8 Screens)

### Screen 1–3: `VocalRangeOnboardingVC.swift` (3-Step Acoustic Calibration)[cite: 2, 4]

#### Global Onboarding Layout Structure:
- **Top Bar (`height: 44pt`)**:
  - Left: `AvsLedBadgeView` showing step progress.
  - Right: Pill button `"Skip (Use Default)"` (`font: 12pt medium`, `textSecondary`, background `rackElevatedControl`, `cornerRadius: 14pt`).
- **Header Block (`top: 16pt` below Top Bar)**:
  - `titleLabel` (22pt bold, `textPrimary`)
  - `instructionLabel` (14pt regular, `textSecondary`, 2–3 lines)
- **Center Visualizer Well (`AvsRackPanelView`, `height: 250pt`)**:
  - **Step 1 (Ambient Check)**: Custom 24-segment horizontal LED dB Meter (`-60dB` to `0dB`) with a vertical threshold marker at `-40dB`[cite: 2]. Live readout: `"-48.2 dB · STUDIO QUIET ✓"`[cite: 2].
  - **Step 2 & 3 (Lowest / Highest Pitch Capture)**:
    - Circular/Arc Pitch Lock Gauge (`CAShapeLayer`) around the central `liveNoteDisplayLabel` (`"A2"`, `56pt heavy monospaced`)[cite: 2, 4].
    - Sub-readout: `"110.0 Hz  |  -3 cents  |  -18 dB"`[cite: 4].
    - Stability Hold Ring/Bar: `"HOLD STEADY FOR 1.5s (75%)"`[cite: 2].
- **Bottom Action Stack (`bottom: 20pt` from safeArea)**:
  - Secondary Button (`height: 46pt`): `"🔊 Play Reference Tone (C3)"`[cite: 2, 4].
  - Primary CTA Button (`height: 54pt`, `auralCyan` fill, black bold title)[cite: 4].

#### Exact English Copy for All 4 States in `VocalRangeOnboardingVC`:
| State | Step Badge | Title | Instruction | Live Readout Default | Primary CTA Button |
| :--- | :--- | :--- | :--- | :--- | :--- |
| `.ambientCheck` | `STEP 01 / 03 · AMBIENT CHECK` | `Room Noise & Mic Check` | `Please remain quiet for 2 seconds. We will calibrate your comfortable vocal range so every ear & singing drill fits your voice.` | `-48 dB` / `Noise Floor Optimal ✓` | `Environment Ready ->` |
| `.captureLowestPitch` | `STEP 02 / 03 · LOWEST PITCH` | `Calibrate Lowest Comfort Pitch` | `Sing a relaxed, natural low "Ah—" (Chest Voice). Hold the note steady for 1.5 seconds to auto-lock.` | `--` / `Listening for vocal input...` | `Lock Lowest Pitch Manually ->` |
| `.captureHighestPitch` | `STEP 03 / 03 · HIGHEST PITCH` | `Calibrate Highest Comfort Pitch` | `Without straining, sing a comfortable high "Ah—" (Mix/Head Voice) and hold steady to set your upper drill boundary.` | `--` / `Sing a comfortable high note...` | `Complete Vocal Modeling ->` |
| `.completedSummary` | `CALIBRATION COMPLETE` | `Personal Acoustic Profile Ready` | `Vocal Profile: {classify}\nAll 4 modules (Intervals, Chords, Melody, Notes) are now anchored to {low} — {high} ({span} semitones).` | `{low}–{high}` / `✓ Adaptive Range Protection Active` | `Enter AuralVocal Studio` |

*Note: Update `AcousticMath.vocalClassification(lowMidi:highMidi:)` in `PitchDetectorEngine.swift` to return pure English strings:*
- `<= 43`: `"Bass (\(low)-\(high))"`[cite: 3]
- `<= 47`: `"Baritone (\(low)-\(high))"`[cite: 3]
- `<= 52`: `"Tenor / Alto (\(low)-\(high))"`[cite: 3]
- `> 52`: `"Soprano / High Range (\(low)-\(high))"`[cite: 3]

---

### Screen 4: Tab 1 — `DailyStudioDashboardVC.swift` (Studio Dashboard)[cite: 2, 4]
- **Navigation Title**: `"AURALVOCAL STUDIO"`[cite: 2, 4]
- **Tab Bar Item**: Title `"Studio"`, Icon `waveform.path.ecg`[cite: 4]
- **Component 1: Top Acoustic Telemetry Plaque (`height: 68pt`, `AvsRackPanelView`)**:
  - Left Column:
    - Top tag: `"VOCAL RANGE: A2 – E4"` (`auralCyan`, 13pt monospaced bold)[cite: 2, 4]
    - Bottom metric: `"EAR-VOICE SYNC: 88.4% (+2.1%)  ·  STREAK: 12 DAYS"` (`textSecondary`, 11pt monospaced)[cite: 2]
  - Right Action: Compact hardware button `"Recalibrate"` (`cornerRadius: 8pt`, `rackElevatedControl`, 12pt bold)[cite: 2, 4].
- **Component 2: Daily Closed-Loop Routine Card (`AvsRackPanelView` with `auralCyan` 1pt border glow)**:
  - Section Badge: `"DAILY ROUTINE · 10-MIN CLOSED-LOOP WORKOUT"`[cite: 2, 4]
  - 3 Structured Step Rows (use custom row views with status pill icons instead of plain multiline text):
    - Row 1: `[✓ DONE]` `"01. Vocal Warm-Up: 5-Tone Siren (2 min)"`[cite: 2, 4]
    - Row 2: `[● ACTIVE]` `"02. Interval Construction: M3 & P5 Listen & Sing (4 min)"`[cite: 2, 4]
    - Row 3: `[○ NEXT]` `"03. Melodic Solfège: 4-Note Dictation & Echo (4 min)"`[cite: 2, 4]
  - Primary Button (`height: 46pt`): `"Continue Daily Session ->"`[cite: 2, 4]
- **Component 3: Dual-Mode Drill Modules (2x2 Hardware Rack Grid)**:
  - Section Header Label: `"CORE DUAL-MODE MODULES"`[cite: 2, 7]
  - Each card in the 2x2 grid displays:
    - Top-left index badge (`01`, `02`, `03`, `04`) + SF Symbol icon (`arrow.up.and.down.and.sparkles`, `pianokeys`, `music.quarternote.3`, `tuningfork`).
    - Module Title (`15pt bold`, `textPrimary`):
      1. `"INTERVALS"` — Subtitle: `"Identify Distance + Sing Root & Peak"` | Telemetry: `"Ear 91% · ±8c"`[cite: 1, 2]
      2. `"CHORDS"` — Subtitle: `"Identify Quality + Vocal Arpeggio"` | Telemetry: `"Ear 84% · ±14c"`[cite: 1, 2]
      3. `"MELODY"` — Subtitle: `"7-Key Dictation + Phrase Echo"` | Telemetry: `"Ear 79% · ±16c"`[cite: 1, 2]
      4. `"NOTES"` — Subtitle: `"Cello Drone + Scale Degree Lock"` | Telemetry: `"Ear 95% · ±6c"`[cite: 1, 2]

---

### Screen 5: Tab 2 — `ListenSingMatrixVC.swift` (Skill Matrix & Synth Modulator)[cite: 1, 2, 4]
- **Navigation Title**: `"LISTEN & SING MATRIX"`[cite: 2, 4]
- **Tab Bar Item**: Title `"Matrix"`, Icon `point.3.connected.trianglepath.dotted`[cite: 4]
- **Component 1: Top Synth & Acoustic Modulator Rack (`AvsRackPanelView`, `height: 84pt`)** (Was missing in old code, MUST add per `02` wireframe[cite: 2, 4]):
  - Row 1: `"TIMBRE:"` Segmented Pill (`"Warm EP"`, `"Acoustic Git"`, `"Synth Pad"`) — binds to `AvsSynthTimbre`[cite: 1, 2, 3].
  - Row 2: `"PLAYBACK: Melodic / Harmonic"` | `"CELLO DRONE: ON ●"` | `"RANGE: A2–E4"`[cite: 2].
- **Component 2: Module Selector Segmented Bar (`height: 38pt`)**:
  - Items: `["01. Intervals", "02. Chords", "03. Melody", "04. Notes"]`[cite: 2, 4]
- **Component 3: Progressive Skill Tree Nodes (`UIStackView` with vertical connector lines)**:
  - Node 01 (Passed, `pitchLockedEmerald` border): `"★ NODE 01 · PASSED — P4, P5 & Octave Core Frame"` / `"Ear Acc: 98%  |  Vocal Error: ±5c"`[cite: 2, 4]
  - Node 02 (Passed, `pitchLockedEmerald` border): `"★ NODE 02 · PASSED — Major & Minor 3rd Polarity"` / `"Ear Acc: 92%  |  Vocal Error: ±9c"`[cite: 2, 4]
  - Node 03 (Active Challenge, `auralCyan` border + glow): `"● NODE 03 · ACTIVE CHALLENGE — Tritone & Sus4 Tension"` / `"[ 🎯 Launch Closed-Loop Drill -> ]"`[cite: 2, 4]
  - Node 04 (Locked, `textMuted` dim style): `"🔒 NODE 04 · LOCKED — 6ths & 7ths Wide Leaps"` / `"Requires 85% Ear-Voice Sync on Node 03"`[cite: 2, 4]

---

### Screen 6A & 6B: Core Workbench — `AuralVocalSessionVC.swift` & `AvsAcousticCanvasViews.swift`[cite: 2, 4]

#### 1. Top Status & Stage Progression Bar:
- `stageBannerLabel` (`AvsLedBadgeView` style):
  - Stage A: `"STAGE A (01/02) · EAR RECOGNITION MODE"` (`auralCyan`)[cite: 4]
  - Stage B: `"STAGE B (02/02) · VOCAL REPRODUCTION ACTIVE ●"` (`vocalCoral`)[cite: 2, 4]
  - Stage C: `"CLOSED-LOOP COMPLETE · EAR & VOICE LOCKED ✓"` (`pitchLockedEmerald`)[cite: 4]
- `promptLabel` (`15pt semibold`, `textPrimary`):
  - **Intervals**: `"Step 1: Identify the interval by ear. Step 2: Sing Root -> Peak."`[cite: 4]
  - **Chords**: `"Step 1: Identify chord quality. Step 2: Sing 1 - 3 - 5 vocal arpeggio."`[cite: 4]
  - **Melody**: `"Step 1: Transcribe the 4-note phrase on the Solfège keys. Step 2: Sing phrase."`[cite: 4]
  - **Notes**: `"Step 1: Identify scale degree over Cello Drone. Step 2: Sing target pitch."`[cite: 4]

#### 2. `RealTimePitchCanvasView` (60FPS Recessed Oscilloscope Canvas, `height: 195pt`)[cite: 4]:
- Background: `oscilloscopeWellBg` (`#080A0F`) with subtle inner shadow.
- Left Axis (`width: 40pt`): Semi-transparent dark gutter showing target MIDI note labels (`C3`, `E3`, `G3`).
- Target Note Blocks:
  - **Pending**: Dark translucent block (`#2A3142` at 35% alpha) with dashed border.
  - **Active Target**: Glowing `auralCyan` block with corner brackets and label `"SING: E3"` inside.
  - **Locked/Completed**: Solid `pitchLockedEmerald` block with `"E3 ✓"` label[cite: 2, 4].
- Vocal Pitch Curve: Smooth `3.0pt` `vocalCoral` (`#FF5E62`) line with subtle glow (`shadowColor = vocalCoral`, `shadowRadius = 5`)[cite: 1, 4].

#### 3. `AvsCentsGaugeBarView` (Precision Strobe/Needle Cents Tuner, `height: 44pt`)[cite: 4]:
- Left Label: `"-50c FLAT"` | Center Label: `"0c IN TUNE"` (or `"+2c LOCKED ✓"` when active) | Right Label: `"+50c SHARP"`[cite: 2, 4].
- Center safe zone (`±35c`) highlighted with subtle `pitchLockedEmerald` band[cite: 1, 4].

#### 4. Dual Hardware Control Strip (`height: 42pt`):
- Left Button: `"🔊 Replay Target Audio"` (auto-mutes mic during playback to prevent speaker feedback)[cite: 2, 3, 4].
- Right Button: `"🎻 Cello Drone: OFF"` / `"🎻 Cello Drone: ON ●"`[cite: 4].

#### 5. Differentiated Bottom Interaction Panels:
- **Panel A (For Intervals, Chords, Notes — 2x2 Hardware Matrix)**:
  - **Intervals Options**:
    - `"Minor 3rd (m3)\n3 Semitones"` | `"Major 3rd (M3)\n4 Semitones"`[cite: 4]
    - `"Perfect 4th (P4)\n5 Semitones"` | `"Perfect 5th (P5)\n7 Semitones"`[cite: 4]
  - **Chords Options**:
    - `"Major Triad\nRoot - 3 - 5"` | `"Minor Triad\nRoot - b3 - 5"`[cite: 4]
    - `"Diminished Triad\nRoot - b3 - b5"` | `"Augmented Triad\nRoot - 3 - #5"`[cite: 4]
  - **Notes Options**:
    - `"1 Do (Tonic)\nRoot Anchor"` | `"3 Mi (Mediant)\nMajor 3rd"`[cite: 4]
    - `"5 Sol (Dominant)\nPerfect 5th"` | `"6 La (Submediant)\nMajor 6th"`[cite: 4]
- **Panel B (Exclusively for Melody — 4-Slot Dictation Display + 7 Solfège Piano Keys)**[cite: 2, 4]:
  - Top Slot Bar (`height: 38pt`): `"MELODY SLOTS:  [ 1 Do ✓ ]  →  [ 3 Mi ✓ ]  →  [ ? ]  →  [ ? ]"`[cite: 2, 4]
  - 7 Interactive Keycaps (`1\nDo`, `2\nRe`, `3\nMi`, `4\nFa`, `5\nSol`, `6\nLa`, `7\nTi`) styled like vertical synthesizer keys with bottom cyan accent strips[cite: 2, 4].

---

### Screen 7: Tab 3 — `VocalPitchSandboxVC.swift` (Vocal Gym & Pitch Sandbox)[cite: 2, 4]
- **Navigation Title**: `"VOCAL GYM SANDBOX"`[cite: 4]
- **Tab Bar Item**: Title `"Vocal Gym"`, Icon `mic.badge.plus`[cite: 4]
- **Top Pattern & Transpose Rack (`AvsRackPanelView`)**:
  - Pattern Selector (`UISegmentedControl` — newly added per `02` wireframe[cite: 2]):
    - `["5-Tone Scale", "Octave Arpeggio", "Sustain Hold"]`
    - *5-Tone Scale offsets*: `[0, 2, 4, 5, 7, 5, 4, 2, 0]` (`1-2-3-4-5-4-3-2-1`)[cite: 2, 4]
    - *Octave Arpeggio offsets*: `[0, 4, 7, 12, 7, 4, 0]` (`1-3-5-8-5-3-1`)[cite: 6, 7]
    - *Sustain Hold offsets*: `[0, 0, 0, 0]` (Long-tone breath & vibrato stability)[cite: 2, 7]
  - Semitone Transpose Bar:
    - Left Button: `"◀ Semitone (b)"` | Center Readout: `"KEY CENTER: C3"` | Right Button: `"Semitone (#) ▶"`[cite: 2, 4]
- **Center Canvas & Cents Gauge**: Same `RealTimePitchCanvasView` (`height: 215pt`) + `AvsCentsGaugeBarView` (`height: 44pt`)[cite: 4].
- **Live Telemetry Readout**: `"LIVE F0: 164.8 Hz (E3)  |  LEVEL: -18.4 dB  |  STABILITY: 94%"`[cite: 2, 4]
- **Bottom Action Buttons**:
  - Secondary (`height: 46pt`): `"🎹 Play Piano Guide Track"`[cite: 2, 4]
  - Primary (`height: 52pt`): `"🎙️ Start Live Vocal Pitch Monitor"` (Toggles to `"⏹ Stop Microphone Capture"`)[cite: 2, 4]

---

### Screen 8: Tab 4 — `AcousticProfileAnalyticsVC.swift` & `AvsAcousticPersistenceStore.swift`[cite: 2, 3, 4]
- **Navigation Title**: `"ACOUSTIC PROFILE"`[cite: 4]
- **Tab Bar Item**: Title `"Analytics"`, Icon `chart.bar.xaxis`[cite: 4]
- **Component 1: Dual KPI Summary Cards (2 Horizontal `AvsRackPanelView` cards, `height: 82pt`)** (Missing in old code, MUST add per `02` wireframe[cite: 2, 4]):
  - Left Card: Title `"EAR RECOGNITION"`, Big Value `"91.4%"` (`auralCyan`, 26pt heavy monospaced).
  - Right Card: Title `"VOCAL 1ST-TRY HIT"`, Big Value `"78.2%"` (`vocalCoral`, 26pt heavy monospaced).
- **Component 2: Ear vs. Voice Discrepancy Matrix (`UIStackView` of structured rack rows)**:
  - Section Header: `"EAR VS. VOICE DISCREPANCY MATRIX"`[cite: 2, 4]
  - Update default seed records in `AvsAcousticPersistenceStore.swift` to pure English:
    1. `"Major 3rd (M3)"` — `"Ear: 95%  |  Vocal: 88% (±6c)  ·  ✓ BALANCED"` (`pitchLockedEmerald`)[cite: 2, 3, 4]
    2. `"Perfect 4th (P4)"` — `"Ear: 92%  |  Vocal: 61% (±18c)  ·  ⚠ SINGING DRIFT"` (`amberWarning`)[cite: 2, 3, 4]
    3. `"Perfect 5th (P5)"` — `"Ear: 96%  |  Vocal: 91% (±5c)  ·  ✓ BALANCED"` (`pitchLockedEmerald`)[cite: 2, 3, 4]
    4. `"Minor Triad (m)"` — `"Ear: 87%  |  Vocal: 66% (±14c)  ·  ⚠ 3RD FLAT"` (`amberWarning`)[cite: 2, 3, 4]
    5. `"Diminished Triad"` — `"Ear: 83%  |  Vocal: 58% (±22c)  ·  🚨 NEEDS DRILL"` (`crimsonError`)[cite: 2, 3, 4]
  - Include a dual horizontal mini progress bar in each row (`earAccuracy` in cyan vs `vocalAccuracy` in coral) for instant visual comparison.
- **Component 3: Bottom Remediation CTA (`height: 52pt`)**:
  - Title: `"🎯 Launch 5-Min Weakness Remediation Drill ->"`[cite: 2, 4]