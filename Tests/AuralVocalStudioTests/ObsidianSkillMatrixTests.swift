import XCTest
import UIKit
@testable import AuralVocalStudio

final class ObsidianSkillMatrixTests: XCTestCase {
    
    private var tempDirectoryURL: URL!
    private var testStore: AvsAcousticPersistenceStore!
    private var pitchEngine: PitchDetectorEngine!
    
    override func setUp() {
        super.setUp()
        tempDirectoryURL = FileManager.default.temporaryDirectory
            .appendingPathComponent("AVS_ObsidianSkillMatrix_Tests_\(UUID().uuidString)")
        try? FileManager.default.createDirectory(at: tempDirectoryURL, withIntermediateDirectories: true)
        testStore = AvsAcousticPersistenceStore(directoryURL: tempDirectoryURL)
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
    
    // MARK: - 1. English Localization & Screen Titles
    
    func testSkillMatrix_englishLocalization_andNavigationTitle() {
        let matrixVC = ListenSingMatrixVC(persistenceStore: testStore, pitchEngine: pitchEngine)
        _ = matrixVC.view
        
        XCTAssertEqual(matrixVC.title, "Skill Matrix", "Screen title must be 'Skill Matrix'")
        XCTAssertEqual(matrixVC.navigationItem.title, "Skill Matrix", "Navigation title must be 'Skill Matrix'")
        XCTAssertEqual(matrixVC.view.backgroundColor, AvsTheme.obsidianVoid, "Background color must be Obsidian Void (L0)")
    }
    
    // MARK: - 2. Synthesizer Timbre Modulation Panel
    
    func testSynthesizerTimbrePanel_isObsidianCard_withoutCornerScrews() {
        let matrixVC = ListenSingMatrixVC(persistenceStore: testStore, pitchEngine: pitchEngine)
        _ = matrixVC.view
        
        XCTAssertTrue(matrixVC.modulatorCardView is AvsObsidianCardView, "Synthesizer panel must use AvsObsidianCardView")
        XCTAssertEqual(matrixVC.modulatorCardView.layer.cornerRadius, AvsTheme.cardCornerRadius)
        XCTAssertEqual(matrixVC.modulatorCardView.layer.cornerCurve, .continuous)
        XCTAssertEqual(matrixVC.timbreHeaderLabel.text, "ACOUSTIC SYNTHESIZER ENGINE")
        XCTAssertEqual(matrixVC.timbreHeaderLabel.font, AvsTheme.subheadlineFont)
    }
    
    func testSynthesizerTimbrePanel_instrumentButtons_meetTactilePadFloor() {
        let matrixVC = ListenSingMatrixVC(persistenceStore: testStore, pitchEngine: pitchEngine)
        _ = matrixVC.view
        
        let buttons = matrixVC.timbreButtons
        XCTAssertEqual(buttons.count, 3, "Must provide 3 instrument selection buttons")
        
        // Button titles
        XCTAssertEqual(buttons[0].primaryTitleLabel.text, "Warm Piano")
        XCTAssertEqual(buttons[1].primaryTitleLabel.text, "Acoustic Guitar")
        XCTAssertEqual(buttons[2].primaryTitleLabel.text, "Warm Synth Pad")
        
        // Height >= 50pt
        for button in buttons {
            let heightConstraint = button.constraints.first { $0.firstAttribute == .height }
            let constant = heightConstraint?.constant ?? button.frame.height
            XCTAssertGreaterThanOrEqual(constant, 50.0, "Instrument button must meet >= 50pt tactile pad floor")
        }
        
        // Default timbre is Warm Piano
        XCTAssertEqual(matrixVC.pitchEngine.activeTimbre, .warmElectricPiano)
        
        // Tap Acoustic Guitar
        buttons[1].sendActions(for: .touchUpInside)
        XCTAssertEqual(matrixVC.pitchEngine.activeTimbre, .acousticGuitar)
        XCTAssertEqual(matrixVC.timbreSegment.selectedSegmentIndex, 1)
        
        // Tap Warm Synth Pad
        buttons[2].sendActions(for: .touchUpInside)
        XCTAssertEqual(matrixVC.pitchEngine.activeTimbre, .warmSynthPad)
        XCTAssertEqual(matrixVC.timbreSegment.selectedSegmentIndex, 2)
        
        // Tap Warm Piano
        buttons[0].sendActions(for: .touchUpInside)
        XCTAssertEqual(matrixVC.pitchEngine.activeTimbre, .warmElectricPiano)
        XCTAssertEqual(matrixVC.timbreSegment.selectedSegmentIndex, 0)
    }
    
    func testCelloTonicDroneToggle_meetsTactilePadFloor_andTogglesEngine() {
        let matrixVC = ListenSingMatrixVC(persistenceStore: testStore, pitchEngine: pitchEngine)
        _ = matrixVC.view
        
        let droneButton = matrixVC.droneToggleButton
        let heightConstraint = droneButton.constraints.first { $0.firstAttribute == .height }
        let heightVal = heightConstraint?.constant ?? droneButton.frame.height
        XCTAssertGreaterThanOrEqual(heightVal, 50.0, "Cello Drone toggle must be >= 50pt height")
        
        // Initial state
        XCTAssertEqual(droneButton.title(for: .normal), "Cello Drone: Off ○")
        XCTAssertEqual(droneButton.primaryTitleLabel.text, "Cello Drone: Off ○")
        
        // Tap to enable
        droneButton.sendActions(for: .touchUpInside)
        XCTAssertEqual(droneButton.title(for: .normal), "Cello Drone: On ●")
        XCTAssertEqual(droneButton.primaryTitleLabel.text, "Cello Drone: On ●")
        XCTAssertEqual(droneButton.primaryTitleLabel.textColor, AvsTheme.auralPhosphor)
        XCTAssertEqual(droneButton.titleColor(for: .normal), AvsTheme.auralPhosphor)
        
        // Tap to disable
        droneButton.sendActions(for: .touchUpInside)
        XCTAssertEqual(droneButton.title(for: .normal), "Cello Drone: Off ○")
        XCTAssertEqual(droneButton.primaryTitleLabel.text, "Cello Drone: Off ○")
    }
    
    func testRangeReadout_telemetryFormatting_andFont() {
        let matrixVC = ListenSingMatrixVC(persistenceStore: testStore, pitchEngine: pitchEngine)
        _ = matrixVC.view
        
        let profile = testStore.currentProfile
        let low = AcousticMath.noteName(forMidi: profile.lowestMidi)
        let high = AcousticMath.noteName(forMidi: profile.highestMidi)
        let expected = "Range: \(low) – \(high)"
        
        XCTAssertEqual(matrixVC.rangeReadoutLabel.text, expected)
        XCTAssertEqual(matrixVC.rangeReadoutLabel.font, AvsTheme.telemetryMonoFont)
        XCTAssertEqual(matrixVC.rangeReadoutLabel.textColor, AvsTheme.auralPhosphor)
    }
    
    // MARK: - 3. 4-Category Segment
    
    func testCategorySegment_fourCategories_and50ptHeight() {
        let matrixVC = ListenSingMatrixVC(persistenceStore: testStore, pitchEngine: pitchEngine)
        _ = matrixVC.view
        
        XCTAssertEqual(matrixVC.categorySegment.numberOfSegments, 4)
        XCTAssertEqual(matrixVC.categorySegment.titleForSegment(at: 0), "01. Intervals")
        XCTAssertEqual(matrixVC.categorySegment.titleForSegment(at: 1), "02. Chords")
        XCTAssertEqual(matrixVC.categorySegment.titleForSegment(at: 2), "03. Melody")
        XCTAssertEqual(matrixVC.categorySegment.titleForSegment(at: 3), "04. Notes")
        
        let heightConstraint = matrixVC.categorySegment.constraints.first { $0.firstAttribute == .height }
        XCTAssertNotNil(heightConstraint)
        XCTAssertGreaterThanOrEqual(heightConstraint?.constant ?? 0, 50.0, "Category segment must satisfy >= 50pt height")
    }
    
    // MARK: - 4. Skill Progression Tree Cards
    
    func testSkillProgressionCards_obsidianCards_withContinuousCurvature() {
        let matrixVC = ListenSingMatrixVC(persistenceStore: testStore, pitchEngine: pitchEngine)
        _ = matrixVC.view
        
        let cards = matrixVC.skillCards
        XCTAssertEqual(cards.count, 4, "Must render 4 progression tree cards")
        
        for card in cards {
            XCTAssertTrue(card is AvsObsidianCardView, "Each skill node card must inherit from AvsObsidianCardView")
            XCTAssertEqual(card.layer.cornerRadius, AvsTheme.cardCornerRadius)
            XCTAssertEqual(card.layer.cornerCurve, .continuous)
        }
    }
    
    func testSkillProgressionCards_statusIndicatorsAndColors() {
        let matrixVC = ListenSingMatrixVC(persistenceStore: testStore, pitchEngine: pitchEngine)
        _ = matrixVC.view
        
        let cards = matrixVC.skillCards
        XCTAssertEqual(cards.count, 4)
        
        // Node 01: Mastered 100% ✓ (Pitch Lock Emerald)
        XCTAssertEqual(cards[0].statusBadgeLabel.text, "Mastered 100% ✓")
        XCTAssertEqual(cards[0].statusBadgeLabel.textColor, AvsTheme.pitchLockEmerald)
        XCTAssertEqual(cards[0].model?.status, .mastered)
        XCTAssertTrue(cards[0].actionButton.isEnabled)
        
        // Node 02: Mastered 100% ✓ (Pitch Lock Emerald)
        XCTAssertEqual(cards[1].statusBadgeLabel.text, "Mastered 100% ✓")
        XCTAssertEqual(cards[1].statusBadgeLabel.textColor, AvsTheme.pitchLockEmerald)
        XCTAssertEqual(cards[1].model?.status, .mastered)
        XCTAssertTrue(cards[1].actionButton.isEnabled)
        
        // Node 03: Active (Aural Phosphor)
        XCTAssertEqual(cards[2].statusBadgeLabel.text, "Active")
        XCTAssertEqual(cards[2].statusBadgeLabel.textColor, AvsTheme.auralPhosphor)
        XCTAssertEqual(cards[2].model?.status, .active)
        XCTAssertTrue(cards[2].actionButton.isEnabled)
        
        // Node 04: Locked 🔒 (Muted Graphite)
        XCTAssertEqual(cards[3].statusBadgeLabel.text, "Locked 🔒")
        XCTAssertEqual(cards[3].statusBadgeLabel.textColor, AvsTheme.textMuted)
        XCTAssertEqual(cards[3].model?.status, .locked)
        XCTAssertFalse(cards[3].actionButton.isEnabled, "Node 04 must be locked and disabled")
    }
    
    func testSkillProgressionCards_actionButtons_meetTactilePadFloor() {
        let matrixVC = ListenSingMatrixVC(persistenceStore: testStore, pitchEngine: pitchEngine)
        _ = matrixVC.view
        
        for card in matrixVC.skillCards {
            let heightConstraint = card.actionButton.constraints.first { $0.firstAttribute == .height }
            let constant = heightConstraint?.constant ?? card.actionButton.frame.height
            XCTAssertGreaterThanOrEqual(constant, 50.0, "Card action button must meet >= 50pt tactile pad floor")
        }
    }
    
    func testSkillProgressionCards_guttersMeetTenPtFloor() {
        let matrixVC = ListenSingMatrixVC(persistenceStore: testStore, pitchEngine: pitchEngine)
        _ = matrixVC.view
        
        // Nodes stack spacing >= 10pt
        XCTAssertGreaterThanOrEqual(matrixVC.nodesStack.spacing, 10.0, "Progression cards gutter must be >= 10pt")
    }
    
    func testSkillProgressionCards_nodeTapPushesSession() {
        let matrixVC = ListenSingMatrixVC(persistenceStore: testStore, pitchEngine: pitchEngine)
        let nav = UINavigationController(rootViewController: matrixVC)
        _ = matrixVC.view
        
        // Tap active challenge node (index 2) via nodeButtons
        XCTAssertEqual(matrixVC.nodeButtons.count, 4)
        matrixVC.nodeButtons[2].sendActions(for: .touchUpInside)
        
        XCTAssertTrue(nav.topViewController is AuralVocalSessionVC)
        let sessionVC = nav.topViewController as? AuralVocalSessionVC
        XCTAssertEqual(sessionVC?.activeCategory, .intervals)
    }
    
    func testSkillProgressionCards_categorySwitch_updatesCards() {
        let matrixVC = ListenSingMatrixVC(persistenceStore: testStore, pitchEngine: pitchEngine)
        _ = matrixVC.view
        
        XCTAssertEqual(matrixVC.categorySegment.selectedSegmentIndex, 0)
        XCTAssertEqual(matrixVC.skillCards[0].titleLabel.text, "P4, P5 & Octave Core Frame")
        
        // Switch to Chords
        matrixVC.categorySegment.selectedSegmentIndex = 1
        matrixVC.categorySegment.sendActions(for: .valueChanged)
        
        XCTAssertEqual(matrixVC.skillCards.count, 4)
        XCTAssertEqual(matrixVC.skillCards[0].titleLabel.text, "Major & Minor Triad Recognition")
    }
}
