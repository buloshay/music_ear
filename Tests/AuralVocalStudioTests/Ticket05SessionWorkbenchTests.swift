import XCTest
import UIKit
import AVFoundation
@testable import AuralVocalStudio

final class Ticket05SessionWorkbenchTests: XCTestCase {
    
    private var tempDirectoryURL: URL!
    private var testStore: AvsAcousticPersistenceStore!
    private var pitchEngine: PitchDetectorEngine!
    private var vc: AuralVocalSessionVC!
    private let testProfile = UserAcousticProfile(
        lowestMidi: 45, // A2
        highestMidi: 65, // F4
        vocalClassifyName: "Baritone (A2–F4)"
    )
    
    override func setUp() {
        super.setUp()
        tempDirectoryURL = FileManager.default.temporaryDirectory
            .appendingPathComponent("AVS_Session_Tests_\(UUID().uuidString)")
        try? FileManager.default.createDirectory(at: tempDirectoryURL, withIntermediateDirectories: true)
        
        testStore = AvsAcousticPersistenceStore(directoryURL: tempDirectoryURL)
        testStore.currentProfile = testProfile
        pitchEngine = PitchDetectorEngine()
        
        vc = AuralVocalSessionVC(
            profile: testProfile,
            category: .intervals,
            pitchEngine: pitchEngine,
            persistenceStore: testStore
        )
        vc.stageTransitionDelay = 0.0 // Instant transitions for deterministic testing
        vc.drillCompletionDelay = 2.0 // Keep in Stage C long enough to assert
        _ = vc.view // Trigger viewDidLoad and layout
    }
    
    override func tearDown() {
        if let currentVC = vc {
            currentVC.beginAppearanceTransition(false, animated: false)
            currentVC.endAppearanceTransition()
        }
        vc = nil
        pitchEngine = nil
        testStore = nil
        if let temp = tempDirectoryURL {
            try? FileManager.default.removeItem(at: temp)
        }
        super.tearDown()
    }
    
    // MARK: - 1. DrillCategory & English Raw Values
    
    func testDrillCategory_hasPureEnglishRawValues() {
        XCTAssertEqual(DrillCategory.intervals.rawValue, "Intervals")
        XCTAssertEqual(DrillCategory.chords.rawValue, "Chords")
        XCTAssertEqual(DrillCategory.melody.rawValue, "Melody")
        XCTAssertEqual(DrillCategory.notes.rawValue, "Notes")
        XCTAssertEqual(DrillCategory.allCases.count, 4)
    }
    
    // MARK: - 2. Dynamic Clamping to Physiological Vocal Range
    
    func testDrillItem_intervalsClamping_withinUserProfileRange() {
        let customProfile = UserAcousticProfile(lowestMidi: 48, highestMidi: 60, vocalClassifyName: "Bass (C3–C4)")
        let testVC = AuralVocalSessionVC(profile: customProfile, category: .intervals, pitchEngine: pitchEngine, persistenceStore: testStore)
        testVC.stageTransitionDelay = 0.0
        _ = testVC.view
        
        for _ in 0..<30 {
            testVC.loadNextIntegratedDrill()
            let drill = testVC.currentDrill!
            XCTAssertEqual(drill.category, .intervals)
            XCTAssertGreaterThanOrEqual(drill.rootMidi, customProfile.lowestMidi)
            XCTAssertLessThanOrEqual(drill.rootMidi, customProfile.highestMidi)
            for note in drill.targetMidiSequence {
                XCTAssertGreaterThanOrEqual(note, customProfile.lowestMidi, "Note \(note) below lowest \(customProfile.lowestMidi)")
                XCTAssertLessThanOrEqual(note, customProfile.highestMidi, "Note \(note) above highest \(customProfile.highestMidi)")
            }
        }
    }
    
