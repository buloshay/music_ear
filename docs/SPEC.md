# Specification: AuralVocal Studio Acoustic Workstation

## Problem Statement

Musicians, singers, and ear-training students struggle with the disconnect between auditory comprehension and vocal motor execution. Existing mobile applications treat ear training as passive multiple-choice quizzes and vocal pitch training as isolated visual tuners. This disjointed approach fails to develop "Audiation" (the internal mental reconstruction of pitch before physical phonation), resulting in students who can recognize musical intervals or chords on paper or by ear but cannot accurately reproduce them with their vocal cords. Furthermore, past attempts to stitch these tools together have triggered Apple App Store Guideline 4.3 (Spam/Template) and 4.2 (Minimum Functionality) rejections due to generic SwiftUI templates, identical bundled audio slices, and superficial tab-bar mashups.

## Solution

AuralVocal Studio is a unified, professional-grade acoustic workstation (DAW and Teenage Engineering/Moog hardware rack aesthetic) built with 100% programmatic UIKit and real-time algorithmic harmonic synthesis. It establishes a closed-loop pedagogical workflow: **Listen (Ear Recognition) → Internalize (Audiation) → Sing (Vocal Reproduction)**. 

Every drill in the application is dynamically bounded by the user's physically calibrated vocal range (e.g. $A_2 - E_4$), ensuring that every musical element heard can be physically sung. In a single seamless workbench, users identify auditory elements in Stage A and immediately reproduce them without melodic prompts into the microphone in Stage B, guided by a 60FPS real-time pitch trace and instantaneous cents-deviation gauge. Historical telemetry quantifies the "Ear-Voice Discrepancy Index" to deliver targeted remediation.

---

## User Stories

### 1. Onboarding & Acoustic Range Calibration
1. As a new user, I want the app to measure ambient room noise for 2 seconds, so that I am notified if my environment is too noisy for accurate pitch detection.
2. As a new user, I want to skip the onboarding acoustic calibration with a single tap, so that I can immediately explore the app with sensible baritone defaults ($C_3 - G_4$).
3. As a singer, I want to sing a relaxed low "Ah" and have the engine automatically detect and lock my lowest comfortable pitch after holding steady for 1.5 seconds, so that subsequent drills never generate notes below my physical chest voice.
4. As a singer, I want to play a reference guide tone ($C_3$) during lowest-pitch calibration, so that I have an acoustic pitch reference if I am unsure where to start.
5. As a singer, I want to sing a comfortable high "Ah" and have the engine lock my highest pitch after holding steady for 1.5 seconds, so that drills never force me into vocal strain.
6. As a user who completed calibration, I want to see a summarized acoustic profile card detailing my vocal classification, semitone range span, and calibrated pitch boundary, so that I understand how the app customized itself for my voice.
7. As a user, I want my acoustic profile saved in local storage, so that my calibration persists across app restarts without requiring login.

### 2. Studio Dashboard (Tab 1)
8. As a user, I want to see my current vocal range boundary and Ear-Voice Sync percentage prominently on the dashboard header, so that I know my vocal status at a glance.
9. As a user whose voice has expanded, I want a "Recalibrate" button on the dashboard header, so that I can re-run vocal boundary calibration at any time.
10. As a daily training student, I want a structured 10-minute daily routine card with 3 sequential steps (Warm-Up, Interval Match, Melody Sight-Singing), so that I don't have to plan what to practice.
11. As a user resuming practice, I want to tap "Continue Daily Routine" to immediately launch the next pending routine exercise.
12. As a user wanting targeted practice, I want 4 dedicated hardware pad buttons on the dashboard for Intervals, Chords, Melody, and Notes, so that I can jump directly into any drill category.

