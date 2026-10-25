# 04: Three-Step Physiological Range Onboarding Flow

**What to build:** A guided 3-step onboarding flow that checks ambient room noise, captures the user's lowest chest-voice pitch and highest mixed/head-voice pitch with automatic stability locking, generates a personalized acoustic profile card, and commits it to disk.

**Blocked by:** 02: Local Acoustic Persistence Store, 03: Hardware Design Tokens and 60FPS Canvas Views

**Status:** ready-for-agent

- [ ] Step 1 checks ambient noise floor with a live readout and advises headphone use if necessary.
- [ ] Step 2 activates the microphone, displays a live pitch readout, and auto-locks the lowest note when held steady for 22 consecutive frames (~1.5s), triggering success haptics.
- [ ] Step 2 provides a playable reference tone (C3) button for acoustic pitch anchoring.
- [ ] Step 3 captures and auto-locks the highest comfortable pitch.
- [ ] Summary step renders vocal classification, note range, and semitone span, writing the completed `UserAcousticProfile` to persistence.
- [ ] A "Skip (Use Default)" button allows immediate onboarding bypass with standard Baritone boundaries.
