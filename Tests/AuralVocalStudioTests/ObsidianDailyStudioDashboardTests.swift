import XCTest
import UIKit
@testable import AuralVocalStudio

final class ObsidianDailyStudioDashboardTests: XCTestCase {
    
    private var tempDirectoryURL: URL!
    private var testStore: AvsAcousticPersistenceStore!
    
    override func setUp() {
        super.setUp()
        tempDirectoryURL = FileManager.default.temporaryDirectory
            .appendingPathComponent("AVS_ObsidianDashboard_Tests_\(UUID().uuidString)")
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
    
    // MARK: - 1. English Localization & Navigation Titles
    
    func testDashboard_pureEnglishLocalization_andNavigationTitle() {
        let vc = DailyStudioDashboardVC(persistenceStore: testStore)
        _ = vc.view
        
        // Navigation and screen title
        XCTAssertEqual(vc.title, "Daily Studio", "Screen title must match Obsidian English specification")
        XCTAssertEqual(vc.navigationItem.title, "Daily Studio", "Navigation title must match Obsidian English specification")
        XCTAssertEqual(vc.view.backgroundColor, AvsTheme.obsidianVoid, "Canvas background must be Obsidian Void (L0)")
        
        // Section headers & badge copy
        XCTAssertEqual(vc.modulesHeaderLabel.text, "CORE DUAL-MODE MODULES")
        XCTAssertEqual(vc.modulesHeaderLabel.font, AvsTheme.subheadlineFont, "Section header must use SF Pro subheadline font")
        XCTAssertFalse(vc.modulesHeaderLabel.font.fontDescriptor.symbolicTraits.contains(.traitMonoSpace), "Section header must be SF Pro, not monospaced")
        XCTAssertEqual(vc.routineBadgeView.currentTitle, "DAILY ROUTINE · 10-MIN CLOSED-LOOP WORKOUT")
        
        // 3 Step Rows
        XCTAssertEqual(vc.stepRowViews.count, 3)
        XCTAssertEqual(vc.stepRowViews[0].titleLabel.text, "01. Vocal Warm-Up: 5-Tone Siren (2 min)")
        XCTAssertEqual(vc.stepRowViews[1].titleLabel.text, "02. Interval Construction: M3 & P5 Listen & Sing (4 min)")
        XCTAssertEqual(vc.stepRowViews[2].titleLabel.text, "03. Melodic Solfège: 4-Note Dictation & Echo (4 min)")
        
        // Primary CTA Button
        XCTAssertEqual(vc.continueRoutineButton.title(for: .normal), "Continue Daily Workout →")
        
        // 2x2 Launcher Pad Grid Copy
        let intervals = vc.moduleLaunchButtons[.intervals]
        XCTAssertEqual(intervals?.titleText, "INTERVALS")
        XCTAssertEqual(intervals?.subtitleText, "Identify Distance + Sing Root & Peak")
        XCTAssertEqual(intervals?.telemetryText, "Ear 91% · ±8c")
        
        let chords = vc.moduleLaunchButtons[.chords]
        XCTAssertEqual(chords?.titleText, "CHORDS")
        XCTAssertEqual(chords?.subtitleText, "Identify Quality + Vocal Arpeggio")
        XCTAssertEqual(chords?.telemetryText, "Ear 84% · ±14c")
        
        let melody = vc.moduleLaunchButtons[.melody]
        XCTAssertEqual(melody?.titleText, "MELODY")
        XCTAssertEqual(melody?.subtitleText, "7-Key Dictation + Phrase Echo")
        XCTAssertEqual(melody?.telemetryText, "Ear 79% · ±16c")
        
        let notes = vc.moduleLaunchButtons[.notes]
        XCTAssertEqual(notes?.titleText, "NOTES")
        XCTAssertEqual(notes?.subtitleText, "Cello Drone + Scale Degree Lock")
        XCTAssertEqual(notes?.telemetryText, "Ear 95% · ±6c")
    }
    
    // MARK: - 2. Top Telemetry Plaque (AvsObsidianCardView & 50pt Recalibrate Button)
    
    func testTopTelemetryPlaque_isObsidianCardView_with50ptRecalibrateButton() {
        let vc = DailyStudioDashboardVC(persistenceStore: testStore)
        _ = vc.view
        
        // Must be AvsObsidianCardView
        XCTAssertTrue(vc.telemetryPlaqueView is AvsObsidianCardView, "Telemetry plaque must be upgraded to AvsObsidianCardView")
        XCTAssertEqual(vc.telemetryPlaqueView.layer.cornerRadius, AvsTheme.cardCornerRadius)
        
        // Recalibrate button height must be 50pt
        let heightConstraint = vc.recalibrateButton.constraints.first { $0.firstAttribute == .height }
        XCTAssertNotNil(heightConstraint, "recalibrateButton must define an explicit height constraint")
        XCTAssertEqual(heightConstraint?.constant, 50.0, "recalibrateButton height constraint must be exactly 50pt")
        
        // If AvsTactilePadButton, verify style
        if let tactileBtn = vc.recalibrateButton as? AvsTactilePadButton {
            XCTAssertEqual(tactileBtn.style, .standardTactile)
            XCTAssertEqual(tactileBtn.backgroundColor, AvsTheme.obsidianElevated)
            XCTAssertEqual(tactileBtn.primaryTitleLabel.font, AvsTheme.subheadlineFont, "Recalibrate button title must use AvsTheme.subheadlineFont token")
        }
        
        XCTAssertEqual(vc.recalibrateButton.title(for: .normal), "Recalibrate")
    }
    
    // MARK: - 3. Daily Routine Card (AvsObsidianCardView & 54pt Primary CTA)
    
    func testDailyRoutineCard_isObsidianCardView_with54ptPrimaryCta() {
        let vc = DailyStudioDashboardVC(persistenceStore: testStore)
        _ = vc.view
        
        // Must be AvsObsidianCardView
        XCTAssertTrue(vc.routineCardView is AvsObsidianCardView, "Routine card must be upgraded to AvsObsidianCardView")
        XCTAssertEqual(vc.routineCardView.layer.cornerRadius, AvsTheme.cardCornerRadius)
        
        // Primary CTA Button height must be 54pt
        let heightConstraint = vc.continueRoutineButton.constraints.first { $0.firstAttribute == .height }
        XCTAssertNotNil(heightConstraint, "continueRoutineButton must define an explicit height constraint")
        XCTAssertEqual(heightConstraint?.constant, 54.0, "continueRoutineButton height constraint must be exactly 54pt")
        
        // Check primary CTA styling
        XCTAssertEqual(vc.continueRoutineButton.title(for: .normal), "Continue Daily Workout →")
        XCTAssertEqual(vc.continueRoutineButton.backgroundColor, AvsTheme.auralPhosphor)
        
        if let tactileBtn = vc.continueRoutineButton as? AvsTactilePadButton {
            XCTAssertEqual(tactileBtn.style, .primaryWorkout)
        }
    }
    
    // MARK: - 4. 2x2 Launcher Pad Grid (100pt Tactile Pads & Monospaced Telemetry)
    
    func testLauncherPadGrid_twoColumnLayout_100ptPads_withTactileColorsAndTelemetry() {
        let vc = DailyStudioDashboardVC(persistenceStore: testStore)
        _ = vc.view
        
        XCTAssertEqual(vc.moduleLaunchButtons.count, 4)
        
        for category in DrillCategory.allCases {
            guard let button = vc.moduleLaunchButtons[category] else {
                XCTFail("Missing launcher button for category: \(category)")
                continue
            }
            
            // Must inherit from AvsTactilePadButton (eliminating duplicated spring/haptics code)
            XCTAssertTrue(button is AvsTactilePadButton, "AvsModuleLauncherPadButton must inherit from AvsTactilePadButton")
            
            // Name label typography token
            XCTAssertEqual(button.nameLabel.font, AvsTheme.headlineFont, "nameLabel must use AvsTheme.headlineFont token")
            
            // 100pt height constraint
            let heightConstraint = button.constraints.first { $0.firstAttribute == .height }
            XCTAssertNotNil(heightConstraint, "Launcher button for \(category) must have height constraint")
            XCTAssertEqual(heightConstraint?.constant, 100.0, "Launcher pad height must be 100pt")
            
            // Tactile elevation appearance (#1A1D24 resting, 14pt continuous corner radius)
            XCTAssertEqual(button.backgroundColor, AvsTheme.obsidianElevated)
            XCTAssertEqual(button.layer.cornerRadius, AvsTheme.cornerRadiusMd)
            XCTAssertEqual(button.layer.borderWidth, 0.5)
            
            // Highlighted state shifts to #242834
            button.isHighlighted = true
            XCTAssertEqual(button.backgroundColor, AvsTheme.obsidianPressed)
            button.isHighlighted = false
            XCTAssertEqual(button.backgroundColor, AvsTheme.obsidianElevated)
            
            // Monospaced telemetry tags with Aural Phosphor color
            XCTAssertEqual(button.telemetryLabelView.textColor, AvsTheme.auralPhosphor)
            XCTAssertTrue(button.telemetryLabelView.font.fontDescriptor.symbolicTraits.contains(.traitMonoSpace))
        }
    }
    
    // MARK: - 5. Ergonomic Touch Gutters (>= 10pt)
    
    func testInteractiveTouchGutters_meetOrExceedTenPoints() {
        let vc = DailyStudioDashboardVC(persistenceStore: testStore)
        let window = UIWindow(frame: CGRect(x: 0, y: 0, width: 390, height: 844))
        window.rootViewController = vc
        window.makeKeyAndVisible()
        vc.view.layoutIfNeeded()
        
        // 1. Top plaque recalibrateButton has >= 10pt horizontal space to trailing edge
        let plaqueFrame = vc.telemetryPlaqueView.frame
        let recalibrateFrame = vc.recalibrateButton.convert(vc.recalibrateButton.bounds, to: vc.telemetryPlaqueView)
        let plaqueTrailingGutter = plaqueFrame.width - recalibrateFrame.maxX
        XCTAssertGreaterThanOrEqual(plaqueTrailingGutter, 10.0, "Recalibrate button trailing gutter must be >= 10pt")
        
        // 2. Plaque to routine card separation >= 10pt
        let plaqueToRoutineGutter = vc.routineCardView.frame.minY - vc.telemetryPlaqueView.frame.maxY
        XCTAssertGreaterThanOrEqual(plaqueToRoutineGutter, 10.0, "Plaque to routine card spacing must be >= 10pt")
        
        // 3. Routine card to modules header >= 10pt
        let routineToHeaderGutter = vc.modulesHeaderLabel.frame.minY - vc.routineCardView.frame.maxY
        XCTAssertGreaterThanOrEqual(routineToHeaderGutter, 10.0, "Routine card to modules header spacing must be >= 10pt")
        
        // 4. Horizontal gutter between 2x2 launcher buttons in Row 1 >= 10pt
        guard let intervalsBtn = vc.moduleLaunchButtons[.intervals],
              let chordsBtn = vc.moduleLaunchButtons[.chords],
              let melodyBtn = vc.moduleLaunchButtons[.melody],
              let notesBtn = vc.moduleLaunchButtons[.notes] else {
            XCTFail("Missing module launcher buttons")
            return
        }
        
        let intervalsFrame = intervalsBtn.convert(intervalsBtn.bounds, to: vc.view)
        let chordsFrame = chordsBtn.convert(chordsBtn.bounds, to: vc.view)
        let melodyFrame = melodyBtn.convert(melodyBtn.bounds, to: vc.view)
        let notesFrame = notesBtn.convert(notesBtn.bounds, to: vc.view)
        
        let row1Gutter = chordsFrame.minX - intervalsFrame.maxX
        XCTAssertGreaterThanOrEqual(row1Gutter, 10.0, "Row 1 horizontal button gutter must be >= 10pt")
        
        // 5. Horizontal gutter between 2x2 launcher buttons in Row 2 >= 10pt
        let row2Gutter = notesFrame.minX - melodyFrame.maxX
        XCTAssertGreaterThanOrEqual(row2Gutter, 10.0, "Row 2 horizontal button gutter must be >= 10pt")
        
        // 6. Vertical gutter between Row 1 and Row 2 >= 10pt
        let row1ToRow2Gutter = melodyFrame.minY - intervalsFrame.maxY
        XCTAssertGreaterThanOrEqual(row1ToRow2Gutter, 10.0, "Vertical launcher row gutter must be >= 10pt")
    }
    
    // MARK: - 6. ModulePadConfig Architecture
    
    func testModulePadConfig_bundlesParameters_andAvoidsDataClump() {
        let config = ModulePadConfig(
            category: .intervals,
            index: "01",
            iconName: "arrow.up.and.down.and.sparkles",
            title: "INTERVALS",
            subtitle: "Identify Distance + Sing Root & Peak",
            telemetry: "Ear 91% · ±8c"
        )
        
        let button = AvsModuleLauncherPadButton(config: config)
        XCTAssertEqual(button.category, .intervals)
        XCTAssertEqual(button.indexText, "01")
        XCTAssertEqual(button.titleText, "INTERVALS")
        XCTAssertEqual(button.subtitleText, "Identify Distance + Sing Root & Peak")
        XCTAssertEqual(button.telemetryText, "Ear 91% · ±8c")
        XCTAssertTrue(button is AvsTactilePadButton)
    }
    
    // MARK: - 7. Interactive Actions & Navigation Routing
    
    func testDashboard_interactiveActions_behaveCorrectly() {
        let vc = DailyStudioDashboardVC(persistenceStore: testStore)
        let nav = UINavigationController(rootViewController: vc)
        _ = nav.view
        _ = vc.view
        
        // Continue Daily Workout -> pushes Intervals session
        vc.continueRoutineButton.sendActions(for: .touchUpInside)
        guard let pushed = nav.topViewController as? AuralVocalSessionVC else {
            XCTFail("Tapping Continue Daily Workout must push AuralVocalSessionVC")
            return
        }
        XCTAssertEqual(pushed.activeCategory, .intervals)
        nav.popViewController(animated: false)
        
        // Module launchers push respective sessions
        for category in DrillCategory.allCases {
            guard let btn = vc.moduleLaunchButtons[category] else {
                XCTFail("Missing button for \(category)")
                continue
            }
            btn.sendActions(for: .touchUpInside)
            guard let sessionVC = nav.topViewController as? AuralVocalSessionVC else {
                XCTFail("Launcher for \(category) must push AuralVocalSessionVC")
                continue
            }
            XCTAssertEqual(sessionVC.activeCategory, category)
            nav.popViewController(animated: false)
        }
    }
}
