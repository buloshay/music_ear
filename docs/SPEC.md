# Specification: AuralVocal Studio — Obsidian Deep Space Workstation

## Problem Statement

Musicians, singers, and ear-training students face a fundamental disconnect between auditory comprehension (hearing) and vocal motor reproduction (singing). Traditional mobile solutions segregate these two halves of the musical loop: generic ear-training apps provide passive multiple-choice quizzes, while standalone vocal tuner apps provide pitch meters without auditory context. This separation prevents students from developing "Audiation" — the cognitive ability to mentally hear, anticipate, and lock onto pitch before physical vocalization. 

Furthermore, earlier mobile implementations relied on flat skeuomorphic hardware visuals (unblurred metallic bezels, decorative corner screws) that caused visual clutter, and undersized touch controls that caused frequent mis-taps when vocalists practiced standing up or placed their iPhone on a music stand. Finally, mixed-language prototypes failed App Store review guidelines for US paid release and created terminological confusion between cognitive hearing and vocal motor performance.

## Solution

AuralVocal Studio (AVS) is a unified acoustic workstation combining perceptual ear training and physical vocal motor reproduction into a closed-loop pedagogical workflow: **Listen (Ear Recognition) → Internalize (Audiation Gating) → Sing (Vocal Reproduction)**.

The application is built on the **Obsidian Deep Space OLED** design system, combining deep multi-tier OLED grays (`#08090C` Void, `#111318` Surface, `#1A1D24` Elevated, `#242834` Pressed) with native iOS ultra-thin frosted material (`UIBlurEffect(style: .systemUltraThinMaterialDark)`), 0.5pt white inner glow hairlines, and a strict two-pole chromatic signal system: **Aural Phosphor** (`#00F5D4`) for auditory perception and **Vocal Warmth** (`#FF5E6C`) for physical singing reproduction.

Every drill in the application is dynamically bounded by the user's calibrated **Adaptive Physiological Range** (e.g. $A_2 - E_4$), guaranteeing that no musical note is generated beyond the user's physical comfort. In the **Dual-Mode Workbench**, the user first identifies auditory intervals or chords in Stage A (`Audiation Gating`); once verified, Stage B unlocks, prompting the user to vocalize into the microphone. A target lock is achieved only when the user's vocal pitch stabilizes within $\pm 35$ cents of the target for at least 0.6 seconds, illuminating **Pitch Lock Emerald** (`#00E575`). All interactive controls adhere to a strict **Tactile Pad Floor** ($\ge 50\text{pt}$ height, $54\text{pt}$ primary CTAs), and all in-app UI copy is 100% English.

---

## User Stories

### 1. In-App English UI & Accessibility
1. As an English-speaking vocalist, I want all navigation tabs, buttons, step descriptions, and telemetry metrics written strictly in English, so that the interface feels professional and consistent with digital audio workstations.
2. As a singer practicing in low-light studio conditions, I want an Obsidian OLED background with high typographic contrast (> 15:1), so that I can read all note names and telemetry without eye strain.
3. As a user holding my device at arm's length or placing it on a music stand, I want every interactive button to be at least 50pt tall with a minimum 10pt gutter, so that I never mis-tap while holding an acoustic singing posture.
4. As a user tapping any control, I want subtle Spring scale damping (0.96) and light-to-medium physical haptics, so that I receive immediate tactile confirmation of touch input.

### 2. Daily Studio Dashboard
5. As a daily training student, I want to see my calibrated vocal range and Ear-Voice Discrepancy Index on the top telemetry plaque, so that I understand my baseline vocal capability.
6. As a student with expanding range, I want a 50pt "Recalibrate" button on the dashboard, so that I can easily re-run vocal boundary calibration.
7. As a busy singer, I want a structured 10-minute daily routine card with 3 sequential steps (01. Vocal Warm-Up, 02. Interval Construction, 03. Melodic Solfège), so that I have a clear, friction-free daily workout.
8. As a student resuming practice, I want a 54pt primary CTA labeled "Continue Daily Workout →", so that I can launch my next pending exercise with a single tap.
9. As a vocalist desiring targeted drills, I want four dedicated 100pt launcher pads for Intervals, Chords, Melody, and Notes, so that I can jump directly into specific acoustic modalities.