    func testDrillItem_chordsClamping_withinUserProfileRange() {
        let customProfile = UserAcousticProfile(lowestMidi: 50, highestMidi: 64, vocalClassifyName: "Baritone (D3–E4)")
        let testVC = AuralVocalSessionVC(profile: customProfile, category: .chords, pitchEngine: pitchEngine, persistenceStore: testStore)
        testVC.stageTransitionDelay = 0.0
        _ = testVC.view
        
        for _ in 0..<30 {
            testVC.loadNextIntegratedDrill()
            let drill = testVC.currentDrill!
            XCTAssertEqual(drill.category, .chords)
            XCTAssertTrue(drill.isHarmonicPlayback, "Chords should use harmonic block playback in Stage A")
            XCTAssertGreaterThanOrEqual(drill.rootMidi, customProfile.lowestMidi)
            XCTAssertLessThanOrEqual(drill.rootMidi, customProfile.highestMidi)
            for note in drill.targetMidiSequence {
                XCTAssertGreaterThanOrEqual(note, customProfile.lowestMidi, "Note \(note) below lowest \(customProfile.lowestMidi)")
                XCTAssertLessThanOrEqual(note, customProfile.highestMidi, "Note \(note) above highest \(customProfile.highestMidi)")
            }
        }
    }
    
    func testDrillItem_melodyClamping_withinUserProfileRange() {
        let customProfile = UserAcousticProfile(lowestMidi: 46, highestMidi: 62, vocalClassifyName: "Tenor (Bb2–D4)")
        let testVC = AuralVocalSessionVC(profile: customProfile, category: .melody, pitchEngine: pitchEngine, persistenceStore: testStore)
        testVC.stageTransitionDelay = 0.0
        _ = testVC.view
        
        for _ in 0..<30 {
            testVC.loadNextIntegratedDrill()
            let drill = testVC.currentDrill!
            XCTAssertEqual(drill.category, .melody)
            XCTAssertEqual(drill.melodyDegreeSequence.count, 4, "Melody must have 4-note phrase")
            for note in drill.targetMidiSequence {
                XCTAssertGreaterThanOrEqual(note, customProfile.lowestMidi, "Note \(note) below lowest \(customProfile.lowestMidi)")
                XCTAssertLessThanOrEqual(note, customProfile.highestMidi, "Note \(note) above highest \(customProfile.highestMidi)")
            }
        }
    }
    
    func testDrillItem_notesClamping_withinUserProfileRange() {
        let customProfile = UserAcousticProfile(lowestMidi: 55, highestMidi: 72, vocalClassifyName: "Soprano (G3–C5)")
        let testVC = AuralVocalSessionVC(profile: customProfile, category: .notes, pitchEngine: pitchEngine, persistenceStore: testStore)
        testVC.stageTransitionDelay = 0.0
        _ = testVC.view
        
        for _ in 0..<30 {
            testVC.loadNextIntegratedDrill()
            let drill = testVC.currentDrill!
            XCTAssertEqual(drill.category, .notes)
            XCTAssertEqual(drill.targetMidiSequence.count, 1, "Notes category has 1 target pitch")
            let note = drill.targetMidiSequence[0]
            XCTAssertGreaterThanOrEqual(note, customProfile.lowestMidi)
            XCTAssertLessThanOrEqual(note, customProfile.highestMidi)
        }
    }
    
    func testDrillGeneration_narrowRange_clampsSafelyWithoutCrashing() {
        // Narrow 5-semitone range
        let narrowProfile = UserAcousticProfile(lowestMidi: 52, highestMidi: 57, vocalClassifyName: "Limited (E3–A3)")
        let testVC = AuralVocalSessionVC(profile: narrowProfile, category: .chords, pitchEngine: pitchEngine, persistenceStore: testStore)
        testVC.stageTransitionDelay = 0.0
        _ = testVC.view
        
        for _ in 0..<20 {
            testVC.loadNextIntegratedDrill()
            let drill = testVC.currentDrill!
            for note in drill.targetMidiSequence {
                XCTAssertGreaterThanOrEqual(note, narrowProfile.lowestMidi)
                XCTAssertLessThanOrEqual(note, narrowProfile.highestMidi)
            }
        }
    }
    
