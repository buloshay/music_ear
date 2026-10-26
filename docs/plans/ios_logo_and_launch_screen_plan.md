# Implementation Plan: iOS App Logo and Launch Screen

## Tasks Overview

### Task 1: Generate Master App Icon & Icon Set Assets
- **Files**:
  - Script: `scripts/generate_app_icons.py`
  - Output files:
    - `AuralVocalStudio/Resources/Assets.xcassets/AppIcon.appiconset/AppIcon-1024.png`
    - Full suite of standard resolutions (20x20@2x/3x, 29x29@2x/3x, 40x40@2x/3x, 60x60@2x/3x, 1024x1024)
    - Updated `AuralVocalStudio/Resources/Assets.xcassets/AppIcon.appiconset/Contents.json`
- **Verification**: Run `file` and `sips -g pixelWidth -g pixelHeight` to verify dimensions, color model (RGB without alpha), and ensure xcassets validates.

### Task 2: Generate Launch Logo Assets for Asset Catalog
- **Files**:
  - Script: `scripts/generate_launch_assets.py`
  - Output:
    - `AuralVocalStudio/Resources/Assets.xcassets/LaunchLogo.imageset/LaunchLogo.png` (128x128)
    - `AuralVocalStudio/Resources/Assets.xcassets/LaunchLogo.imageset/LaunchLogo@2x.png` (256x256)
    - `AuralVocalStudio/Resources/Assets.xcassets/LaunchLogo.imageset/LaunchLogo@3x.png` (384x384)
    - `AuralVocalStudio/Resources/Assets.xcassets/LaunchLogo.imageset/Contents.json`
- **Verification**: Check image dimensions and xcassets integrity.

### Task 3: Create Native Static LaunchScreen.storyboard & Update Configuration
- **Files**:
  - `AuralVocalStudio/Resources/Base.lproj/LaunchScreen.storyboard`
  - `AuralVocalStudio/Resources/Info.plist` (update `UILaunchStoryboardName` and remove legacy empty `UILaunchScreen` dict)
  - `project.yml` (ensure `LaunchScreen.storyboard` is recognized in Resources and `UILaunchStoryboardName` is set)
  - Regenerate Xcode project via `xcodegen generate`
- **Verification**: `xcodebuild build` to verify Storyboard compilation via `ibtool` / `actool`.

### Task 4: Implement Dynamic Hardware Splash Screen (`AvsSplashViewController`) & SceneDelegate Integration
- **Files**:
  - `AuralVocalStudio/Sources/Controllers/AvsSplashViewController.swift`
  - `AuralVocalStudio/Sources/App/SceneDelegate.swift`
  - Add test in `Tests/AuralVocalStudioTests/AvsSplashViewControllerTests.swift`
- **Verification**: Unit tests run and pass on `iPhone 17` simulator.

### Task 5: End-to-End Build, Simulator Execution & Visual Inspection
- **Action**:
  - Install app on iPhone 17 simulator, take simulator screenshots of springboard icon and splash / launch flow.
  - Verify zero console errors or UI layout warnings.

### Task 6: Mandatory Phase 4: Git Commit && Push
- **Action**:
  - `git status` + `git diff`
  - `git add`
  - `git commit` with descriptive rationale
  - `git push -u origin HEAD`