### 3. Core Dual-Mode Session Workbench (`AuralVocalSessionVC`)
13. As an ear-training student, I want to hear an interval, chord, melody, or scale degree played through high-quality algorithmic synthesis without static sample loading latency.
14. As a user in Stage A (Ear Recognition), I want to see cyan target pitch rail placeholders on an oscilloscope well, so that I can anticipate the pitch contour.
15. As a user in Stage A, I want a "Replay Audio" button, so that I can re-listen to the prompt as many times as needed.
16. As a user practicing relative pitch, I want a "Cello Drone" toggle button that plays a continuous low pedal note in the key of the current exercise, so that I have a persistent harmonic reference.
17. As a user identifying intervals or chords, I want a 2x2 tactile hardware pad matrix to select my answer, with immediate visual and haptic feedback on correct or incorrect choices.
18. As a user transcribing melodies, I want an interactive 7-key solfège piano keyboard (1 Do to 7 Ti) and dictation slot boxes, so that I can transcribe notes sequentially.
19. As a user who successfully completes Stage A, I want the workbench to automatically transition to Stage B with an 0.8-second smooth visual countdown, so that my mental hearing (Audiation) is not interrupted.
20. As a singer entering Stage B (Vocal Reproduction), I want the system to mute microphone analysis during any reference tone cue, so that phone loudspeaker bleed never falsely triggers pitch validation.
21. As a singer vocalizing into the microphone, I want to see my pitch tracked as a fluid coral trace on the 60FPS oscilloscope canvas, so that I have instant visual feedback on my voice pitch.
22. As a singer vocalizing, I want to see an instantaneous cents gauge showing whether my pitch is sharp, flat, or within the $\pm 35$ cents green safe zone.
23. As a singer holding a target pitch in tune for the required duration, I want the target block on the oscilloscope canvas to lock and burst into emerald green with success haptic feedback, so that I feel immediate physical satisfaction.
24. As a user who finishes all target notes in Stage B, I want the drill to record my ear accuracy, vocal hit accuracy, and cents error into persistent telemetry, and automatically load the next exercise.

### 4. Specialized Module Modalities
25. As a singer practicing Intervals ("Bridge the Gap"), I want to hear the root note once, sing the root note, and then leap to the upper interval note without hearing it first, so that my vocal cords learn the physical sensation of interval distance.
26. As a singer practicing Chords ("Vocal Arpeggio"), I want to hear a block chord in Stage A, and then sing each constituent chord tone (1-3-5 or 1-3-5-7) sequentially in Stage B, so that I internalize chord harmony.
27. As a singer practicing Melody ("Echo Mode"), I want to transcribe a 4-note motif in Stage A, and then sing the complete 4-note phrase in tempo with metronome guidance in Stage B.
28. As a singer practicing Notes, I want to identify a single scale degree against a continuous cello drone in Stage A, and sing the pitch directly over the drone in Stage B.

### 5. Listen & Sing Matrix (Tab 2)
29. As a learner, I want a segmented tab bar switching between the 4 categories to view progressive skill tree nodes, so that I understand my learning trajectory.
30. As a learner, I want clear node statuses (Passed with sync percentage, Active with launch button, Locked with unlock criteria), so that I know exactly what to unlock next.

### 6. Vocal Pitch Sandbox / Gym (Tab 3)
31. As a vocalist warming up, I want a dedicated vocal gym screen with semitone transpose buttons (Flat / Sharp) and a 5-tone siren scale (1-2-3-4-5-4-3-2-1), so that I can warm up freely.
32. As a vocalist warming up, I want a "Play Piano Accompaniment" button to hear guide notes, and a "Start Pitch Tracking" toggle to watch my voice follow the exercise scale.

### 7. Acoustic Profile & Telemetry (Tab 4)
33. As an analytical student, I want to view an "Ear vs. Voice Discrepancy Matrix" displaying my perceptual ear accuracy alongside my vocal first-try hit accuracy and average cents error for specific intervals and chords, so that I can see whether my weakness is auditory or motor.
34. As a student with identified weaknesses, I want a single-tap "Launch 5-Min Target Discrepancy Drill" button, so that the app immediately generates a custom session focusing on my worst-performing items.

---

## Implementation Decisions

1. **Framework & Architecture**:
   - 100% Programmatic UIKit (`UIViewController`, `NSLayoutConstraint`, `CAShapeLayer`, `CADisplayLink`).
   - Zero SwiftUI types or runtime metadata in Mach-O binary.
   - Zero Storyboards or XIB files (except standard launch screen).
