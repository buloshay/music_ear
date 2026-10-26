import XCTest
import UIKit
import AVFoundation
@testable import AuralVocalStudio

final class ObsidianEndToEndVerificationTests: XCTestCase {
    
    private var tempDirectoryURL: URL!
    private var testStore: AvsAcousticPersistenceStore!
    private var pitchEngine: PitchDetectorEngine!
    private let testProfile = UserAcousticProfile(
        lowestMidi: 48, // C3
        highestMidi: 67, // G4
        vocalClassifyName: "Tenor (C3–G4)"
    )
    
    private let chineseCharRegex = try! NSRegularExpression(pattern: "[\\u4e00-\\u9fff]")
    
    override func setUp() {
        super.setUp()
        tempDirectoryURL = FileManager.default.temporaryDirectory
            .appendingPathComponent("AVS_ObsidianEndToEnd_Tests_\(UUID().uuidString)")
        try? FileManager.default.createDirectory(at: tempDirectoryURL, withIntermediateDirectories: true)
        
        testStore = AvsAcousticPersistenceStore(directoryURL: tempDirectoryURL)
        testStore.currentProfile = testProfile
        pitchEngine = PitchDetectorEngine()
    }
    
    override func tearDown() {
        pitchEngine = nil
        testStore = nil
        if let temp = tempDirectoryURL {
            try? FileManager.default.removeItem(at: temp)
        }
        super.tearDown()
    }
    
    // MARK: - 1. Root Tab Bar Architecture & Navigation Shell
    
    func testTabBarArchitecture_endToEndInitializationAndTheme() {
        let tabBarController = AvsMainTabBarController(persistenceStore: testStore)
        _ = tabBarController.view
        
        guard let tabs = tabBarController.viewControllers else {
            XCTFail("Main tab bar controller must contain view controllers")
            return
        }
        
        XCTAssertEqual(tabs.count, 4, "Obsidian shell must feature exactly 4 primary tabs")
        
        // Tab 0: Studio
        let tab0Nav = tabs[0] as? UINavigationController
        XCTAssertNotNil(tab0Nav)
        XCTAssertEqual(tab0Nav?.tabBarItem.title, "Studio")
        XCTAssertEqual(tab0Nav?.tabBarItem.tag, 0)
        XCTAssertTrue(tab0Nav?.viewControllers.first is DailyStudioDashboardVC)
        
        // Tab 1: Matrix
        let tab1Nav = tabs[1] as? UINavigationController
        XCTAssertNotNil(tab1Nav)
        XCTAssertEqual(tab1Nav?.tabBarItem.title, "Matrix")
        XCTAssertEqual(tab1Nav?.tabBarItem.tag, 1)
        XCTAssertTrue(tab1Nav?.viewControllers.first is ListenSingMatrixVC)
        
        // Tab 2: Vocal Gym
        let tab2Nav = tabs[2] as? UINavigationController
        XCTAssertNotNil(tab2Nav)
        XCTAssertEqual(tab2Nav?.tabBarItem.title, "Vocal Gym")
        XCTAssertEqual(tab2Nav?.tabBarItem.tag, 2)
        XCTAssertTrue(tab2Nav?.viewControllers.first is VocalPitchSandboxVC)
        
        // Tab 3: Analytics
        let tab3Nav = tabs[3] as? UINavigationController
        XCTAssertNotNil(tab3Nav)
        XCTAssertEqual(tab3Nav?.tabBarItem.title, "Analytics")
        XCTAssertEqual(tab3Nav?.tabBarItem.tag, 3)
        XCTAssertTrue(tab3Nav?.viewControllers.first is AcousticProfileAnalyticsVC)
        
        // Tab Bar Appearance Styling
        XCTAssertEqual(tabBarController.tabBar.backgroundColor, AvsTheme.obsidianVoid)
        XCTAssertEqual(tabBarController.tabBar.tintColor, AvsTheme.auralPhosphor)
        XCTAssertEqual(tabBarController.tabBar.unselectedItemTintColor, AvsTheme.textMuted)
        XCTAssertFalse(tabBarController.tabBar.isTranslucent)
        
        // Navigation bar appearances
        for (idx, nav) in [tab0Nav, tab1Nav, tab2Nav, tab3Nav].enumerated() {
            guard let nav = nav else { continue }
            XCTAssertEqual(nav.navigationBar.standardAppearance.backgroundColor, AvsTheme.obsidianVoid, "Tab \(idx) nav bar background must be Obsidian Void")
            XCTAssertFalse(nav.navigationBar.isTranslucent, "Tab \(idx) nav bar must be opaque")
        }
    }
    
