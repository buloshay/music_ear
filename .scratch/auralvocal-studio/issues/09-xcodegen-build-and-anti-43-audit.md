# 09: XcodeGen Project Generation, Build Verification and Anti-4.3 Audit

**What to build:** Automated `project.yml` Xcode project generator, automated terminal compilation verification using `xcodebuild`, and a Python static inspection script ensuring zero SwiftUI dependencies, zero forbidden legacy identifiers, and zero bundled static audio assets.

**Blocked by:** 08: Vocal Pitch Sandbox and Discrepancy Analytics Tabs

**Status:** ready-for-agent

- [ ] `project.yml` is defined and `xcodegen generate` creates `AuralVocalStudio.xcodeproj` without warnings.
- [ ] `audit_4_3_symbols.py` runs over the codebase and reports zero SwiftUI or legacy class symbol hits.
- [ ] `xcodebuild -project AuralVocalStudio.xcodeproj -scheme AuralVocalStudio -destination 'generic/platform=iOS' CODE_SIGNING_ALLOWED=NO clean build` builds successfully with zero errors.
- [ ] All build settings adhere to deployment symbol stripping and reflection metadata level removal guidelines.
