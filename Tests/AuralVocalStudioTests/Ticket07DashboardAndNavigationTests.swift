import XCTest
import UIKit
@testable import AuralVocalStudio

final class Ticket07DashboardAndNavigationTests: XCTestCase {
    
    private var tempDirectoryURL: URL!
    private var testStore: AvsAcousticPersistenceStore!
    
    override func setUp() {
        super.setUp()
        tempDirectoryURL = FileManager.default.temporaryDirectory
            .appendingPathComponent("AVS_Ticket07_Tests_\(UUID().uuidString)")
        try? FileManager.default.createDirectory(at: tempDirectoryURL, withIntermediateDirectories: true)
        testStore = AvsAcousticPersistenceStore(directoryURL: tempDirectoryURL)
    }
    
    override func tearDown() {
        testStore = nil
        if let temp = tempDirectoryURL {
            try? FileManager.default.removeItem(at: temp)
        }
        super.tearDown()
    }
    
    // MARK: - 1. AvsMainTabBarController Tests
    
    func testTabBar_initializesWithFourTabs_withCorrectTitlesAndIcons() {
        let tabBarController = AvsMainTabBarController(persistenceStore: testStore)
        _ = tabBarController.view
        
        guard let tabs = tabBarController.viewControllers else {
            XCTFail("Tab bar viewControllers should not be nil")
            return
        }
        
        XCTAssertEqual(tabs.count, 4, "Tab bar must have exactly 4 tabs")
        
        // Tab 1: Studio
        guard let nav1 = tabs[0] as? UINavigationController,
              let root1 = nav1.viewControllers.first as? DailyStudioDashboardVC else {
            XCTFail("Tab 1 must be UINavigationController with DailyStudioDashboardVC root")
            return
        }
        XCTAssertEqual(nav1.tabBarItem.title, "Studio")
        XCTAssertEqual(nav1.tabBarItem.image, UIImage(systemName: "waveform.path.ecg"))
        XCTAssertNotNil(root1)
        
        // Tab 2: Matrix
        guard let nav2 = tabs[1] as? UINavigationController,
              let root2 = nav2.viewControllers.first as? ListenSingMatrixVC else {
            XCTFail("Tab 2 must be UINavigationController with ListenSingMatrixVC root")
            return
        }
        XCTAssertEqual(nav2.tabBarItem.title, "Matrix")
        XCTAssertEqual(nav2.tabBarItem.image, UIImage(systemName: "point.3.connected.trianglepath.dotted"))
        XCTAssertNotNil(root2)
        
        // Tab 3: Vocal Gym
        guard let nav3 = tabs[2] as? UINavigationController,
              let root3 = nav3.viewControllers.first as? VocalPitchSandboxVC else {
            XCTFail("Tab 3 must be UINavigationController with VocalPitchSandboxVC root")
            return
        }
        XCTAssertEqual(nav3.tabBarItem.title, "Vocal Gym")
        XCTAssertEqual(nav3.tabBarItem.image, UIImage(systemName: "mic.badge.plus"))
        XCTAssertNotNil(root3)
        
        // Tab 4: Analytics
        guard let nav4 = tabs[3] as? UINavigationController,
              let root4 = nav4.viewControllers.first as? AcousticProfileAnalyticsVC else {
            XCTFail("Tab 4 must be UINavigationController with AcousticProfileAnalyticsVC root")
            return
        }
        XCTAssertEqual(nav4.tabBarItem.title, "Analytics")
        XCTAssertEqual(nav4.tabBarItem.image, UIImage(systemName: "chart.bar.xaxis"))
        XCTAssertNotNil(root4)
    }
    
    func testTabBar_hasOpaqueDarkStudioAppearance() {
        let tabBarController = AvsMainTabBarController(persistenceStore: testStore)
        _ = tabBarController.view
        
        let appearance = tabBarController.tabBar.standardAppearance
        XCTAssertEqual(appearance.backgroundColor, AvsTheme.studioVoidBg)
        XCTAssertFalse(tabBarController.tabBar.isTranslucent)
        XCTAssertEqual(tabBarController.tabBar.tintColor, AvsTheme.auralCyan)
    }
    
