# Product

<!-- impeccable:product-schema 1 -->

## Platform

ios

## Users
Serious vocalists, contemporary singing / conservatory students, and choir singers preparing for performances or exams who need to diagnose and bridge the disconnect between auditory perception (ear training) and motor vocal pitch reproduction.

## Product Purpose
AuralVocal Studio is an integrated acoustic workstation combining perceptual ear training and physical vocal reproduction into a closed-loop pedagogical system (`Listen` → `Internalize (Audiate)` → `Sing`). It eliminates the fragmentation of separate quiz and vocal tuner apps, ensuring every drill directly measures and improves pitch comprehension and vocal execution together.

## Positioning
The only mobile vocal-ear workstation that binds auditory recognition and vocal reproduction into a single closed loop, anchored by the user's calibrated physiological range (Adaptive Physiological Range) and diagnostic Ear-Voice Discrepancy Index. It replaces generic static ear-training quizzes with active audiation gating and real-time physical vocalization.

## Operating Context
- Environments: Practice rooms, recording studios, vocal booths, quiet home rehearsal spaces.
- Hardware/Audio Setup: iPhone microphone and loudspeaker or headphones; requires acoustic anti-feedback muting during reference tone playback to prevent loudspeaker bleed.
- Rituals: Daily 10-minute structured studio session (vocal warm-up → interval bridge → melodic echo), weekly acoustic profile reviews, and targeted weakness remediation.

## Capabilities and Constraints
- **Platform & Architecture**: Native iOS 16.0+, Swift 5.0, 100% programmatic UIKit (`UIViewController`, `NSLayoutConstraint`, `CAShapeLayer`). Zero SwiftUI runtime dependencies.
- **Audio Engine**: Native `AVAudioEngine`, `Accelerate (vDSP)` for real-time 60 FPS pitch detection and autocorrelation, synthetic mathematical harmonic overtone generation (zero pre-recorded generic audio files).
- **Core Modules**:
  1. *Vocal Range Calibration / Onboarding*: 3-step acoustic setup determining comfortable physiological boundaries ($A_2 - E_4$ etc.) that bound all subsequent drill generation.
  2. *Daily Studio Dashboard*: 10-minute tripartite routine (Warmup -> Interval -> Melody) and quick-launch rack.
  3. *Listen & Sing Matrix*: 4 pedagogical modules (Notes with Cello Tonic Drone, Intervals with Bridge the Gap, Chords with Vocal Arpeggio, Melody with 7-key Piano Strip & Echo Mode).
  4. *Vocal Pitch Sandbox*: Pitch canvas, dynamic vocalises, vibrato monitoring, transpose controls.
  5. *Acoustic Profile Analytics*: Quantified Ear-Voice Discrepancy Index diagnosing auditory comprehension vs. vocal motor control.
- **Commercial Model**: Freemium with StoreKit 2 subscription / Pro unlock (daily core workouts and calibration free; advanced multi-octave synthesis, complex chords, and deep historical analytics under Pro).
- **Compliance Constraints**: Strict adherence to Apple App Store Review Guidelines 4.3 (Spam) and 4.2 (Minimum Functionality) through unified workflow, custom DAW UI, stripped Swift symbols, and zero shared boilerplate code.

## Brand Commitments
- **Name**: AuralVocal Studio (AVS)
- **Aesthetic Identity**: Professional hardware synthesizer and digital audio workstation (DAW) dark industrial aesthetic.
- **Color Palette & Visual Tokens**: Studio Void (`#0D0F18`), Rack Panel (`#161924`), Rack Bezel Border (`#2A3042`), high-contrast luminous accent indicators (Phosphor Cyan, Amber Neon, Signal Red).
- **Tone & Voice**: Rigorous, scientific, professional acoustic workstation; no childish gamification badges or cartoon metaphors.

## Evidence on Hand
- Architecture & Design System specification: [01_Architecture_And_Design_System.md](file:///Users/xia/mobile_project/music_ear/01_Architecture_And_Design_System.md)
- Wireframes & Interaction flows: [02_Full_UI_Wireframes_And_Interactions.md](file:///Users/xia/mobile_project/music_ear/02_Full_UI_Wireframes_And_Interactions.md)
- Audio engine & Storage specs: [03_Core_Audio_And_Storage_Engine.md](file:///Users/xia/mobile_project/music_ear/03_Core_Audio_And_Storage_Engine.md)
- UI Specification (EN): [UI_DESIGN_SPEC_EN.md](file:///Users/xia/mobile_project/music_ear/UI_DESIGN_SPEC_EN.md)
- Terminology & Glossary: [GLOSSARY.md](file:///Users/xia/mobile_project/music_ear/GLOSSARY.md)
- Project & Build configuration: [project.yml](file:///Users/xia/mobile_project/music_ear/project.yml)

## Product Principles
1. **Listen → Internalize → Sing**: Never treat hearing and singing as separate silos; auditory perception must always gate physical vocal reproduction.
2. **Physiological Grounding**: Never present an ear or vocal challenge outside the singer's calibrated comfortable pitch range.
3. **Objective Acoustic Diagnosis**: Distinguish between cognitive hearing failures and physical pitch-matching errors using the Ear-Voice Discrepancy Index.
4. **Professional Workstation Integrity**: Look, feel, and perform like studio-grade hardware and signal processing software, maintaining low audio latency and high visual responsiveness.

## Accessibility & Inclusion
- High contrast dark mode UI optimized for low-light studio environments.
- Real-time visual pitch curves and cent indicators providing clear visual feedback alongside audio monitoring.
- Explicit visual status flags for audio routing, input gain, and anti-feedback mic muting states.