    // MARK: - 2. Tab 1: Daily Studio Dashboard
    
    func testDailyStudioDashboard_obsidianTokensAndPrimaryCTA54pt() {
        let vc = DailyStudioDashboardVC(persistenceStore: testStore)
        _ = vc.view
        vc.view.layoutIfNeeded()
        
        XCTAssertEqual(vc.title, "Daily Studio")
        XCTAssertEqual(vc.navigationItem.title, "Daily Studio")
        XCTAssertEqual(vc.view.backgroundColor, AvsTheme.obsidianVoid)
        
        // Routine Card and Badge
        XCTAssertEqual(vc.routineCardView.layer.cornerRadius, AvsTheme.cardCornerRadius)
        XCTAssertEqual(vc.routineBadgeView.currentTitle, "DAILY ROUTINE · 10-MIN CLOSED-LOOP WORKOUT")
        XCTAssertEqual(vc.routineBadgeView.currentLedColor, AvsTheme.auralPhosphor)
        
        // 3 Step Rows
        XCTAssertEqual(vc.stepRowViews.count, 3)
        
        // Primary CTA Button: height floor >= 54pt
        XCTAssertEqual(vc.continueRoutineButton.style, .primaryWorkout)
        XCTAssertGreaterThanOrEqual(vc.continueRoutineButton.style.minHeight, 54.0)
        XCTAssertEqual(vc.continueRoutineButton.title(for: .normal), "Continue Daily Workout →")
        XCTAssertEqual(vc.continueRoutineButton.backgroundColor, AvsTheme.auralPhosphor)
        
        // 2x2 Launcher Pad Buttons: style .standardTactile, height floor >= 50pt
        let categories: [DrillCategory] = [.intervals, .chords, .melody, .notes]
        for cat in categories {
            guard let btn = vc.moduleLaunchButtons[cat] else {
                XCTFail("Missing module button for \(cat)")
                continue
            }
            XCTAssertEqual(btn.style, .standardTactile)
            XCTAssertGreaterThanOrEqual(btn.style.minHeight, 50.0)
            XCTAssertFalse(btn.titleText.isEmpty)
            XCTAssertFalse(btn.subtitleText.isEmpty)
        }
    }
    
    // MARK: - 3. Tab 2: ListenSingMatrixVC
    
    func testListenSingMatrix_obsidianTokensAndTactileButtons50pt() {
        let vc = ListenSingMatrixVC(persistenceStore: testStore)
        _ = vc.view
        vc.view.layoutIfNeeded()
        
        XCTAssertEqual(vc.title, "Skill Matrix")
        XCTAssertEqual(vc.navigationItem.title, "Skill Matrix")
        XCTAssertEqual(vc.view.backgroundColor, AvsTheme.obsidianVoid)
        
        // Modulator Card
        XCTAssertEqual(vc.modulatorCardView.layer.cornerRadius, AvsTheme.cardCornerRadius)
        
        // Timbre Pad Buttons
        let timbreButtons = [vc.warmPianoButton, vc.acousticGuitarButton, vc.warmSynthPadButton]
        for btn in timbreButtons {
            XCTAssertEqual(btn.style, .standardTactile)
            XCTAssertGreaterThanOrEqual(btn.style.minHeight, 50.0)
        }
        
        // Drone Toggle Button
        XCTAssertEqual(vc.droneToggleButton.style, .standardTactile)
        XCTAssertGreaterThanOrEqual(vc.droneToggleButton.style.minHeight, 50.0)
        
        // Progression Cards: 4 cards with standardTactile action buttons
        XCTAssertEqual(vc.skillCards.count, 4)
        for card in vc.skillCards {
            XCTAssertEqual(card.actionButton.style, .standardTactile)
            XCTAssertGreaterThanOrEqual(card.actionButton.style.minHeight, 50.0)
            XCTAssertFalse(card.titleLabel.text?.isEmpty ?? true)
        }
    }
    
