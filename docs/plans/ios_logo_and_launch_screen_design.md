# Design Document: iOS App Logo and Launch Screen (AuralVocal Studio)

## 1. Background & Context
AuralVocal Studio is a professional acoustic workstation and ear/vocal closed-loop training app for iOS 16+. It integrates Berklee solfège ear training with real-time vocal pitch detection over a custom hardware synthesizer & digital audio workstation (DAW) dark aesthetic.

Currently:
- The app icon catalog `AppIcon.appiconset` only has an empty `Contents.json` without image files.
- The launch screen in `Info.plist` has an empty `UIColorName` and no visual branding assets or LaunchScreen storyboard, causing a generic black/blank flash on device boot.

## 2. Goals & Non-Goals
### Goals:
1. **App Icon (Logo)**:
   - Create a professional, distinctive, high-resolution app icon (1024x1024 master, 100% opaque RGB adhering to Apple Human Interface Guidelines).
   - Brand identity: Audio synthesizer hardware aesthetic. Dark studio chassis (`#0B0D14` / `#131722`), featuring the dual sonic waveforms — Aural Cyan (`#00F2FE`) for hearing/ear recognition and Vocal Coral (`#FF5E62`) for vocal pitch tracking — converging into an acoustic harmonic node with Pitch Locked Emerald (`#00E676`) precision center.
   - Configure `Assets.xcassets/AppIcon.appiconset` with all standard sizes and universal 1024x1024 asset.
2. **Launch Assets**:
   - Provide branded logo assets (`LaunchLogo`) in `Assets.xcassets` with 1x, 2x, 3x resolutions for dark studio aesthetic.
3. **Static Launch Screen (`LaunchScreen.storyboard`)**:
   - Create a native `LaunchScreen.storyboard` linked to `UILaunchStoryboardName` in `Info.plist` and `project.yml`.
   - Ensure instant seamless cold launch without flickering, with centered brand glyph, title "AURALVOCAL", and subtitle "Acoustic Ear & Vocal Workstation" on `#0B0D14` void background.
4. **Dynamic Splash Transition Screen (`AvsSplashViewController`)**:
   - Build a lightweight programmatic splash screen that smoothly fades in hardware LED status badges, activates the oscilloscope waveform, and cross-dissolves seamlessly into the root view controller (`VocalRangeOnboardingVC` or `AvsMainTabBarController`).
   - Support instant bypass for unit tests or fast debugging.

### Non-Goals:
- Modifying audio engine algorithms or persistence schemas.
- Adding third-party asset generation dependencies to the Xcode build phases.

## 3. Visual & Technical Approach

### App Icon Design Specification:
- **Dimensions**: 1024 x 1024 px PNG, 24-bit sRGB, no alpha channel (mandatory for App Store).
- **Background**: Multi-layered dark studio rack chassis gradient (`#0B0D14` to `#141824`) with subtle concentric acoustic radar/oscilloscope ring reticles and micro hardware edge bevel.
- **Centerpiece**: The "Aural-Vocal Dual-Wave" monogram motif.
  - Left sound wave: Aural Cyan `#00F2FE` (fluid sine curve representing auditory input and listening).
  - Right sound wave: Vocal Coral `#FF5E62` (frequency curve representing phonation and singing).
  - Intersection node: Glowing acoustic resonance aperture with Pitch Emerald `#00E676` center dot.
  - Subtle horizontal harmonic frequency grid lines on the oscilloscope well.
- **Icon Set Packaging**:
  - Master 1024x1024 universal icon for Xcode 14+ / iOS 16+.
  - Standard individual slots (iPhone Notification 20pt @2x/@3x, Settings 29pt @2x/@3x, Spotlight 40pt @2x/@3x, App 60pt @2x/@3x, App Store 1024pt) to ensure 100% backward and toolchain compatibility.

### Launch Screen Specification:
- **Static Native Storyboard (`LaunchScreen.storyboard`)**:
  - Pure Apple UIKit AutoLayout XML, zero third-party dependencies.
  - Background color matched exactly to `AvsTheme.studioVoidBg` (`#0B0D14`).
  - Centered `LaunchLogo` image view (128x128 pt), bold typography title `AuralVocal Studio`, subtitle `ACOUSTIC EAR & VOCAL WORKSTATION`.
  - Configured in `Info.plist` via `UILaunchStoryboardName = LaunchScreen`.
- **Dynamic Splash Transition (`AvsSplashViewController`)**:
  - Displays immediately after app process launch.
  - Subtle breathing LED pulse on Aural Cyan and Vocal Coral channels.
  - Automatically transitions after ~0.8s with `UIView.transition(with:duration:options:animations:)` to onboarding or dashboard.

## 4. Test & Verification Plan
1. Unit tests pass: Verify `SceneDelegate` properly routes through the initial screen flow.
2. Build verification: `xcodebuild -project AuralVocalStudio.xcodeproj -scheme AuralVocalStudio -destination 'platform=iOS Simulator,name=iPhone 17' build` completes without warning or error.
3. Test suite execution: All unit tests in `Tests/` pass cleanly.
4. Visual verification: Launch the app on iPhone 17 Simulator, verify icon rendering on springboard, cold launch transition, and splash handoff to onboarding/dashboard.
