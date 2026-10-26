import XCTest
import UIKit
import AVFoundation
@testable import AuralVocalStudio

final class Ticket06SpecializedModalitiesTests: XCTestCase {
    
    private var tempDirectoryURL: URL!
    private var testStore: AvsAcousticPersistenceStore!
    private var pitchEngine: PitchDetectorEngine!
    private let testProfile = UserAcousticProfile(
        lowestMidi: 45, // A2
        highestMidi: 65, // F4
        vocalClassifyName: "Baritone (A2–F4)"
    )
    
    override func setUp() {
        super.setUp()
        tempDirectoryURL = FileManager.default.temporaryDirectory
            .appendingPathComponent("AVS_Ticket06_Tests_\(UUID().uuidString)")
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
    
    // MARK: - 1. Melody Mode: 2x2 Matrix Swapped for 7-Key Solfège Keyboard & 4 Slots
    
    func testMelodyMode_swapsMatrixForSolfegeKeyboard_andFourSlotDisplay() {
        let vc = AuralVocalSessionVC(profile: testProfile, category: .melody, pitchEngine: pitchEngine, persistenceStore: testStore)
        vc.stageTransitionDelay = 0.0
        _ = vc.view
        
        XCTAssertTrue(vc.matrixContainerStack.isHidden, "Matrix 2x2 must be hidden in Melody mode")
        XCTAssertFalse(vc.melodyPanelContainer.isHidden, "Melody panel must be visible in Melody mode")
        
        XCTAssertEqual(vc.solfegeKeyButtons.count, 7, "Must provide 7 solfège piano keycaps (1 Do to 7 Ti)")
        let expectedTitles = ["1\nDo", "2\nRe", "3\nMi", "4\nFa", "5\nSol", "6\nLa", "7\nTi"]
        let titles = vc.solfegeKeyButtons.map { $0.title(for: .normal) ?? "" }
        XCTAssertEqual(titles, expectedTitles)
        
        XCTAssertEqual(vc.melodySlotsLabel.text, "MELODY SLOTS:  [ ? ]  →  [ ? ]  →  [ ? ]  →  [ ? ]")
    }
    
    func testNonMelodyModes_useMatrix_hideMelodyPanel() {
        let nonMelodyCategories: [DrillCategory] = [.intervals, .chords, .notes]
        for cat in nonMelodyCategories {
            let vc = AuralVocalSessionVC(profile: testProfile, category: cat, pitchEngine: pitchEngine, persistenceStore: testStore)
            vc.stageTransitionDelay = 0.0
            _ = vc.view
            
            XCTAssertFalse(vc.matrixContainerStack.isHidden, "Matrix must be visible for \(cat.rawValue)")
            XCTAssertTrue(vc.melodyPanelContainer.isHidden, "Melody panel must be hidden for \(cat.rawValue)")
            XCTAssertEqual(vc.optionButtons.count, 4)
        }
    }
    
    // MARK: - 2. Solfège Key Taps & Pitch Tone Audio
    
    func testTappingSolfegeKey_playsPitchTone_andFillsActiveSlotIfCorrect() {
        let vc = AuralVocalSessionVC(profile: testProfile, category: .melody, pitchEngine: pitchEngine, persistenceStore: testStore)
        vc.stageTransitionDelay = 0.0
        _ = vc.view
        
        let targetDegrees = vc.currentDrill.melodyDegreeSequence
        XCTAssertEqual(targetDegrees.count, 4)
        
        // Tap first correct degree
        let firstDegree = targetDegrees[0]
        vc.handleSolfegeDegreeInput(firstDegree)
        
        // Should fill first slot
        XCTAssertEqual(vc.inputtedMelodyDegrees.count, 1)
        XCTAssertEqual(vc.inputtedMelodyDegrees[0], firstDegree)
        XCTAssertTrue(vc.melodySlotsLabel.text?.contains("✓") ?? false)
        XCTAssertTrue(vc.melodySlotsLabel.text?.contains("[ ? ]") ?? false)
        
        // Anti-feedback muting is engaged while playing key reference tone
        XCTAssertTrue(pitchEngine.isAntiFeedbackMuted)
    }
    
    // MARK: - 3. Incorrect Melody Dictation Taps: Ear Error, Haptic, Prompt Replay
    
    func testIncorrectMelodyDictationTap_flagsEarError_promptsAudioReplay() {
        let vc = AuralVocalSessionVC(profile: testProfile, category: .melody, pitchEngine: pitchEngine, persistenceStore: testStore)
        vc.stageTransitionDelay = 0.0
        _ = vc.view
        
        XCTAssertTrue(vc.earFirstTrySuccess)
        let expectedFirstDegree = vc.currentDrill.melodyDegreeSequence[0]
        let wrongDegree = expectedFirstDegree == 1 ? 2 : 1
        
        vc.handleSolfegeDegreeInput(wrongDegree)
        
        XCTAssertFalse(vc.earFirstTrySuccess, "Incorrect solfège tap must flag earFirstTrySuccess as false")
        XCTAssertEqual(vc.currentStage, .stageA_EarRecognition, "Must stay in Stage A on incorrect tap")
        XCTAssertEqual(vc.inputtedMelodyDegrees.count, 0, "Incorrect tap must not fill slot")
        XCTAssertTrue(vc.statusReadoutLabel.text?.contains("does not match") ?? false)
        XCTAssertTrue(vc.statusReadoutLabel.text?.contains("Replay") ?? false, "Must prompt user to replay target audio")
        XCTAssertEqual(vc.statusReadoutLabel.textColor, AvsTheme.crimsonError)
    }
    
    // MARK: - 4. Full 4-Note Transcription Transitions to Stage B Echo Mode with Visual Metronome
    
    func testFullTranscription_transitionsToStageB_withVisualMetronomeGuidance() {
        let vc = AuralVocalSessionVC(profile: testProfile, category: .melody, pitchEngine: pitchEngine, persistenceStore: testStore)
        vc.stageTransitionDelay = 0.0
        _ = vc.view
        
        let targetDegrees = vc.currentDrill.melodyDegreeSequence
        XCTAssertEqual(targetDegrees.count, 4)
        
        // Enter all 4 notes
        for degree in targetDegrees {
            vc.handleSolfegeDegreeInput(degree)
        }
        
        // Transitions to Stage B Vocal Reproduction
        XCTAssertEqual(vc.currentStage, .stageB_VocalImitation)
        XCTAssertEqual(vc.stageBannerBadge.currentTitle, "STAGE B (02/02) · VOCAL REPRODUCTION ACTIVE ●")
        XCTAssertEqual(vc.stageBannerBadge.currentLedColor, AvsTheme.vocalCoral)
        
        // Visual metronome guidance must be visible
        XCTAssertFalse(vc.metronomeReadoutLabel.isHidden, "Visual metronome readout must be visible in Melody Stage B")
        XCTAssertEqual(vc.metronomeBPM, 72, "Default metronome tempo should be 72 BPM")
        XCTAssertEqual(vc.metronomeReadoutLabel.text, "TEMPO: 72 BPM · BEAT ● ○ ○ ○")
        
        // Metronome beat pulses step sequentially
        vc.advanceMetronomeBeat()
        XCTAssertEqual(vc.currentMetronomeBeat, 1)
        XCTAssertEqual(vc.metronomeReadoutLabel.text, "TEMPO: 72 BPM · BEAT ○ ● ○ ○")
        
        vc.advanceMetronomeBeat()
        XCTAssertEqual(vc.currentMetronomeBeat, 2)
        XCTAssertEqual(vc.metronomeReadoutLabel.text, "TEMPO: 72 BPM · BEAT ○ ○ ● ○")
        
        vc.advanceMetronomeBeat()
        XCTAssertEqual(vc.currentMetronomeBeat, 3)
        XCTAssertEqual(vc.metronomeReadoutLabel.text, "TEMPO: 72 BPM · BEAT ○ ○ ○ ●")
        
        vc.advanceMetronomeBeat()
        XCTAssertEqual(vc.currentMetronomeBeat, 0)
        XCTAssertEqual(vc.metronomeReadoutLabel.text, "TEMPO: 72 BPM · BEAT ● ○ ○ ○")
    }
    
    // MARK: - 5. Notes Mode: Togglable Continuous Cello Tonic Drone
    
    func testNotesMode_continuouslySoundsCelloTonicDrone() {
        let vc = AuralVocalSessionVC(profile: testProfile, category: .notes, pitchEngine: pitchEngine, persistenceStore: testStore)
        vc.stageTransitionDelay = 0.0
        _ = vc.view
        
        XCTAssertTrue(pitchEngine.isPlayingDrone, "Notes mode must automatically start continuous Cello Tonic Drone")
        XCTAssertEqual(vc.droneToggleButton.title(for: .normal), "🎻 Cello Drone: ON ●")
        
        // User can toggle drone OFF
        vc.toggleDrone()
        XCTAssertFalse(pitchEngine.isPlayingDrone)
        XCTAssertEqual(vc.droneToggleButton.title(for: .normal), "🎻 Cello Drone: OFF")
        
        // User can toggle drone ON
        vc.toggleDrone()
        XCTAssertTrue(pitchEngine.isPlayingDrone)
        XCTAssertEqual(vc.droneToggleButton.title(for: .normal), "🎻 Cello Drone: ON ●")
    }
    
    // MARK: - 6. Notes Mode Stage B: Bypass Prompt Tone, Sing Against Drone
    
    func testNotesModeStageB_bypassesStartingPitchCue_locksDirectlyAgainstDrone() {
        let vc = AuralVocalSessionVC(profile: testProfile, category: .notes, pitchEngine: pitchEngine, persistenceStore: testStore)
        vc.stageTransitionDelay = 0.0
        _ = vc.view
        
        XCTAssertEqual(vc.currentStage, .stageA_EarRecognition)
        XCTAssertTrue(pitchEngine.isPlayingDrone)
        
        // Answer correctly in Stage A to advance to Stage B
        let correctIdx = vc.currentDrill.correctOptionIndex
        vc.handleOptionSelection(at: correctIdx)
        
        XCTAssertEqual(vc.currentStage, .stageB_VocalImitation)
        
        // In Notes mode: starting pitch cue is BYPASSED so anti-feedback muting is NOT active
        // and microphone capture starts immediately over the drone!
        XCTAssertFalse(pitchEngine.isAntiFeedbackMuted, "Notes mode must NOT play prompt cue tone in Stage B")
        XCTAssertTrue(pitchEngine.isCapturingMicrophone, "Microphone capture must start immediately in Notes Stage B")
        XCTAssertTrue(pitchEngine.isPlayingDrone, "Cello Tonic Drone must remain continuously sounding in Notes Stage B")
        XCTAssertTrue(vc.statusReadoutLabel.text?.contains("Drone Active") ?? false, "Status must indicate active drone audiation")
    }
    
    func testNotesModeStageB_holdingPitchAgainstDrone_completesDrill() {
        let vc = AuralVocalSessionVC(profile: testProfile, category: .notes, pitchEngine: pitchEngine, persistenceStore: testStore)
        vc.stageTransitionDelay = 0.0
        vc.drillCompletionDelay = 2.0
        _ = vc.view
        
        let correctIdx = vc.currentDrill.correctOptionIndex
        vc.handleOptionSelection(at: correctIdx)
        
        let targetMidi = vc.currentDrill.targetMidiSequence[0]
        let matchedSnapshot = AcousticPitchSnapshot(
            frequency: AcousticMath.frequency(forMidi: targetMidi),
            midiNote: targetMidi,
            noteName: AcousticMath.noteName(forMidi: targetMidi),
            centsDeviation: 2.0,
            rmsDecibels: -22.0
        )
        
        // Hold 12 frames
        for _ in 0..<12 {
            vc.pitchEngine(pitchEngine, didDetectSnapshot: matchedSnapshot)
        }
        
        XCTAssertEqual(vc.currentStage, .stageC_CompletedItem)
        XCTAssertEqual(vc.stageBannerBadge.currentTitle, "CLOSED-LOOP COMPLETE · EAR & VOICE LOCKED ✓")
    }
    
    // MARK: - 7. Clean Teardown: viewWillDisappear and deinit Stop Drone, Mic, and Metronome
    
    func testViewWillDisappear_turnsOffCelloDrone_stopsMic_andStopsMetronome() {
        let vc = AuralVocalSessionVC(profile: testProfile, category: .melody, pitchEngine: pitchEngine, persistenceStore: testStore)
        vc.stageTransitionDelay = 0.0
        _ = vc.view
        
        // Advance to Stage B to start metronome and mic
        for degree in vc.currentDrill.melodyDegreeSequence {
            vc.handleSolfegeDegreeInput(degree)
        }
        XCTAssertFalse(vc.metronomeReadoutLabel.isHidden)
        
        // Turn on drone
        vc.toggleDrone()
        XCTAssertTrue(pitchEngine.isPlayingDrone)
        
        // View disappears
        vc.beginAppearanceTransition(false, animated: false)
        vc.endAppearanceTransition()
        
        XCTAssertFalse(pitchEngine.isPlayingDrone, "Drone must be turned off on viewWillDisappear")
        XCTAssertFalse(pitchEngine.isCapturingMicrophone, "Mic capture must be turned off on viewWillDisappear")
        XCTAssertTrue(vc.metronomeReadoutLabel.isHidden, "Metronome must be hidden/stopped on viewWillDisappear")
        XCTAssertNil(vc.metronomeTimer, "Metronome timer must be invalidated on viewWillDisappear")
    }
    
    func testDeinit_turnsOffCelloDrone_stopsMic_andStopsMetronome() {
        autoreleasepool {
            let localVC = AuralVocalSessionVC(profile: testProfile, category: .notes, pitchEngine: pitchEngine, persistenceStore: testStore)
            localVC.stageTransitionDelay = 0.0
            _ = localVC.view
            
            XCTAssertTrue(pitchEngine.isPlayingDrone)
        }
        
        XCTAssertFalse(pitchEngine.isPlayingDrone, "Drone must be turned off on deinit")
        XCTAssertFalse(pitchEngine.isCapturingMicrophone, "Mic capture must be turned off on deinit")
    }
}