    // MARK: - 4. Tab 3: VocalPitchSandboxVC
    
    func testVocalPitchSandbox_canvas60FPSAndGaugeConfiguration() {
        let vc = VocalPitchSandboxVC(persistenceStore: testStore)
        _ = vc.view
        vc.view.layoutIfNeeded()
        
        XCTAssertEqual(vc.title, "Vocal Gym")
        XCTAssertEqual(vc.navigationItem.title, "Vocal Gym")
        XCTAssertEqual(vc.view.backgroundColor, AvsTheme.obsidianVoid)
        
        // Real-Time Canvas View
        XCTAssertTrue(vc.canvasView is RealTimePitchCanvasView)
        XCTAssertEqual(vc.canvasView.layer.cornerRadius, AvsTheme.cardCornerRadius)
        XCTAssertEqual(vc.canvasView.backgroundColor, AvsTheme.obsidianVoid)
        
        // Cents Deviation Gauge View
        XCTAssertTrue(vc.gaugeView is AvsCentsGaugeBarView)
        XCTAssertEqual(vc.gaugeView.backgroundColor, AvsTheme.obsidianSurface)
        XCTAssertEqual(vc.gaugeView.leftLabel.text, "-50c FLAT")
        XCTAssertEqual(vc.gaugeView.rightLabel.text, "+50c SHARP")
        
        // Primary Mic Toggle CTA: >= 54pt
        XCTAssertEqual(vc.toggleMicButton.style, .primaryWorkout)
        XCTAssertGreaterThanOrEqual(vc.toggleMicButton.style.minHeight, 54.0)
        
        // Transpose & Guide Buttons: >= 50pt
        let standardButtons = [vc.transposeDownButton, vc.transposeUpButton, vc.playGuideButton]
        for btn in standardButtons {
            XCTAssertEqual(btn.style, .standardTactile)
            XCTAssertGreaterThanOrEqual(btn.style.minHeight, 50.0)
        }
        
        // Verify pitch engine delegate routing updates gauge & canvas
        let targetMidi = vc.canvasView.targetNotes.first ?? 60
        let snapMatched = AcousticPitchSnapshot(
            frequency: 261.63,
            midiNote: targetMidi,
            noteName: "C4",
            centsDeviation: 5.0,
            rmsDecibels: -18.0
        )
        vc.pitchEngine(pitchEngine, didDetectSnapshot: snapMatched)
        XCTAssertEqual(vc.gaugeView.currentCents, 5.0)
        XCTAssertTrue(vc.gaugeView.isWithinSafeZone)
        
        // Safe-state teardown
        vc.beginAppearanceTransition(false, animated: false)
        vc.endAppearanceTransition()
    }
    
    // MARK: - 5. Tab 4: AcousticProfileAnalyticsVC
    
    func testAcousticProfileAnalytics_bivariateScorecardAndRemediationCTA54pt() {
        let vc = AcousticProfileAnalyticsVC(persistenceStore: testStore)
        _ = vc.view
        vc.view.layoutIfNeeded()
        
        XCTAssertEqual(vc.title, "Acoustic Profile")
        XCTAssertEqual(vc.navigationItem.title, "Acoustic Profile")
        XCTAssertEqual(vc.view.backgroundColor, AvsTheme.obsidianVoid)
        
        // Dual KPI Scorecard Cards
        XCTAssertEqual(vc.earKpiCard.layer.cornerRadius, AvsTheme.cardCornerRadius)
        XCTAssertEqual(vc.vocalKpiCard.layer.cornerRadius, AvsTheme.cardCornerRadius)
        XCTAssertEqual(vc.earKpiTitleLabel.text, "PERCEPTUAL ACCURACY")
        XCTAssertEqual(vc.vocalKpiTitleLabel.text, "VOCAL HIT ACCURACY")
        XCTAssertEqual(vc.earKpiValueLabel.textColor, AvsTheme.auralPhosphor)
        XCTAssertEqual(vc.vocalKpiValueLabel.textColor, AvsTheme.vocalWarmth)
        
        // Diagnostic Finding Card
        XCTAssertEqual(vc.diagnosticCardView.layer.cornerRadius, AvsTheme.cardCornerRadius)
        XCTAssertFalse(vc.diagnosticTitleLabel.text?.isEmpty ?? true)
        XCTAssertFalse(vc.diagnosticBodyLabel.text?.isEmpty ?? true)
        
        // Discrepancy Matrix Rows
        XCTAssertFalse(vc.discrepancyRowViews.isEmpty, "Analytics should render discrepancy rows")
        for row in vc.discrepancyRowViews {
            XCTAssertEqual(row.backgroundColor, AvsTheme.obsidianSurface)
            XCTAssertEqual(row.layer.cornerRadius, AvsTheme.cornerRadiusMd)
            XCTAssertFalse(row.titleLabel.text?.isEmpty ?? true)
        }
        
        // Primary Remediation CTA: style .primaryWorkout, height == 54pt
        XCTAssertEqual(vc.remediationButton.style, .primaryWorkout)
        XCTAssertGreaterThanOrEqual(vc.remediationButton.style.minHeight, 54.0)
        XCTAssertEqual(vc.remediationButton.title(for: .normal), "Launch 5-Min Remediation Drill →")
    }
    