    // MARK: - 3. Stage A Initial State & English UI Copy
    
    func testStageA_initialState_intervals_englishCopyAndHierarchy() {
        XCTAssertEqual(vc.currentStage, .stageA_EarRecognition)
        XCTAssertEqual(vc.stageBannerBadge.currentTitle, "STAGE A (01/02) · EAR RECOGNITION MODE")
        XCTAssertEqual(vc.stageBannerBadge.currentLedColor, AvsTheme.auralCyan)
        
        XCTAssertEqual(vc.promptLabel.text, "Step 1: Identify the interval by ear. Step 2: Sing Root -> Peak.")
        XCTAssertEqual(vc.replayAudioButton.title(for: .normal), "🔊 Replay Target Audio")
        XCTAssertEqual(vc.droneToggleButton.title(for: .normal), "🎻 Cello Drone: OFF")
        
        XCTAssertFalse(vc.matrixContainerStack.isHidden, "Matrix should be visible for Intervals")
        XCTAssertTrue(vc.melodyPanelContainer.isHidden, "Melody panel should be hidden for Intervals")
        XCTAssertEqual(vc.optionButtons.count, 4)
        
        let expectedOptions = [
            "Minor 3rd (m3)\n3 Semitones",
            "Major 3rd (M3)\n4 Semitones",
            "Perfect 4th (P4)\n5 Semitones",
            "Perfect 5th (P5)\n7 Semitones"
        ]
        let buttonTitles = vc.optionButtons.map { $0.title(for: .normal) ?? "" }
        XCTAssertEqual(buttonTitles, expectedOptions)
    }
    
    func testStageA_initialState_melody_showsSlotsAndKeycaps() {
        let melodyVC = AuralVocalSessionVC(profile: testProfile, category: .melody, pitchEngine: pitchEngine, persistenceStore: testStore)
        melodyVC.stageTransitionDelay = 0.0
        _ = melodyVC.view
        
        XCTAssertEqual(melodyVC.currentStage, .stageA_EarRecognition)
        XCTAssertEqual(melodyVC.promptLabel.text, "Step 1: Transcribe the 4-note phrase on the Solfège keys. Step 2: Sing phrase.")
        XCTAssertTrue(melodyVC.matrixContainerStack.isHidden, "Matrix should be hidden for Melody")
        XCTAssertFalse(melodyVC.melodyPanelContainer.isHidden, "Melody panel should be visible for Melody")
        
        XCTAssertEqual(melodyVC.melodySlotsLabel.text, "MELODY SLOTS:  [ ? ]  →  [ ? ]  →  [ ? ]  →  [ ? ]")
        XCTAssertEqual(melodyVC.solfegeKeyButtons.count, 7)
        let expectedKeyTitles = ["1\nDo", "2\nRe", "3\nMi", "4\nFa", "5\nSol", "6\nLa", "7\nTi"]
        let keyTitles = melodyVC.solfegeKeyButtons.map { $0.title(for: .normal) ?? "" }
        XCTAssertEqual(keyTitles, expectedKeyTitles)
    }
    
    // MARK: - 4. Stage A Interactions (Matrix & Solfege Keys)
    
    func testStageA_incorrectMatrixOption_turnsRed_flagsEarFailure_staysInStageA() {
        let correctIdx = vc.currentDrill.correctOptionIndex
        let wrongIdx = (correctIdx + 1) % 4
        
        vc.handleOptionSelection(at: wrongIdx)
        
        XCTAssertFalse(vc.earFirstTrySuccess, "Ear first try success must be flagged false on wrong option")
        XCTAssertEqual(vc.currentStage, .stageA_EarRecognition, "Should stay in Stage A")
        XCTAssertEqual(vc.optionButtons[wrongIdx].backgroundColor, AvsTheme.crimsonError)
        XCTAssertTrue(vc.statusReadoutLabel.text?.contains("Incorrect") ?? false)
    }
    
