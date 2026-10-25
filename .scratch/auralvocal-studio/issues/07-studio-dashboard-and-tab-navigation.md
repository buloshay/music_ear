# 07: Studio Dashboard and Tab Navigation Shell

**What to build:** The root navigation shell (`AvsMainTabBarController`) and Tab 1 (`DailyStudioDashboardVC`) featuring a top acoustic telemetry plaque, a 10-minute structured daily routine card, and 4 quick-access hardware launcher pads for the drill modules.

**Blocked by:** 06: Specialized Modalities (Melody 7-Key Dictation and Notes Tonic Drone)

**Status:** done

- [x] `AvsMainTabBarController` configures opaque dark studio appearance for all 4 navigation tabs (Studio, Matrix, Vocal Gym, Telemetry).
- [x] Tab 1 header card shows current calibrated range, Ear-Voice Sync percentage, and a "Recalibrate" button opening the onboarding modal.
- [x] Daily routine card shows a 3-step workout (Warm-Up, Interval Match, Melody Sight-Singing) with a "Continue Daily Routine" CTA.
- [x] 4 quick-launch buttons on the dashboard push into `AuralVocalSessionVC` initialized to the respective category.
- [x] `AppDelegate` and `SceneDelegate` dynamically route first-time users to `VocalRangeOnboardingVC` or returning users to `AvsMainTabBarController`.