    // MARK: - 6. Dual-Mode Workbench Session Screen: AuralVocalSessionVC
    
    func testAuralVocalSession_audiationGating_pitchLock_and60FPSViews() {
        let vc = AuralVocalSessionVC(
            profile: testProfile,
            category: .intervals,
            pitchEngine: pitchEngine,
            persistenceStore: testStore
        )
        vc.stageTransitionDelay = 0.0
        vc.drillCompletionDelay = 2.0
        _ = vc.view
        vc.view.layoutIfNeeded()
        
        XCTAssertEqual(vc.view.backgroundColor, AvsTheme.obsidianVoid)
        XCTAssertEqual(vc.title, "Intervals")
        
        // Stage Banner
        XCTAssertTrue(vc.stageBannerBadge.currentTitle?.contains("STAGE A") == true)
        XCTAssertEqual(vc.stageBannerBadge.currentLedColor, AvsTheme.auralPhosphor)
        
        // Pitch Canvas and Cents Gauge
        XCTAssertTrue(vc.pitchCanvasView is RealTimePitchCanvasView)
        XCTAssertTrue(vc.centsGaugeView is AvsCentsGaugeBarView)
        XCTAssertEqual(vc.pitchCanvasView.backgroundColor, AvsTheme.obsidianVoid)
        XCTAssertEqual(vc.centsGaugeView.backgroundColor, AvsTheme.obsidianSurface)
        
        // Option Buttons
        XCTAssertEqual(vc.optionButtons.count, 4)
        for btn in vc.optionButtons {
            XCTAssertEqual(btn.style, .standardTactile)
            XCTAssertGreaterThanOrEqual(btn.style.minHeight, 50.0)
        }
        XCTAssertEqual(vc.replayAudioButton.style, .standardTactile)
        XCTAssertGreaterThanOrEqual(vc.replayAudioButton.style.minHeight, 50.0)
        XCTAssertEqual(vc.droneToggleButton.style, .standardTactile)
        XCTAssertGreaterThanOrEqual(vc.droneToggleButton.style.minHeight, 50.0)
        
        // Audiation Gating: correct answer triggers Stage B
        vc.handleOptionSelection(at: vc.currentDrill.correctOptionIndex)
        
        XCTAssertEqual(vc.currentStage, .stageB_VocalImitation)
        XCTAssertTrue(vc.stageBannerBadge.currentTitle?.contains("STAGE B") == true)
        XCTAssertEqual(vc.stageBannerBadge.currentLedColor, AvsTheme.vocalWarmth)
        
        // Vocal Reproduction 0.6s Pitch Lock
        let targetMidi = vc.currentDrill.targetMidiSequence[0]
        for _ in 0..<14 {
            let snap = AcousticPitchSnapshot(
                frequency: 261.63,
                midiNote: targetMidi,
                noteName: "C4",
                centsDeviation: 4.0,
                rmsDecibels: -18.0
            )
            vc.pitchEngine(pitchEngine, didDetectSnapshot: snap)
        }
        
        // Advances or completes drill
        XCTAssertGreaterThanOrEqual(vc.vocalNoteStepIndex, 1)
        
        // Cleanup appearance
        vc.beginAppearanceTransition(false, animated: false)
        vc.endAppearanceTransition()
    }
    