    func testStageA_correctMatrixOption_turnsGreen_triggersTransitionToStageB() {
        let correctIdx = vc.currentDrill.correctOptionIndex
        
        vc.handleOptionSelection(at: correctIdx)
        
        XCTAssertTrue(vc.earFirstTrySuccess, "Ear first try remains true if first choice was correct")
        XCTAssertEqual(vc.currentStage, .stageB_VocalImitation, "Should transition to Stage B")
        XCTAssertEqual(vc.optionButtons[correctIdx].backgroundColor, AvsTheme.pitchLockedEmerald)
        XCTAssertEqual(vc.stageBannerBadge.currentTitle, "STAGE B (02/02) · VOCAL REPRODUCTION ACTIVE ●")
        XCTAssertEqual(vc.stageBannerBadge.currentLedColor, AvsTheme.vocalCoral)
    }
    
    func testMelodyStageA_incorrectDegree_showsError_flagsEarFailure() {
        let melodyVC = AuralVocalSessionVC(profile: testProfile, category: .melody, pitchEngine: pitchEngine, persistenceStore: testStore)
        melodyVC.stageTransitionDelay = 0.0
        _ = melodyVC.view
        
        let expectedFirstDegree = melodyVC.currentDrill.melodyDegreeSequence[0]
        let wrongDegree = expectedFirstDegree == 1 ? 2 : 1
        
        melodyVC.handleSolfegeDegreeInput(wrongDegree)
        
        XCTAssertFalse(melodyVC.earFirstTrySuccess)
        XCTAssertEqual(melodyVC.currentStage, .stageA_EarRecognition)
        XCTAssertTrue(melodyVC.statusReadoutLabel.text?.contains("does not match") ?? false)
        XCTAssertEqual(melodyVC.melodySlotsLabel.text, "MELODY SLOTS:  [ ? ]  →  [ ? ]  →  [ ? ]  →  [ ? ]")
    }
    
    func testMelodyStageA_correctDegreesSequence_updatesSlots_andTransitionsToStageB() {
        let melodyVC = AuralVocalSessionVC(profile: testProfile, category: .melody, pitchEngine: pitchEngine, persistenceStore: testStore)
        melodyVC.stageTransitionDelay = 0.0
        _ = melodyVC.view
        
        let targetDegrees = melodyVC.currentDrill.melodyDegreeSequence
        XCTAssertEqual(targetDegrees.count, 4)
        
        // Tap first degree
        melodyVC.handleSolfegeDegreeInput(targetDegrees[0])
        XCTAssertTrue(melodyVC.melodySlotsLabel.text?.contains("✓") ?? false)
        XCTAssertEqual(melodyVC.currentStage, .stageA_EarRecognition)
        
        // Tap remaining 3 degrees
        for deg in targetDegrees[1...] {
            melodyVC.handleSolfegeDegreeInput(deg)
        }
        
        XCTAssertEqual(melodyVC.currentStage, .stageB_VocalImitation)
        XCTAssertEqual(melodyVC.stageBannerBadge.currentTitle, "STAGE B (02/02) · VOCAL REPRODUCTION ACTIVE ●")
        XCTAssertEqual(melodyVC.stageBannerBadge.currentLedColor, AvsTheme.vocalCoral)
    }
    
    // MARK: - 5. Stage B: Starting Pitch Cue, Anti-Feedback & Vocal Tracking
    