### 3. Skill Matrix & Acoustic Synthesizer Progression
10. As a music student, I want to see a progressive skill topology tree displaying mastered, active, and locked levels, so that I understand my pedagogical progression.
11. As a singer working with harmonic overtones, I want to switch synthesis timbres between Warm Piano, Acoustic Guitar, and Warm Synth Pad, so that I can train my ear across different acoustic textures.
12. As a student practicing relative pitch and scale degrees, I want a continuous Cello Tonic Drone pedal note sounding in the exercise key, so that I always have an anchor to the tonal center.

### 4. Vocal Gym & 60FPS Pitch Sandbox
13. As a vocalist warming up my vocal cords, I want a fluid 60FPS pitch trace rendered in Vocal Warmth coral on a dark canvas, so that I can visualize my vocal glide in real time.
14. As a singer checking my pitch accuracy, I want an instantaneous cents deviation gauge bar showing flat/sharp variance and illuminating Pitch Lock Emerald when within safe tolerance, so that I can correct pitch instantly.
15. As a vocal student adjusting exercises to my comfort zone, I want semitone transpose buttons (Flat -1 / Sharp +1) with $\ge 50\text{pt}$ touch targets, so that I can shift exercises up or down on demand.
16. As a user practicing freely, I want a prominent microphone toggle button with explicit status ("Microphone Active (Tap to Pause)"), so that I control when audio analysis is active.

### 5. Acoustic Profile & Discrepancy Analytics
17. As a serious singer, I want a bivariate scorecard showing my Perceptual Accuracy (Ear %) alongside my Vocal Hit Accuracy (Sing %), so that I can objectively diagnose whether my mistakes come from auditory recognition or vocal motor control.
18. As a student reviewing progress, I want automated diagnostic telemetry findings detailing specific weak intervals (e.g. minor 7th leap latency), so that I know exactly what needs practice.
19. As a student with identified weaknesses, I want a single-tap "Launch 5-Min Remediation Drill →" button, so that the app automatically generates a custom workout targeting my weakest intervals.

### 6. Dual-Mode Workbench & Audiation Gating
20. As an ear-training student in Stage A (Audiation Gating), I want to listen to a synthesized interval or chord and choose from a 4-pad selector, with vocal microphone analysis completely muted to eliminate audio feedback.
21. As a student in Stage A, I want Stage B to remain locked until I correctly identify the interval, so that I never vocalize without auditory comprehension.
22. As a singer entering Stage B (Physical Vocal Reproduction), I want the prompt to display the target peak note and frequency, so that I know exactly which note to vocalize.
23. As a singer sustaining a note into the microphone, I want the system to require holding the pitch within $\pm 35$ cents for at least 0.6 seconds before locking, so that accidental fleeting vocal glides do not trigger false completion.
24. As a singer who locks the target note, I want immediate Pitch Lock Emerald illumination and success haptic feedback, so that I feel confident in my motor vocal reproduction.

---

## Implementation Decisions

1. **Architecture & Frameworks**:
   - 100% programmatic UIKit (`UIViewController`, `NSLayoutConstraint`, `CAShapeLayer`, `CADisplayLink`). Zero SwiftUI runtime dependencies or Storyboards/XIBs.
   - Algorithmic additive synthesis with ADSR envelopes in `AVAudioEngine` and `Accelerate (vDSP)`. Zero static audio files (.wav/.mp3) bundled.

2. **Obsidian Deep Space OLED Visual Tokens**:
   - `obsidianVoid`: `#08090C` (root canvas).
   - `obsidianSurface`: `#111318` + `UIBlurEffect(style: .systemUltraThinMaterialDark)` (frosted cards & headers).
   - `obsidianElevated`: `#1A1D24` (resting tactile pads).
   - `obsidianPressed`: `#242834` (depressed tactile pads).
   - Inner glow rim: `0.5pt` stroke of `rgba(255, 255, 255, 0.08)`.
   - Continuous corner radii: `16pt` for major cards, `14pt` for pads, `25pt` for pills.
   - Complete removal of skeuomorphic corner screws and unblurred metallic chassis bezels.