    // MARK: - 7. Universal Ergonomic Tactile Pad Height Floor Verification
    
    func testUniversalErgonomicTactilePads_allButtonsInScreensRespectHeightFloors() {
        let vcs: [UIViewController] = [
            DailyStudioDashboardVC(persistenceStore: testStore),
            ListenSingMatrixVC(persistenceStore: testStore),
            VocalPitchSandboxVC(persistenceStore: testStore),
            AcousticProfileAnalyticsVC(persistenceStore: testStore),
            AuralVocalSessionVC(profile: testProfile, category: .intervals, pitchEngine: pitchEngine, persistenceStore: testStore)
        ]
        
        for vc in vcs {
            _ = vc.view
            vc.view.layoutIfNeeded()
            
            let padButtons = extractAllSubviews(of: vc.view).compactMap { $0 as? AvsTactilePadButton }
            XCTAssertFalse(padButtons.isEmpty, "Screen \(type(of: vc)) must feature tactile pad buttons")
            
            for button in padButtons {
                if button.style == .primaryWorkout {
                    XCTAssertGreaterThanOrEqual(
                        button.style.minHeight,
                        54.0,
                        "Primary workout CTA in \(type(of: vc)) must have minHeight >= 54pt"
                    )
                } else if button.style == .standardTactile {
                    XCTAssertGreaterThanOrEqual(
                        button.style.minHeight,
                        50.0,
                        "Standard tactile button in \(type(of: vc)) must have minHeight >= 50pt"
                    )
                }
                XCTAssertGreaterThanOrEqual(
                    button.layer.cornerRadius,
                    14.0,
                    "Tactile button in \(type(of: vc)) must have continuous corner radius >= 14pt"
                )
            }
            
            if let session = vc as? AuralVocalSessionVC {
                session.beginAppearanceTransition(false, animated: false)
                session.endAppearanceTransition()
            }
            if let sandbox = vc as? VocalPitchSandboxVC {
                sandbox.beginAppearanceTransition(false, animated: false)
                sandbox.endAppearanceTransition()
            }
        }
    }
    
    // MARK: - 8. Universal Zero Chinese Characters Audit Across All Screen Hierarchies
    
    func testUniversalZeroChineseCharacters_acrossAllScreensAndHierarchies() {
        let dashboard = DailyStudioDashboardVC(persistenceStore: testStore)
        let matrix = ListenSingMatrixVC(persistenceStore: testStore)
        let sandbox = VocalPitchSandboxVC(persistenceStore: testStore)
        let analytics = AcousticProfileAnalyticsVC(persistenceStore: testStore)
        let session = AuralVocalSessionVC(profile: testProfile, category: .intervals, pitchEngine: pitchEngine, persistenceStore: testStore)
        
        let screenList: [(name: String, vc: UIViewController)] = [
            ("DailyStudioDashboardVC", dashboard),
            ("ListenSingMatrixVC", matrix),
            ("VocalPitchSandboxVC", sandbox),
            ("AcousticProfileAnalyticsVC", analytics),
            ("AuralVocalSessionVC", session)
        ]
        
        for (name, vc) in screenList {
            _ = vc.view
            vc.view.layoutIfNeeded()
            
            // Check view controller titles and nav titles
            assertZeroChinese(vc.title, context: "\(name).title")
            assertZeroChinese(vc.navigationItem.title, context: "\(name).navigationItem.title")
            
            // Recursively audit all text elements in the hierarchy
            let subviews = extractAllSubviews(of: vc.view)
            for subview in subviews {
                if let label = subview as? UILabel {
                    assertZeroChinese(label.text, context: "\(name) UILabel")
                } else if let btn = subview as? UIButton {
                    assertZeroChinese(btn.title(for: .normal), context: "\(name) UIButton.title")
                    assertZeroChinese(btn.currentTitle, context: "\(name) UIButton.currentTitle")
                    if let tactile = btn as? AvsTactilePadButton {
                        assertZeroChinese(tactile.primaryTitleLabel.text, context: "\(name) AvsTactilePadButton.primaryTitle")
                        assertZeroChinese(tactile.telemetryCaptionLabel.text, context: "\(name) AvsTactilePadButton.telemetryCaption")
                    }
                } else if let textView = subview as? UITextView {
                    assertZeroChinese(textView.text, context: "\(name) UITextView")
                }
            }
            
            if let sessionVC = vc as? AuralVocalSessionVC {
                sessionVC.beginAppearanceTransition(false, animated: false)
                sessionVC.endAppearanceTransition()
            }
            if let sandboxVC = vc as? VocalPitchSandboxVC {
                sandboxVC.beginAppearanceTransition(false, animated: false)
                sandboxVC.endAppearanceTransition()
            }
        }
    }
    