    func testStageB_playsStartingPitchCue_mutesMic() {
        vc.enterStageBVocalImitation()
        
        XCTAssertEqual(vc.currentStage, .stageB_VocalImitation)
        XCTAssertEqual(vc.vocalNoteStepIndex, 0)
        XCTAssertEqual(vc.vocalHoldFrames, 0)
        XCTAssertEqual(vc.stageBannerBadge.currentTitle, "STAGE B (02/02) · VOCAL REPRODUCTION ACTIVE ●")
        XCTAssertEqual(vc.stageBannerBadge.currentLedColor, AvsTheme.vocalCoral)
        
        // Engine anti-feedback muting is active while cue plays
        XCTAssertTrue(pitchEngine.isAntiFeedbackMuted)
    }
    
    func testStageB_singingMismatchedPitch_doesNotAdvance() {
        vc.enterStageBVocalImitation()
        let targetMidi = vc.currentDrill.targetMidiSequence[0]
        
        // Mismatched snapshot: 4 semitones off, 45 cents deviation
        let wrongMidi = targetMidi + 4
        let wrongSnapshot = AcousticPitchSnapshot(
            frequency: AcousticMath.frequency(forMidi: wrongMidi),
            midiNote: wrongMidi,
            noteName: AcousticMath.noteName(forMidi: wrongMidi),
            centsDeviation: 45.0,
            rmsDecibels: -20.0
        )
        
        for _ in 0..<15 {
            vc.pitchEngine(pitchEngine, didDetectSnapshot: wrongSnapshot)
        }
        
        XCTAssertEqual(vc.vocalNoteStepIndex, 0, "Mismatched pitch must not advance step index")
        XCTAssertEqual(vc.vocalHoldFrames, 0, "Hold frames must stay 0 on mismatch")
        XCTAssertEqual(vc.centsGaugeView.needleIndicator.backgroundColor, AvsTheme.vocalCoral)
        XCTAssertFalse(vc.centsGaugeView.isWithinSafeZone)
    }
    
    func testStageB_singingInTune12Frames_locksTarget_advancesToNextNote() {
        vc.enterStageBVocalImitation()
        let targetMidi = vc.currentDrill.targetMidiSequence[0]
        
        let inTuneSnapshot = AcousticPitchSnapshot(
            frequency: AcousticMath.frequency(forMidi: targetMidi),
            midiNote: targetMidi,
            noteName: AcousticMath.noteName(forMidi: targetMidi),
            centsDeviation: 12.0, // within ±35 cents
            rmsDecibels: -22.0
        )
        
        // Deliver 11 frames: should increment hold frames but not advance step
        for f in 1...11 {
            vc.pitchEngine(pitchEngine, didDetectSnapshot: inTuneSnapshot)
            XCTAssertEqual(vc.vocalHoldFrames, f)
            XCTAssertEqual(vc.vocalNoteStepIndex, 0)
        }
        
        // 12th frame: locks target rail and advances
        vc.pitchEngine(pitchEngine, didDetectSnapshot: inTuneSnapshot)
        XCTAssertEqual(vc.vocalHoldFrames, 0, "Hold frames reset after note lock")
        XCTAssertEqual(vc.vocalNoteStepIndex, 1, "Must advance to step index 1")
    }
    
    func testStageB_completeAllNotes_persistsTelemetry_transitionsToStageC_andReloads() {
        vc.enterStageBVocalImitation()
        let drill = vc.currentDrill!
        
        // Sing each target note for 12 frames
        for midi in drill.targetMidiSequence {
            let snap = AcousticPitchSnapshot(
                frequency: AcousticMath.frequency(forMidi: midi),
                midiNote: midi,
                noteName: AcousticMath.noteName(forMidi: midi),
                centsDeviation: 5.0,
                rmsDecibels: -20.0
            )
            for _ in 0..<12 {
                vc.pitchEngine(pitchEngine, didDetectSnapshot: snap)
            }
        }
        
        // Completed all notes: transitions to Stage C and records drill
        XCTAssertEqual(vc.currentStage, .stageC_CompletedItem)
        XCTAssertEqual(vc.stageBannerBadge.currentTitle, "CLOSED-LOOP COMPLETE · EAR & VOICE LOCKED ✓")
        XCTAssertEqual(vc.stageBannerBadge.currentLedColor, AvsTheme.pitchLockedEmerald)
        
        let records = testStore.loadDiscrepancyRecords()
        let matchingRecord = records.first(where: { $0.itemTitle == drill.itemTitle })
        XCTAssertNotNil(matchingRecord, "Completed drill must be persisted to telemetry store")
        XCTAssertEqual(matchingRecord?.itemTitle, drill.itemTitle)
    }
    