3. **Two-Pole Acoustic Signal Accents**:
   - `auralPhosphor`: `#00F5D4` (auditory perception pole, reference tones, ear accuracy).
   - `vocalWarmth`: `#FF5E6C` (vocal motor pole, real-time pitch trace, vocal prompts).
   - `pitchLockEmerald`: `#00E575` (acoustic target lock when sustained $\ge 0.6\text{s}$ within $\pm 35$ cents).
   - `amberWarning`: `#FFB020` (room noise or boundary alert).
   - `crimsonAlert`: `#FF3B30` (severe pitch deviation or clipping).

4. **Tactile Pad Floor & Ergonomics**:
   - Minimum height floor of **50pt** on all interactive pads, answer tiles, and transpose buttons.
   - Primary workout action CTAs fixed at **54pt** height with luminous glow.
   - Minimum 10pt spacing between adjacent touch targets.
   - `UIImpactFeedbackGenerator(style: .medium)` and Spring damping scale (`0.96`) on button press.

5. **Pure English Localization**:
   - 100% of user-facing UI labels, navigation titles, button text, and telemetry captions in pure English.
   - Screen naming: `Daily Studio`, `Skill Matrix`, `Vocal Gym`, `Acoustic Profile`, `Dual-Mode Workbench`.

6. **Audiation Gating & Closed Loop State Machine**:
   - State transition: `Stage A (Audiation Gating)` $\to$ `Verification` $\to$ `Stage B (Vocal Reproduction)` $\to$ `Hold 0.6s Pitch Lock` $\to$ `Telemetric Persistence`.
   - Microphone buffer tap is inactive during Stage A reference tone playback (Anti-Feedback Muting).

---

## Testing Decisions

### What makes a good test
Tests must verify external behavioral contracts, state transitions, mathematical invariants, and ergonomic layout thresholds. Tests must NOT verify private view hierarchy details or exact layout frame pixels.

### Modules & Seams to be tested
1. **Design System & Ergonomics Seam**:
   - Verify that all primary buttons conform to `height >= 50pt` and CTAs to `height >= 54pt`.
   - Verify color contrast ratio of `textPrimary` against `obsidianVoid` exceeds 15:1 (WCAG AAA).
2. **Audiation Gating State Machine Seam**:
   - Verify that Stage B cannot be entered when Stage A answer is incorrect.
   - Verify anti-feedback muting: microphone buffer analysis is suspended during reference tone audio playback.
3. **0.6-Second Pitch Lock Convergence Seam**:
   - Verify that pitch deviation within $\pm 35$ cents held for $< 0.6\text{s}$ does NOT transition to `pitchLockEmerald`.
   - Verify that pitch deviation sustained for $\ge 0.6\text{s}$ within tolerance triggers the locked state and updates discrepancy telemetry.
4. **Adaptive Range Generator Seam**:
   - Verify that generated drill frequencies are strictly bounded: $\min(drillNotes) \ge userProfile.lowestMidi$ and $\max(drillNotes) \le userProfile.highestMidi$.
5. **Persistence Archive Seam**:
   - Verify atomic read/write of `UserAcousticProfile` and `AvsItemDiscrepancyRecord` without data loss or corruption.

### Prior Art
- Unit tests in `Tests/` verifying MIDI-to-frequency conversions and mathematical autocorrelation.

---

## Out of Scope

1. Server-side cloud sync, user accounts, and social leaderboards (privacy-first offline acoustic workstation).
2. Polyphonic multi-voice detection (vocal capture is monophonic).
3. MIDI hardware controller integration via CoreMIDI.
4. Permanent audio recording export to file storage.

---

## Further Notes

- Architecture Decision Records:
  - `docs/adr/0001-programmatic-uikit-and-algorithmic-synthesis.md`
  - `docs/adr/0002-obsidian-deep-space-design-system.md`
- Domain vocabulary is maintained in `GLOSSARY.md`.
- Visual prototype reference is maintained in `design_preview.html`.
