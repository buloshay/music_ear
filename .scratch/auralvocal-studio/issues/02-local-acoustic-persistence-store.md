# 02: Local Acoustic Persistence Store

**What to build:** An isolated local data container that saves and restores the user's calibrated physiological vocal range and tracking metrics (ear accuracy, vocal accuracy, cents deviation) as atomic JSON files in the Application Support directory, replacing legacy key-value stores.

**Blocked by:** 01: Acoustic Math and Algorithmic Synthesis Engine

**Status:** done

- [x] `AvsAcousticPersistenceStore.shared.currentProfile` correctly reads from and writes to `avs_vocal_profile_archive.json`.
- [x] Default profile falls back to Baritone (C3 to G4, MIDI 48 to 67) if no prior calibration file exists.
- [x] `hasCompletedOnboarding` returns true only when the profile archive exists on disk.
- [x] `loadDiscrepancyRecords()` provides English baseline telemetry for standard intervals and triads if no telemetry file exists.
- [x] `recordCompletedDrill(title:earFirstTrySuccess:vocalFirstTrySuccess:centsError:)` atomically updates drill statistics and recalculates weighted average cents deviation.
