# 05: Core Dual-Mode Session Workbench (Intervals and Chords)

**What to build:** The flagship dual-mode interactive workbench where the user first identifies an interval or chord in Stage A (Ear Recognition) via a 2x2 hardware pad matrix, transitions automatically after 0.8 seconds to Stage B (Vocal Reproduction), and sings the target notes into the microphone to illuminate the oscilloscope target rails.

**Blocked by:** 04: Three-Step Physiological Range Onboarding Flow

**Status:** ready-for-agent

- [ ] All generated drill root notes and upper intervals/chords are strictly clamped within the user's calibrated physiological range.
- [ ] Stage A plays reference audio, presents a 2x2 hardware button matrix, and highlights correct (green) or incorrect (red) choices with haptic feedback.
- [ ] Selecting the correct option triggers a 0.8s smooth transition to Stage B with cyan-to-coral visual state changes.
- [ ] Stage B plays a brief starting pitch cue with microphone muting, then captures user singing.
- [ ] When the sung pitch stays within ±35 cents of the active target note for 12 frames, the target rail locks to emerald green and advances to the next tone.
- [ ] Completing all target notes records ear/vocal hits to telemetry and smoothly loads the next drill after 1.2s.
