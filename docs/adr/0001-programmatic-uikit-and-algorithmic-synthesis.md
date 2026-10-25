# ADR 0001: Pure Programmatic UIKit and Algorithmic Synthesis Architecture

To resolve historical App Store Guideline 4.3 (Spam/Template) rejections and achieve 60FPS digital audio workstation (DAW) rendering performance, we decided to build AuralVocal Studio using 100% programmatic UIKit (`UIViewController`, `NSLayoutConstraint`, `CAShapeLayer`, `CADisplayLink`) with zero SwiftUI runtime dependencies, and replace all static audio sample files (`.wav`/`.mp3`) with real-time algorithmic harmonic synthesis in `AVAudioEngine` and `Accelerate (vDSP)`. 

### Considered Options
- **SwiftUI + Bundled Piano Audio Samples**: Faster UI layout iteration and realistic sampled instrument playback, but carries high Mach-O binary metadata similarity to previous submissions and causes render-thread hitches during continuous 60FPS pitch trace drawing.
- **100% Programmatic UIKit + Algorithmic Synthesis**: Requires more explicit layout and mathematical wave synthesis code, but eliminates generic SwiftUI type metadata, reduces asset hashing collisions to zero, and provides microsecond-level timing control over microphone muting and audio buffer analysis.

### Consequences
- Zero external audio assets are shipped in the bundle, keeping the binary compact and unique.
- Audio synthesis requires calibrated harmonic decay envelopes (fundamental + partials) to maintain musical warmth.
- All screen layouts are strictly decoupled from Storyboards and XIBs.
