# 01: Acoustic Math and Algorithmic Synthesis Engine

**What to build:** An acoustic synthesis and pitch detection engine that mathematically synthesizes warm tones (Electric Piano, Acoustic Guitar, Warm Synth Pad) and a continuous Cello Tonic Drone without static audio files, while running low-latency NSDF fundamental frequency detection with running median smoothing and loudspeaker anti-feedback protection.

**Blocked by:** None (can start immediately)

**Status:** ready-for-agent

- [ ] `AcousticMath.frequency(forMidi:)` accurately maps MIDI 69 to 440.0 Hz, MIDI 60 to ~261.63 Hz.
- [ ] `AcousticMath.analyzeFrequency(_:rms:)` converts raw frequencies to the correct note name, octave, and signed cents deviation (-50.0 to +50.0c).
- [ ] `AcousticMath.vocalClassification(lowMidi:highMidi:)` returns formatted English vocal classifications (Bass, Baritone, Tenor/Alto, Soprano).
- [ ] `PitchDetectorEngine.playReferenceSequence` suspends microphone input tapping during playback and restores it with an 80ms decay delay.
- [ ] `PitchDetectorEngine.toggleTonicDrone` loops a low-octave cello pedal tone cleanly without audio glitches.
- [ ] NSDF autocorrelation filters unvoiced noise below 0.62 correlation and rejects frames below -43 dB RMS.
- [ ] Five-frame running median filter prevents octave-hopping and pitch flutter.