    // MARK: - 2. DailyStudioDashboardVC Tests
    
    func testDashboard_initialState_navigationTitleAndBackground() {
        let dashboardVC = DailyStudioDashboardVC(persistenceStore: testStore)
        _ = dashboardVC.view
        
        XCTAssertEqual(dashboardVC.title, "Daily Studio")
        XCTAssertEqual(dashboardVC.view.backgroundColor, AvsTheme.studioVoidBg)
    }
    
    func testDashboard_topTelemetryPlaque_displaysVocalRangeAndSyncMetric() {
        let profile = UserAcousticProfile(
            lowestMidi: 45, // A2
            highestMidi: 64, // E4
            vocalClassifyName: "Baritone (A2-E4)"
        )
        testStore.currentProfile = profile
        
        let dashboardVC = DailyStudioDashboardVC(persistenceStore: testStore)
        _ = dashboardVC.view
        dashboardVC.updateTelemetryLabels()
        
        XCTAssertEqual(dashboardVC.rangeTagLabel.text, "CALIBRATED RANGE: A2 – E4")
        XCTAssertEqual(dashboardVC.rangeTagLabel.textColor, AvsTheme.auralCyan)
        XCTAssertEqual(dashboardVC.metricTagLabel.text, "EAR-VOICE DISCREPANCY INDEX: 82.3% (+2.1%)  ·  STREAK: 12 DAYS")
        XCTAssertEqual(dashboardVC.metricTagLabel.textColor, AvsTheme.textSecondary)
        XCTAssertEqual(dashboardVC.recalibrateButton.title(for: .normal), "Recalibrate")
        let recalibrateHeight = dashboardVC.recalibrateButton.constraints.first { $0.firstAttribute == .height }?.constant
        XCTAssertEqual(recalibrateHeight, 50.0)
    }
    
    func testDashboard_dynamicEarVoiceSyncMetric_updatesWithNewRecords() {
        // Record with 100% ear and 100% vocal accuracy
        testStore.recordCompletedDrill(title: "Octave Frame", earFirstTrySuccess: true, vocalFirstTrySuccess: true, centsError: 0.0)
        
        let dashboardVC = DailyStudioDashboardVC(persistenceStore: testStore)
        _ = dashboardVC.view
        dashboardVC.updateTelemetryLabels()
        
        let records = testStore.loadDiscrepancyRecords()
        let avgEar = records.map { Double($0.earAccuracy) }.reduce(0, +) / Double(records.count)
        let avgVoc = records.map { Double($0.vocalAccuracy) }.reduce(0, +) / Double(records.count)
        let expectedSync = (avgEar + avgVoc) / 2.0 * 100.0
        let expectedFormatted = String(format: "EAR-VOICE DISCREPANCY INDEX: %.1f%% (+2.1%%)  ·  STREAK: 12 DAYS", expectedSync)
        XCTAssertEqual(dashboardVC.metricTagLabel.text, expectedFormatted)
    }
    
    func testDashboard_recalibrateModalCompletion_updatesTelemetryDisplay() {
        let profile = UserAcousticProfile(
            lowestMidi: 48, // C3
            highestMidi: 67, // G4
            vocalClassifyName: "Tenor / Alto (C3-G4)"
        )
        testStore.currentProfile = profile
        
        let dashboardVC = DailyStudioDashboardVC(persistenceStore: testStore)
        _ = dashboardVC.view
        dashboardVC.updateTelemetryLabels()
        
        XCTAssertEqual(dashboardVC.rangeTagLabel.text, "CALIBRATED RANGE: C3 – G4")
        
        // Simulate recalibration with new profile
        let newProfile = UserAcousticProfile(
            lowestMidi: 40, // E2
            highestMidi: 60, // C4
            vocalClassifyName: "Bass (E2-C4)"
        )
        testStore.currentProfile = newProfile
        dashboardVC.updateTelemetryLabels()
        
        XCTAssertEqual(dashboardVC.rangeTagLabel.text, "CALIBRATED RANGE: E2 – C4")
    }
    