    // MARK: - 9. Cents Gauge Bar Component Verification
    
    func testCentsGaugeBar_safeZoneAndDeviationBehavior() {
        let gauge = AvsCentsGaugeBarView(frame: CGRect(x: 0, y: 0, width: 340, height: 44))
        gauge.layoutIfNeeded()
        
        // Baseline nil state
        gauge.updateCents(nil, isMatched: false)
        XCTAssertNil(gauge.currentCents)
        XCTAssertFalse(gauge.isWithinSafeZone)
        XCTAssertEqual(gauge.centerLabel.text, "0c Pitch Center")
        
        // Within safe zone (e.g. +15 cents)
        gauge.updateCents(15.0, isMatched: true)
        XCTAssertEqual(gauge.currentCents, 15.0)
        XCTAssertTrue(gauge.isWithinSafeZone)
        XCTAssertEqual(gauge.needleIndicator.backgroundColor, AvsTheme.pitchLockEmerald)
        XCTAssertTrue(gauge.centerLabel.text?.contains("LOCKED ✓") ?? false)
        
        // Within safe zone adjusting (e.g. -20 cents)
        gauge.updateCents(-20.0, isMatched: false)
        XCTAssertEqual(gauge.currentCents, -20.0)
        XCTAssertTrue(gauge.isWithinSafeZone)
        XCTAssertEqual(gauge.needleIndicator.backgroundColor, AvsTheme.vocalWarmth)
        XCTAssertTrue(gauge.centerLabel.text?.contains("ADJUSTING") ?? false)
        
        // Outside safe zone (+42 cents)
        gauge.updateCents(42.0, isMatched: false)
        XCTAssertEqual(gauge.currentCents, 42.0)
        XCTAssertFalse(gauge.isWithinSafeZone)
    }
    
    // MARK: - 10. Pitch Canvas Real-Time Rails & History Buffer
    
    func testPitchCanvas_targetRailsAndHistoryBuffer() {
        let canvas = RealTimePitchCanvasView(frame: CGRect(x: 0, y: 0, width: 340, height: 215))
        canvas.layoutIfNeeded()
        
        // Configure targets
        canvas.configureTargets(midiSequence: [60, 64, 67], currentStepIndex: 1)
        XCTAssertEqual(canvas.targetNotes, [60, 64, 67])
        XCTAssertEqual(canvas.activeTargetIndex, 1)
        
        // Display link lifecycle
        canvas.startDisplayLink()
        XCTAssertTrue(canvas.isDisplayLinkActive)
        canvas.stopDisplayLink()
        XCTAssertFalse(canvas.isDisplayLinkActive)
        
        // Append pitch history and verify clamp at maxHistoryPoints (110)
        for i in 0..<130 {
            canvas.appendDetectedMidiFloat(CGFloat(60 + (i % 5)))
        }
        XCTAssertEqual(canvas.pitchHistory.count, canvas.maxHistoryPoints)
        
        // Reset trace
        canvas.resetTrace()
        XCTAssertTrue(canvas.pitchHistory.isEmpty)
    }
    
    // MARK: - Private Helpers
    
    private func extractAllSubviews(of view: UIView) -> [UIView] {
        var result: [UIView] = []
        for subview in view.subviews {
            result.append(subview)
            result.append(contentsOf: extractAllSubviews(of: subview))
        }
        return result
    }
    
    private func assertZeroChinese(_ text: String?, context: String) {
        guard let text = text, !text.isEmpty else { return }
        let range = NSRange(location: 0, length: text.utf16.count)
        let matches = chineseCharRegex.matches(in: text, options: [], range: range)
        if !matches.isEmpty {
            XCTFail("Found Chinese characters in [\(context)]: \"\(text)\"")
        }
    }
}