2. **Audio Engine Architecture**:
   - Built entirely on `AVAudioEngine` and `Accelerate (vDSP)`.
   - Zero static `.wav` / `.mp3` audio slices in the app bundle.
   - Algorithmic additive synthesis with ADSR envelopes supporting 3 timbres (Warm Electric Piano, Acoustic Guitar, Warm Synth Pad) and continuous Cello Tonic Drone.
   - NSDF (Normalized Square Difference Function) pitch detection with 5-frame running median filtering, unvoiced threshold gating ($\ge 0.62$ correlation), and RMS silence cutoff ($-43\text{ dB}$).
   - Hardware anti-feedback muting: input tap buffer processing is suspended whenever audio is playing through the device output.
3. **Adaptive Physiological Range Constraint**:
   - Global出题引擎 dynamically bounds all root notes and intervals within $lowMidi$ and $highMidi$.
   - Automatic octave folding protection applied if chord arpeggio exceeds user boundary.
4. **Data Persistence**:
   - App Support JSON files (`avs_vocal_profile_archive.json` and `avs_ear_voice_telemetry.json`).
   - Replaces `UserDefaults` to isolate data containers and eliminate App Store review flags.
5. **Localization & Styling**:
   - 100% English user-facing UI labels, status text, and buttons adhering to the Teenage Engineering / Moog DAW hardware rack aesthetic (`UI_DESIGN_SPEC_EN.md`).
   - High-contrast Dark Studio palette (`#0B0D14` void background, `#131722` rack chassis, `#00F2FE` cyan, `#FF5E62` coral, `#00E676` emerald).
   - Monospaced numerical fonts on high-frequency telemetric labels to prevent layout jitter.

---

## Testing Decisions

### What makes a good test in this project
- Test external domain behavior, acoustic mathematical invariants, and state transition logic; do NOT test internal UI layout implementation details or private view properties.

### Modules & Seams to be tested
1. **Acoustic Math & Frequency Conversion Seam**:
   - Verify MIDI-to-frequency formula: A4 (69) = 440.0 Hz, C4 (60) = 261.63 Hz.
   - Verify frequency-to-snapshot analysis: exact cents deviation calculation and note name formatting.
   - Verify vocal classification boundaries (Bass, Baritone, Tenor/Alto, Soprano).
2. **Persistence Archive Seam**:
   - Verify atomic read/write of `UserAcousticProfile` and `AvsItemDiscrepancyRecord`.
   - Verify fallback defaults when archive files are absent.
   - Verify telemetry running average update logic for cents error and hit rates.
3. **Audio Synthesis & Buffer Mathematics Seam**:
   - Verify algorithmic waveform synthesis yields bounded float amplitudes in $[-1.0, 1.0]$.
   - Verify anti-feedback muting flag transitions before and after sequence playback.
4. **Adaptive Range Drill Generation Seam**:
   - Verify that all generated target MIDI sequences for Intervals, Chords, Melody, and Notes strictly satisfy:
     $\min(targetMidiSequence) \ge userProfile.lowestMidi$ and $\max(targetMidiSequence) \le userProfile.highestMidi$.
5. **Dual-Mode Session State Transition Seam**:
   - Verify state progression: Stage A (Ear) $\to$ Stage B (Vocal) $\to$ Stage C (Complete) $\to$ Next Drill.
   - Verify that incorrect answer in Stage A flags `earFirstTrySuccess = false` and keeps user in Stage A.

---

## Out of Scope

1. Cloud sync, user accounts, and remote database backends (strictly local offline workstation).
2. CoreMIDI external hardware controllers / Bluetooth MIDI keyboard connectivity.
3. Polyphonic vocal cord pitch detection (human vocal input is assumed monophonic).
4. Audio recording export or sharing (privacy-first: audio buffers are analyzed in RAM and immediately discarded).

---

## Further Notes

- Architecture Decision Records are maintained under `docs/adr/` (see `0001-programmatic-uikit-and-algorithmic-synthesis.md`).
- Canonical domain vocabulary is maintained under `GLOSSARY.md`.
