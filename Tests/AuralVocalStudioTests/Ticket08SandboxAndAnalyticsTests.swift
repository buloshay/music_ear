import XCTest
import UIKit
@testable import AuralVocalStudio

final class Ticket08SandboxAndAnalyticsTests: XCTestCase {
    
    private var tempDirectoryURL: URL!
    private var testStore: AvsAcousticPersistenceStore!
    
    override func setUp() {
        super.setUp()
        tempDirectoryURL = FileManager.default.temporaryDirectory
            .appendingPathComponent("AVS_Ticket08_Tests_\(UUID().uuidString)")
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
    
    // MARK: - =========================================================
    // MARK: 1. Tab 2: ListenSingMatrixVC Tests
    // MARK: - =========================================================
    
    func testMatrix_initialState_navigationTitleAndBackground() {
        let matrixVC = ListenSingMatrixVC(persistenceStore: testStore)
        _ = matrixVC.view
        
        XCTAssertEqual(matrixVC.title, "Skill Matrix")
        XCTAssertEqual(matrixVC.view.backgroundColor, AvsTheme.obsidianVoid)
    }
    
    func testMatrix_topSynthRack_hasTimbreSelectorAndDroneToggleAndRangeDisplay() {
        let matrixVC = ListenSingMatrixVC(persistenceStore: testStore)
        _ = matrixVC.view
        
        XCTAssertNotNil(matrixVC.modulatorRackView, "Top Synth & Acoustic Modulator Rack should exist")
        XCTAssertEqual(matrixVC.timbreSegment.numberOfSegments, 3)
        XCTAssertEqual(matrixVC.timbreSegment.titleForSegment(at: 0), "Warm Piano")
        XCTAssertEqual(matrixVC.timbreSegment.titleForSegment(at: 1), "Acoustic Guitar")
        XCTAssertEqual(matrixVC.timbreSegment.titleForSegment(at: 2), "Warm Synth Pad")
        
        // Changing timbre updates engine
        matrixVC.timbreSegment.selectedSegmentIndex = 1
        matrixVC.timbreSegment.sendActions(for: .valueChanged)
        XCTAssertEqual(matrixVC.pitchEngine.activeTimbre, .acousticGuitar)
        
        matrixVC.timbreSegment.selectedSegmentIndex = 2
        matrixVC.timbreSegment.sendActions(for: .valueChanged)
        XCTAssertEqual(matrixVC.pitchEngine.activeTimbre, .warmSynthPad)
        
        // Cello drone toggle
        XCTAssertNotNil(matrixVC.droneToggleButton)
        XCTAssertTrue(matrixVC.droneToggleButton.title(for: .normal)?.contains("Cello Drone") == true ||
                      matrixVC.droneToggleButton.title(for: .normal)?.contains("DRONE") == true)
        
        // Range label display
        let profile = testStore.currentProfile
        let expectedRange = "Range: \(AcousticMath.noteName(forMidi: profile.lowestMidi)) – \(AcousticMath.noteName(forMidi: profile.highestMidi))"
        XCTAssertEqual(matrixVC.rangeReadoutLabel.text, expectedRange)
    }
    
    func testMatrix_categorySegment_hasFourCategoriesAndSwitchesNodes() {
        let matrixVC = ListenSingMatrixVC(persistenceStore: testStore)
        _ = matrixVC.view
        
        XCTAssertEqual(matrixVC.categorySegment.numberOfSegments, 4)
        XCTAssertEqual(matrixVC.categorySegment.titleForSegment(at: 0), "01. Intervals")
        XCTAssertEqual(matrixVC.categorySegment.titleForSegment(at: 1), "02. Chords")
        XCTAssertEqual(matrixVC.categorySegment.titleForSegment(at: 2), "03. Melody")
        XCTAssertEqual(matrixVC.categorySegment.titleForSegment(at: 3), "04. Notes")
        
        // Initial selected segment is 0
        XCTAssertEqual(matrixVC.categorySegment.selectedSegmentIndex, 0)
        XCTAssertEqual(matrixVC.nodeButtons.count, 4)
        
        // Switch to Chords
        matrixVC.categorySegment.selectedSegmentIndex = 1
        matrixVC.categorySegment.sendActions(for: .valueChanged)
        XCTAssertEqual(matrixVC.nodeButtons.count, 4)
        XCTAssertTrue(matrixVC.nodeButtons[0].title(for: .normal)?.contains("Triad") == true ||
                      matrixVC.nodeButtons[0].title(for: .normal)?.contains("NODE 01") == true ||
                      matrixVC.nodeButtons[0].title(for: .normal)?.contains("Node 01") == true)
    }
    
    func testMatrix_skillTreeNodes_rendersFourNodesWithPassedActiveAndLockedStatuses() {
        let matrixVC = ListenSingMatrixVC(persistenceStore: testStore)
        _ = matrixVC.view
        
        let nodes = matrixVC.nodeButtons
        XCTAssertEqual(nodes.count, 4)
        
        // Node 01: Passed / Mastered
        XCTAssertTrue(nodes[0].title(for: .normal)?.contains("Mastered") == true ||
                      nodes[0].title(for: .normal)?.contains("PASSED") == true ||
                      nodes[0].title(for: .normal)?.contains("Node 01") == true)
        XCTAssertTrue(nodes[0].isEnabled)
        
        // Node 02: Passed / Mastered
        XCTAssertTrue(nodes[1].title(for: .normal)?.contains("Mastered") == true ||
                      nodes[1].title(for: .normal)?.contains("PASSED") == true ||
                      nodes[1].title(for: .normal)?.contains("Node 02") == true)
        XCTAssertTrue(nodes[1].isEnabled)
        
        // Node 03: Active Challenge
        XCTAssertTrue(nodes[2].title(for: .normal)?.contains("Active") == true ||
                      nodes[2].title(for: .normal)?.contains("ACTIVE CHALLENGE") == true ||
                      nodes[2].title(for: .normal)?.contains("Node 03") == true)
        XCTAssertTrue(nodes[2].isEnabled)
        
        // Node 04: Locked (Disabled)
        XCTAssertTrue(nodes[3].title(for: .normal)?.contains("Locked") == true ||
                      nodes[3].title(for: .normal)?.contains("LOCKED") == true ||
                      nodes[3].title(for: .normal)?.contains("Node 04") == true)
        XCTAssertFalse(nodes[3].isEnabled, "Node 04 must be locked/disabled")
    }
    
    func testMatrix_activeNodeTap_pushesAuralVocalSession() {
        let matrixVC = ListenSingMatrixVC(persistenceStore: testStore)
        let nav = UINavigationController(rootViewController: matrixVC)
        _ = matrixVC.view
        
        // Tap active challenge node (index 2)
        matrixVC.nodeButtons[2].sendActions(for: .touchUpInside)
        
        XCTAssertTrue(nav.topViewController is AuralVocalSessionVC)
        let sessionVC = nav.topViewController as? AuralVocalSessionVC
        XCTAssertEqual(sessionVC?.activeCategory, .intervals)
    }
    
    // MARK: - =========================================================
    // MARK: 2. Tab 3: VocalPitchSandboxVC Tests
    // MARK: - =========================================================
    
    func testSandbox_initialState_navigationTitleAndBackground() {
        let sandboxVC = VocalPitchSandboxVC(persistenceStore: testStore)
        _ = sandboxVC.view
        
        XCTAssertEqual(sandboxVC.title, "Vocal Gym")
        XCTAssertEqual(sandboxVC.navigationItem.title, "Vocal Gym")
        XCTAssertEqual(sandboxVC.view.backgroundColor, AvsTheme.obsidianVoid)
    }
    
    func testSandbox_patternSelector_hasThreePatternsWithCorrectScaleOffsets() {
        let sandboxVC = VocalPitchSandboxVC(persistenceStore: testStore)
        _ = sandboxVC.view
        
        XCTAssertEqual(sandboxVC.patternSegment.numberOfSegments, 3)
        XCTAssertEqual(sandboxVC.patternSegment.titleForSegment(at: 0), "5-Tone Scale")
        XCTAssertEqual(sandboxVC.patternSegment.titleForSegment(at: 1), "Octave Arpeggio")
        XCTAssertEqual(sandboxVC.patternSegment.titleForSegment(at: 2), "Sustain Hold")
        
        // 5-Tone Scale: [0, 2, 4, 5, 7, 5, 4, 2, 0]
        sandboxVC.patternSegment.selectedSegmentIndex = 0
        sandboxVC.patternSegment.sendActions(for: .valueChanged)
        XCTAssertEqual(sandboxVC.activePatternOffsets, [0, 2, 4, 5, 7, 5, 4, 2, 0])
        
        // Octave Arpeggio: [0, 4, 7, 12, 7, 4, 0]
        sandboxVC.patternSegment.selectedSegmentIndex = 1
        sandboxVC.patternSegment.sendActions(for: .valueChanged)
        XCTAssertEqual(sandboxVC.activePatternOffsets, [0, 4, 7, 12, 7, 4, 0])
        
        // Sustain Hold: [0, 0, 0, 0]
        sandboxVC.patternSegment.selectedSegmentIndex = 2
        sandboxVC.patternSegment.sendActions(for: .valueChanged)
        XCTAssertEqual(sandboxVC.activePatternOffsets, [0, 0, 0, 0])
    }
    
    func testSandbox_semitoneTranspose_transposesPitchUpAndDown() {
        let sandboxVC = VocalPitchSandboxVC(persistenceStore: testStore)
        _ = sandboxVC.view
        
        let initialMidi = sandboxVC.baseMidi
        let initialNoteName = AcousticMath.noteName(forMidi: initialMidi)
        XCTAssertTrue(sandboxVC.keyCenterLabel.text?.contains(initialNoteName) == true)
        
        // Transpose Up
        sandboxVC.transposeUpButton.sendActions(for: .touchUpInside)
        XCTAssertEqual(sandboxVC.baseMidi, initialMidi + 1)
        let upNoteName = AcousticMath.noteName(forMidi: initialMidi + 1)
        XCTAssertTrue(sandboxVC.keyCenterLabel.text?.contains(upNoteName) == true)
        
        // Transpose Down
        sandboxVC.transposeDownButton.sendActions(for: .touchUpInside)
        XCTAssertEqual(sandboxVC.baseMidi, initialMidi)
        XCTAssertTrue(sandboxVC.keyCenterLabel.text?.contains(initialNoteName) == true)
    }
    
    func testSandbox_canvasAndGauge_areConfigured() {
        let sandboxVC = VocalPitchSandboxVC(persistenceStore: testStore)
        _ = sandboxVC.view
        
        XCTAssertNotNil(sandboxVC.canvasView)
        XCTAssertNotNil(sandboxVC.gaugeView)
        XCTAssertNotNil(sandboxVC.telemetryReadoutLabel)
        
        let expectedMidis = sandboxVC.activePatternOffsets.map { sandboxVC.baseMidi + $0 }
        XCTAssertEqual(sandboxVC.canvasView.targetNotes, expectedMidis)
    }
    
    func testSandbox_toggleMicCapture_togglesStateAndTitle() {
        let sandboxVC = VocalPitchSandboxVC(persistenceStore: testStore)
        _ = sandboxVC.view
        
        XCTAssertFalse(sandboxVC.isRunningMic)
        XCTAssertTrue(sandboxVC.toggleMicButton.title(for: .normal)?.contains("Start") == true)
        
        // Turn on
        sandboxVC.toggleMicButton.sendActions(for: .touchUpInside)
        XCTAssertTrue(sandboxVC.isRunningMic)
        XCTAssertTrue(sandboxVC.toggleMicButton.title(for: .normal)?.contains("Pause") == true ||
                      sandboxVC.toggleMicButton.title(for: .normal)?.contains("Microphone Active") == true)
        
        // Turn off
        sandboxVC.toggleMicButton.sendActions(for: .touchUpInside)
        XCTAssertFalse(sandboxVC.isRunningMic)
        XCTAssertTrue(sandboxVC.toggleMicButton.title(for: .normal)?.contains("Start") == true)
    }
    
    func testSandbox_pitchDetectorEngineDelegate_updatesCanvasGaugeAndTelemetry() {
        let sandboxVC = VocalPitchSandboxVC(persistenceStore: testStore)
        _ = sandboxVC.view
        
        let snapshot = AcousticPitchSnapshot(
            frequency: 164.81,
            midiNote: 52, // E3
            noteName: "E3",
            centsDeviation: -2.0,
            rmsDecibels: -18.4
        )
        
        sandboxVC.pitchEngine(sandboxVC.pitchEngine, didDetectSnapshot: snapshot)
        
        XCTAssertEqual(sandboxVC.gaugeView.currentCents, -2.0)
        XCTAssertTrue(sandboxVC.gaugeView.isWithinSafeZone)
        XCTAssertTrue(sandboxVC.telemetryReadoutLabel.text?.contains("LIVE F0: 164.8 Hz") == true)
        XCTAssertTrue(sandboxVC.telemetryReadoutLabel.text?.contains("E3") == true)
        XCTAssertTrue(sandboxVC.telemetryReadoutLabel.text?.contains("-18.4 dB") == true)
        XCTAssertTrue(sandboxVC.telemetryReadoutLabel.text?.contains("STABILITY:") == true)
    }
    
    func testSandbox_lifecycleTeardown_stopsMicAndPlaybackOnDisappear() {
        let sandboxVC = VocalPitchSandboxVC(persistenceStore: testStore)
        _ = sandboxVC.view
        
        // Simulate mic running
        sandboxVC.toggleMicButton.sendActions(for: .touchUpInside)
        XCTAssertTrue(sandboxVC.isRunningMic)
        
        // viewWillDisappear
        sandboxVC.viewWillDisappear(false)
        
        XCTAssertFalse(sandboxVC.isRunningMic)
        XCTAssertFalse(sandboxVC.pitchEngine.isCapturingMicrophone)
        XCTAssertNil(sandboxVC.gaugeView.currentCents)
    }
    
    // MARK: - =========================================================
    // MARK: 3. Tab 4: AcousticProfileAnalyticsVC Tests
    // MARK: - =========================================================
    
    func testAnalytics_initialState_navigationTitleAndBackground() {
        let analyticsVC = AcousticProfileAnalyticsVC(persistenceStore: testStore)
        _ = analyticsVC.view
        
        XCTAssertEqual(analyticsVC.title, "Acoustic Profile")
        XCTAssertEqual(analyticsVC.navigationItem.title, "Acoustic Profile")
        XCTAssertEqual(analyticsVC.view.backgroundColor, AvsTheme.obsidianVoid)
    }
    
    func testAnalytics_kpiCards_displayEarRecognitionAndVocalHitPercentages() {
        let analyticsVC = AcousticProfileAnalyticsVC(persistenceStore: testStore)
        _ = analyticsVC.view
        
        XCTAssertNotNil(analyticsVC.earKpiCard)
        XCTAssertNotNil(analyticsVC.vocalKpiCard)
        
        let records = testStore.loadDiscrepancyRecords()
        let avgEar = records.map { $0.earAccuracy }.reduce(0, +) / Float(records.count)
        let avgVoc = records.map { $0.vocalAccuracy }.reduce(0, +) / Float(records.count)
        
        let expectedEarStr = String(format: "%.1f%%", avgEar * 100)
        let expectedVocStr = String(format: "%.1f%%", avgVoc * 100)
        
        XCTAssertEqual(analyticsVC.earKpiValueLabel.text, expectedEarStr)
        XCTAssertEqual(analyticsVC.vocalKpiValueLabel.text, expectedVocStr)
    }
    
    func testAnalytics_discrepancyMatrix_rendersRecordsAndDetectsGapThreshold() {
        // Prepare specific records: one with gap >= 18%, one balanced
        let records = [
            AvsItemDiscrepancyRecord(itemTitle: "Major 3rd (M3)", earAttempts: 20, earCorrect: 19, vocalAttempts: 20, vocalFirstTryHit: 18, averageCentsError: 6.0), // Ear 95%, Vocal 90% (Gap 5%)
            AvsItemDiscrepancyRecord(itemTitle: "Perfect 4th (P4)", earAttempts: 20, earCorrect: 19, vocalAttempts: 20, vocalFirstTryHit: 12, averageCentsError: 18.0) // Ear 95%, Vocal 60% (Gap 35% >= 18%)
        ]
        
        // Write to persistence
        if let data = try? JSONEncoder().encode(records) {
            try? data.write(to: testStore.telemetryFileURL, options: .atomic)
        }
        
        let analyticsVC = AcousticProfileAnalyticsVC(persistenceStore: testStore)
        _ = analyticsVC.view
        
        XCTAssertEqual(analyticsVC.discrepancyRowViews.count, 2)
        
        // First record: Balanced
        let row1 = analyticsVC.discrepancyRowViews[0]
        XCTAssertTrue(row1.statusTagLabel.text?.contains("BALANCED") == true)
        XCTAssertEqual(row1.statusTagLabel.textColor, AvsTheme.pitchLockedEmerald)
        XCTAssertEqual(row1.earAccuracy, 0.95, accuracy: 0.01)
        XCTAssertEqual(row1.vocalAccuracy, 0.90, accuracy: 0.01)
        
        // Second record: Significant Discrepancy (>= 18%)
        let row2 = analyticsVC.discrepancyRowViews[1]
        XCTAssertEqual(row2.statusTagLabel.text, "⚠ SINGING DRIFT")
        XCTAssertEqual(row2.statusTagLabel.textColor, AvsTheme.amberWarning)
        XCTAssertEqual(row2.earAccuracy, 0.95, accuracy: 0.01)
        XCTAssertEqual(row2.vocalAccuracy, 0.60, accuracy: 0.01)
        XCTAssertTrue(records[1].isDiscrepancySignificant)
        XCTAssertEqual(records[1].discrepancyGap, 0.35, accuracy: 0.01)
    }
    
    func testAnalytics_miniProgressBar_containsDualBars() {
        let analyticsVC = AcousticProfileAnalyticsVC(persistenceStore: testStore)
        _ = analyticsVC.view
        
        guard let firstRow = analyticsVC.discrepancyRowViews.first else {
            XCTFail("At least one discrepancy row must exist")
            return
        }
        
        XCTAssertNotNil(firstRow.earProgressBar)
        XCTAssertNotNil(firstRow.vocalProgressBar)
        XCTAssertEqual(firstRow.earProgressBar.backgroundColor, AvsTheme.auralCyan)
        XCTAssertEqual(firstRow.vocalProgressBar.backgroundColor, AvsTheme.vocalCoral)
    }
    
    func testAnalytics_remediationCTA_pushesTargetedWeaknessDrill() {
        let analyticsVC = AcousticProfileAnalyticsVC(persistenceStore: testStore)
        let nav = UINavigationController(rootViewController: analyticsVC)
        _ = analyticsVC.view
        
        analyticsVC.remediationButton.sendActions(for: .touchUpInside)
        
        guard let sessionVC = nav.topViewController as? AuralVocalSessionVC else {
            XCTFail("Expected AuralVocalSessionVC to be pushed")
            return
        }
        XCTAssertEqual(sessionVC.targetItemTitle, "Diminished Triad (dim)")
        _ = sessionVC.view // Trigger viewDidLoad and drill loading
        // Baseline weakest record is Diminished Triad (dim) with gap 12/14 - 8/14 = 0.2857
        XCTAssertEqual(sessionVC.currentDrill.itemTitle, "Diminished Triad (dim)")
        XCTAssertEqual(sessionVC.activeCategory, .chords)
    }
    
    func testMatrix_playbackSegment_changesPreference() {
        let matrixVC = ListenSingMatrixVC(persistenceStore: testStore)
        _ = matrixVC.view
        
        XCTAssertEqual(matrixVC.selectedPlaybackMode, .melodic)
        matrixVC.playbackSegment.selectedSegmentIndex = 1
        matrixVC.playbackSegment.sendActions(for: .valueChanged)
        XCTAssertEqual(matrixVC.selectedPlaybackMode, .harmonic)
        
        matrixVC.playbackSegment.selectedSegmentIndex = 0
        matrixVC.playbackSegment.sendActions(for: .valueChanged)
        XCTAssertEqual(matrixVC.selectedPlaybackMode, .melodic)
    }
    
    func testAnalytics_viewWillAppear_reloadsData() {
        let analyticsVC = AcousticProfileAnalyticsVC(persistenceStore: testStore)
        _ = analyticsVC.view
        
        let initialRowCount = analyticsVC.discrepancyRowViews.count
        
        // Add a new drill record into store
        testStore.recordCompletedDrill(title: "Augmented 4th (A4)", earFirstTrySuccess: true, vocalFirstTrySuccess: false, centsError: 25.0)
        
        // Trigger viewWillAppear
        analyticsVC.viewWillAppear(false)
        
        XCTAssertEqual(analyticsVC.discrepancyRowViews.count, initialRowCount + 1)
    }
}