    func testDashboard_dailyRoutineCard_showsSectionBadgeAndThreeStructuredSteps() {
        let dashboardVC = DailyStudioDashboardVC(persistenceStore: testStore)
        _ = dashboardVC.view
        
        // Component 2 Section Badge
        XCTAssertEqual(dashboardVC.routineBadgeView.currentTitle, "DAILY ROUTINE · 10-MIN CLOSED-LOOP WORKOUT")
        
        // 3 Structured Step Rows
        XCTAssertEqual(dashboardVC.stepRowViews.count, 3)
        
        // Step 1: Done
        let step1 = dashboardVC.stepRowViews[0]
        XCTAssertEqual(step1.statusBadgeLabel.text, "[✓ DONE]")
        XCTAssertEqual(step1.statusBadgeLabel.textColor, AvsTheme.pitchLockedEmerald)
        XCTAssertEqual(step1.titleLabel.text, "01. Vocal Warm-Up: 5-Tone Siren (2 min)")
        
        // Step 2: Active
        let step2 = dashboardVC.stepRowViews[1]
        XCTAssertEqual(step2.statusBadgeLabel.text, "[● ACTIVE]")
        XCTAssertEqual(step2.statusBadgeLabel.textColor, AvsTheme.auralCyan)
        XCTAssertEqual(step2.titleLabel.text, "02. Interval Construction: M3 & P5 Listen & Sing (4 min)")
        
        // Step 3: Next
        let step3 = dashboardVC.stepRowViews[2]
        XCTAssertEqual(step3.statusBadgeLabel.text, "[○ NEXT]")
        XCTAssertEqual(step3.statusBadgeLabel.textColor, AvsTheme.textMuted)
        XCTAssertEqual(step3.titleLabel.text, "03. Melodic Solfège: 4-Note Dictation & Echo (4 min)")
        
        // Primary CTA Button
        XCTAssertEqual(dashboardVC.continueRoutineButton.title(for: .normal), "Continue Daily Workout →")
        XCTAssertEqual(dashboardVC.continueRoutineButton.backgroundColor, AvsTheme.auralCyan)
        let continueHeight = dashboardVC.continueRoutineButton.constraints.first { $0.firstAttribute == .height }?.constant
        XCTAssertEqual(continueHeight, 54.0)
    }
    
    func testDashboard_continueDailySessionButton_pushesIntervalsSession() {
        let dashboardVC = DailyStudioDashboardVC(persistenceStore: testStore)
        let navController = UINavigationController(rootViewController: dashboardVC)
        _ = navController.view
        _ = dashboardVC.view
        
        // Trigger CTA button
        dashboardVC.continueRoutineButton.sendActions(for: .touchUpInside)
        
        guard let pushedVC = navController.topViewController as? AuralVocalSessionVC else {
            XCTFail("Tapping Continue Daily Session must push AuralVocalSessionVC")
            return
        }
        XCTAssertEqual(pushedVC.activeCategory, .intervals, "Active routine step 02 should push Intervals session")
    }
    
    func testDashboard_quickLaunchGrid_displaysFourModulesWithTitlesAndTelemetry() {
        let dashboardVC = DailyStudioDashboardVC(persistenceStore: testStore)
        _ = dashboardVC.view
        
        XCTAssertEqual(dashboardVC.modulesHeaderLabel.text, "CORE DUAL-MODE MODULES")
        XCTAssertEqual(dashboardVC.moduleLaunchButtons.count, 4)
        
        // 01 Intervals
        let btn1 = dashboardVC.moduleLaunchButtons[.intervals]
        XCTAssertNotNil(btn1)
        XCTAssertEqual(btn1?.indexText, "01")
        XCTAssertEqual(btn1?.titleText, "INTERVALS")
        XCTAssertEqual(btn1?.subtitleText, "Identify Distance + Sing Root & Peak")
        XCTAssertEqual(btn1?.telemetryText, "Ear 91% · ±8c")
        
        // 02 Chords
        let btn2 = dashboardVC.moduleLaunchButtons[.chords]
        XCTAssertNotNil(btn2)
        XCTAssertEqual(btn2?.indexText, "02")
        XCTAssertEqual(btn2?.titleText, "CHORDS")
        XCTAssertEqual(btn2?.subtitleText, "Identify Quality + Vocal Arpeggio")
        XCTAssertEqual(btn2?.telemetryText, "Ear 84% · ±14c")
        
        // 03 Melody
        let btn3 = dashboardVC.moduleLaunchButtons[.melody]
        XCTAssertNotNil(btn3)
        XCTAssertEqual(btn3?.indexText, "03")
        XCTAssertEqual(btn3?.titleText, "MELODY")
        XCTAssertEqual(btn3?.subtitleText, "7-Key Dictation + Phrase Echo")
        XCTAssertEqual(btn3?.telemetryText, "Ear 79% · ±16c")
        
        // 04 Notes
        let btn4 = dashboardVC.moduleLaunchButtons[.notes]
        XCTAssertNotNil(btn4)
        XCTAssertEqual(btn4?.indexText, "04")
        XCTAssertEqual(btn4?.titleText, "NOTES")
        XCTAssertEqual(btn4?.subtitleText, "Cello Drone + Scale Degree Lock")
        XCTAssertEqual(btn4?.telemetryText, "Ear 95% · ±6c")
    }
    