    // MARK: - 6. Hardware Strip Controls (Drone & Replay)
    
    func testCelloDroneToggle_updatesStateAndCopy() {
        XCTAssertFalse(pitchEngine.isPlayingDrone)
        XCTAssertEqual(vc.droneToggleButton.title(for: .normal), "🎻 Cello Drone: OFF")
        
        vc.toggleDrone()
        XCTAssertTrue(pitchEngine.isPlayingDrone)
        XCTAssertEqual(vc.droneToggleButton.title(for: .normal), "🎻 Cello Drone: ON ●")
        
        vc.toggleDrone()
        XCTAssertFalse(pitchEngine.isPlayingDrone)
        XCTAssertEqual(vc.droneToggleButton.title(for: .normal), "🎻 Cello Drone: OFF")
    }
    
    func testReplayAudioButton_triggersEnginePlayback() {
        vc.replayCurrentDrillAudio()
        XCTAssertTrue(pitchEngine.isAntiFeedbackMuted, "Replaying target audio must activate anti-feedback muting")
    }
    
    func testViewWillDisappear_stopsCaptureAndDrone() {
        vc.toggleDrone()
        XCTAssertTrue(pitchEngine.isPlayingDrone)
        
        vc.beginAppearanceTransition(false, animated: false)
        vc.endAppearanceTransition()
        XCTAssertFalse(pitchEngine.isPlayingDrone)
        XCTAssertFalse(pitchEngine.isCapturingMicrophone)
    }
    
    // MARK: - 7. Exact Pitch Matching & Weakness Remediation Target
    
    func testStageB_exactPitchMatching_rejectsOctaveError_andFlagsVocalFailure() {
        vc.enterStageBVocalImitation()
        let targetMidi = vc.currentDrill.targetMidiSequence[0]
        
        // Sings one octave higher (+12 semitones) - wrong physical pitch despite same chroma
        let octaveHighMidi = targetMidi + 12
        let octaveHighSnapshot = AcousticPitchSnapshot(
            frequency: AcousticMath.frequency(forMidi: octaveHighMidi),
            midiNote: octaveHighMidi,
            noteName: AcousticMath.noteName(forMidi: octaveHighMidi),
            centsDeviation: 0.0,
            rmsDecibels: -18.0
        )
        
        XCTAssertTrue(vc.vocalFirstTrySuccess)
        vc.pitchEngine(pitchEngine, didDetectSnapshot: octaveHighSnapshot)
        
        // Exact pitch matching must reject the octave offset
        XCTAssertEqual(vc.vocalHoldFrames, 0, "Octave jump must not increment hold frames")
        XCTAssertEqual(vc.vocalNoteStepIndex, 0, "Octave jump must not advance target note")
        XCTAssertFalse(vc.vocalFirstTrySuccess, "Incorrect pitch attempt must invalidate vocalFirstTrySuccess")
    }
    
    func testTargetedWeaknessRemediationDrill_initializesWithTargetItemTitle() {
        let targetedVC = AuralVocalSessionVC(
            profile: testProfile,
            category: .chords,
            targetItemTitle: "Diminished Triad (dim)",
            pitchEngine: pitchEngine,
            persistenceStore: testStore
        )
        _ = targetedVC.view
        
        XCTAssertEqual(targetedVC.currentDrill.itemTitle, "Diminished Triad (dim)")
        XCTAssertEqual(targetedVC.currentDrill.category, .chords)
    }
}