    func testDashboard_quickLaunchButtons_pushRespectiveAuralVocalSessions() {
        let dashboardVC = DailyStudioDashboardVC(persistenceStore: testStore)
        let navController = UINavigationController(rootViewController: dashboardVC)
        _ = navController.view
        _ = dashboardVC.view
        
        for category in DrillCategory.allCases {
            guard let button = dashboardVC.moduleLaunchButtons[category] else {
                XCTFail("Missing launcher button for \(category)")
                continue
            }
            button.sendActions(for: .touchUpInside)
            
            guard let sessionVC = navController.topViewController as? AuralVocalSessionVC else {
                XCTFail("Launcher button for \(category) should push AuralVocalSessionVC")
                continue
            }
            XCTAssertEqual(sessionVC.activeCategory, category)
            navController.popViewController(animated: false)
        }
    }
    
    // MARK: - 3. Dynamic Launch Routing Tests (SceneDelegate & AppDelegate)
    
    func testSceneDelegate_firstTimeUser_routesToOnboardingVC() {
        testStore.resetAllData()
        XCTAssertFalse(testStore.hasCompletedOnboarding)
        
        let sceneDelegate = SceneDelegate()
        let window = UIWindow(frame: UIScreen.main.bounds)
        sceneDelegate.configureRootViewController(for: window, persistenceStore: testStore)
        
        XCTAssertTrue(window.rootViewController is VocalRangeOnboardingVC, "First-time user must land on VocalRangeOnboardingVC")
    }
    
    func testSceneDelegate_returningUser_routesToMainTabBarController() {
        testStore.currentProfile = UserAcousticProfile.default
        XCTAssertTrue(testStore.hasCompletedOnboarding)
        
        let sceneDelegate = SceneDelegate()
        let window = UIWindow(frame: UIScreen.main.bounds)
        sceneDelegate.configureRootViewController(for: window, persistenceStore: testStore)
        
        XCTAssertTrue(window.rootViewController is AvsMainTabBarController, "Returning user must land on AvsMainTabBarController")
    }
    
    func testSceneDelegate_onboardingCompletion_transitionsToMainTabBarController() {
        testStore.resetAllData()
        let sceneDelegate = SceneDelegate()
        let window = UIWindow(frame: UIScreen.main.bounds)
        sceneDelegate.configureRootViewController(for: window, persistenceStore: testStore)
        
        guard let onboardingVC = window.rootViewController as? VocalRangeOnboardingVC else {
            XCTFail("Expected VocalRangeOnboardingVC as initial root")
            return
        }
        
        // Simulate finishing onboarding
        onboardingVC.handleSkipOnboarding()
        
        // Verify rootViewController transitioned to AvsMainTabBarController
        XCTAssertTrue(window.rootViewController is AvsMainTabBarController, "After completing onboarding, window rootViewController must transition to AvsMainTabBarController")
    }
    
    func testAppDelegate_didFinishLaunching() {
        let appDelegate = AppDelegate()
        let result = appDelegate.application(UIApplication.shared, didFinishLaunchingWithOptions: nil)
        XCTAssertTrue(result)
    }
}
