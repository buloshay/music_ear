import XCTest
import UIKit
import AVFoundation
@testable import AuralVocalStudio

final class ObsidianDualModeWorkbenchTests: XCTestCase {
    
    private var tempDirectoryURL: URL!
    private var testStore: AvsAcousticPersistenceStore!
    private var pitchEngine: PitchDetectorEngine!
    private var vc: AuralVocalSessionVC!
    private let testProfile = UserAcousticProfile(
        lowestMidi: 48, // C3
        highestMidi: 67, // G4
        vocalClassifyName: "Tenor (C3–G4)"
    )
    
    override func setUp() {
        super.setUp()
        tempDirectoryURL = FileManager.default.temporaryDirectory
            .appendingPathComponent("AVS_ObsidianWorkbench_Tests_\(UUID().uuidString)")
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
        _ = vc.view // Load view and hierarchy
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
    
    // MARK: - 1. English Localization & Obsidian Theme Tokens
    
    func testWorkbench_pureEnglishLocalization_andObsidianThemeTokens() {
        // Background must be Obsidian Void (L0 #08090C)
        XCTAssertEqual(vc.view.backgroundColor, AvsTheme.obsidianVoid)
        
        // Title matches active category in English
        XCTAssertEqual(vc.title, "Intervals")
        
        // Stage A badge uses Aural Phosphor (#00F5D4)
        XCTAssertEqual(vc.stageBannerBadge.currentLedColor, AvsTheme.auralPhosphor)
        XCTAssertEqual(vc.stageBannerBadge.currentTitle, "STAGE A (01/02) · EAR RECOGNITION MODE")
        
        // Control bar buttons have Obsidian Elevated background and 0.5pt inner glow border
        XCTAssertEqual(vc.replayAudioButton.backgroundColor, AvsTheme.obsidianElevated)
        XCTAssertEqual(vc.replayAudioButton.layer.borderWidth, 0.5)
        XCTAssertEqual(vc.replayAudioButton.layer.cornerRadius, AvsTheme.cornerRadiusMd)
        XCTAssertEqual(vc.replayAudioButton.style, .standardTactile)
        XCTAssertGreaterThanOrEqual(vc.replayAudioButton.style.minHeight, 50.0)
        
        XCTAssertEqual(vc.droneToggleButton.backgroundColor, AvsTheme.obsidianElevated)
        XCTAssertEqual(vc.droneToggleButton.layer.borderWidth, 0.5)
        XCTAssertEqual(vc.droneToggleButton.layer.cornerRadius, AvsTheme.cornerRadiusMd)
        XCTAssertEqual(vc.droneToggleButton.style, .standardTactile)
        XCTAssertGreaterThanOrEqual(vc.droneToggleButton.style.minHeight, 50.0)
        
        // Verify zero Chinese characters in displayed prompts and readouts
        func containsChinese(_ text: String) -> Bool {
            return text.contains { ("\u{4E00}"..."\u{9FFF}").contains($0) }
        }
        
        let prompt = vc.promptLabel.text ?? ""
        XCTAssertFalse(prompt.isEmpty)
        XCTAssertFalse(containsChinese(prompt), "Prompt must not contain Chinese characters: \(prompt)")
        
        let status = vc.statusReadoutLabel.text ?? ""
        XCTAssertFalse(status.isEmpty)
        XCTAssertFalse(containsChinese(status), "Status readout must not contain Chinese characters: \(status)")
        
        let badgeTitle = vc.stageBannerBadge.currentTitle ?? ""
        XCTAssertFalse(containsChinese(badgeTitle), "Badge title must not contain Chinese characters: \(badgeTitle)")
    }
    
    // MARK: - 2. Sequential State Machine & Audiation Gating (Stage A)
    
    func testStageA_audiationGating_sequentialStateMachine_blocksStageBUntilPassed() {
        // Initial state is Stage A: Ear Recognition (Audiation Gating)
        XCTAssertEqual(vc.currentStage, .stageA_EarRecognition)
        
        // In Stage A, microphone capture must NOT be active
        XCTAssertFalse(vc.pitchEngine.isCapturingMicrophone)
        
        // Microphone pitch snapshots received during Stage A must be ignored
        let targetMidi = vc.currentDrill.targetMidiSequence[0]
        let inTuneSnapshot = AcousticPitchSnapshot(
            frequency: AcousticMath.frequency(forMidi: targetMidi),
            midiNote: targetMidi,
            noteName: AcousticMath.noteName(forMidi: targetMidi),
            centsDeviation: 0.0,
            rmsDecibels: -20.0
        )
        vc.pitchEngine(pitchEngine, didDetectSnapshot: inTuneSnapshot)
        XCTAssertEqual(vc.vocalHoldFrames, 0, "Stage A must ignore pitch detector snapshots")
        XCTAssertEqual(vc.vocalNoteStepIndex, 0)
        
        // Tapping incorrect option: Stage B remains strictly locked
        let correctIdx = vc.currentDrill.correctOptionIndex
        let wrongIdx = (correctIdx + 1) % 4
        vc.handleOptionSelection(at: wrongIdx)
        
        XCTAssertEqual(vc.currentStage, .stageA_EarRecognition, "Stage B must remain locked on incorrect answer")
        XCTAssertFalse(vc.earFirstTrySuccess, "Ear first try success must be flagged false")
        XCTAssertEqual(vc.optionButtons[wrongIdx].backgroundColor, AvsTheme.crimsonAlert)
        XCTAssertEqual(vc.statusReadoutLabel.textColor, AvsTheme.crimsonAlert)
        XCTAssertTrue(vc.statusReadoutLabel.text?.contains("Incorrect") ?? false)
        
        // Tapping correct option: unlocks and transitions to Stage B
        vc.handleOptionSelection(at: correctIdx)
        XCTAssertEqual(vc.currentStage, .stageB_VocalImitation, "Passing Stage A must unlock Stage B")
        XCTAssertEqual(vc.optionButtons[correctIdx].backgroundColor, AvsTheme.pitchLockEmerald)
        XCTAssertEqual(vc.stageBannerBadge.currentLedColor, AvsTheme.vocalWarmth)
    }
    
    // MARK: - 3. Stage A 4-Choice Tactile Pad Selector (>= 50pt min height)
    
    func testStageA_tactilePadButtonGrid_hasFourStandardTactileButtonsWithMinHeight50() {
        XCTAssertEqual(vc.optionButtons.count, 4)
        
        for (i, btn) in vc.optionButtons.enumerated() {
            // Must be instance of AvsTactilePadButton
            XCTAssertTrue(btn is AvsTactilePadButton, "Button \(i) must be an AvsTactilePadButton")
            XCTAssertEqual(btn.style, .standardTactile, "Button \(i) style must be .standardTactile")
            
            // Height floor must be >= 50pt
            XCTAssertGreaterThanOrEqual(btn.style.minHeight, 50.0)
            
            // Resting state background and border
            XCTAssertEqual(btn.backgroundColor, AvsTheme.obsidianElevated)
            XCTAssertEqual(btn.layer.borderWidth, 0.5)
            
            // Primary title and telemetry caption labels should be configured
            let fullTitle = vc.currentDrill.options[i]
            if fullTitle.contains("\n") {
                let parts = fullTitle.components(separatedBy: "\n")
                XCTAssertEqual(btn.primaryTitleLabel.text, parts.first)
                XCTAssertEqual(btn.telemetryCaptionLabel.text, parts.dropFirst().joined(separator: "\n"))
                XCTAssertFalse(btn.telemetryCaptionLabel.isHidden)
            }
        }
    }
    
    // MARK: - 4. Anti-Feedback Muting During Reference Playback
    
    func testStageA_antiFeedbackMuting_dropsBuffersDuringReferencePlayback() {
        // Trigger reference audio playback
        vc.replayCurrentDrillAudio()
        
        // Engine anti-feedback muting must be active during playback
        XCTAssertTrue(pitchEngine.isAntiFeedbackMuted, "Anti-feedback muting must be active during playback")
        
        // While muted, microphone buffers must be discarded
        let format = AVAudioFormat(standardFormatWithSampleRate: 44100.0, channels: 1)!
        let buffer = AVAudioPCMBuffer(pcmFormat: format, frameCapacity: 1024)!
        buffer.frameLength = 1024
        
        var delegateCalled = false
        class TestDelegate: PitchDetectorEngineDelegate {
            var onSnapshot: ((AcousticPitchSnapshot?) -> Void)?
            func pitchEngine(_ engine: PitchDetectorEngine, didDetectSnapshot snapshot: AcousticPitchSnapshot?) {
                onSnapshot?(snapshot)
            }
            func pitchEngine(_ engine: PitchDetectorEngine, didUpdateInputDb db: Float) {}
        }
        let testDel = TestDelegate()
        testDel.onSnapshot = { _ in delegateCalled = true }
        pitchEngine.delegate = testDel
        
        pitchEngine.processMicrophoneBuffer(buffer)
        XCTAssertFalse(delegateCalled, "processMicrophoneBuffer must drop buffers when isAntiFeedbackMuted is true")
        
        // Restore delegate
        pitchEngine.delegate = vc
        pitchEngine.stopReferencePlayback()
        XCTAssertFalse(pitchEngine.isAntiFeedbackMuted)
    }
    
    // MARK: - 5. Physical Vocal Reproduction (Stage B) & Telemetry
    
    func testStageB_physicalVocalReproduction_activatesMicrophone_andDisplaysTargetPeakFrequency() {
        vc.enterStageBVocalImitation()
        
        XCTAssertEqual(vc.currentStage, .stageB_VocalImitation)
        XCTAssertEqual(vc.stageBannerBadge.currentLedColor, AvsTheme.vocalWarmth)
        
        let firstMidi = vc.currentDrill.targetMidiSequence[0]
        let noteName = AcousticMath.noteName(forMidi: firstMidi)
        let noteFreq = AcousticMath.frequency(forMidi: firstMidi)
        
        // Prompt and status readout must display target peak note and frequency
        let expectedFrequencyStr = String(format: "%.1f Hz", noteFreq)
        XCTAssertTrue(vc.promptLabel.text?.contains(noteName) ?? false, "Prompt must display target note name")
        XCTAssertTrue(vc.promptLabel.text?.contains(expectedFrequencyStr) ?? false, "Prompt must display target frequency")
        
        XCTAssertTrue(vc.statusReadoutLabel.text?.contains(noteName) ?? false, "Status must display target note name")
        XCTAssertTrue(vc.statusReadoutLabel.text?.contains(expectedFrequencyStr) ?? false, "Status must display target frequency")
    }
    
    // MARK: - 6. Continuous Pitch Stability Window: Immediate Reset on Pitch Slip
    
    func testStageB_continuousPitchLockWindow_resetsTimerAndFrames_whenPitchSlips() {
        vc.enterStageBVocalImitation()
        let targetMidi = vc.currentDrill.targetMidiSequence[0]
        
        let inTuneSnapshot = AcousticPitchSnapshot(
            frequency: AcousticMath.frequency(forMidi: targetMidi),
            midiNote: targetMidi,
            noteName: AcousticMath.noteName(forMidi: targetMidi),
            centsDeviation: 10.0, // within ±35 cents
            rmsDecibels: -22.0
        )
        
        // Deliver 6 in-tune frames
        for _ in 0..<6 {
            vc.pitchEngine(pitchEngine, didDetectSnapshot: inTuneSnapshot)
        }
        XCTAssertEqual(vc.vocalHoldFrames, 6)
        XCTAssertNotNil(vc.pitchLockStartTime)
        
        // Deliver out-of-tolerance pitch (> 35 cents deviation, e.g. 42 cents)
        let outOfToleranceSnapshot = AcousticPitchSnapshot(
            frequency: AcousticMath.frequency(forMidi: targetMidi),
            midiNote: targetMidi,
            noteName: AcousticMath.noteName(forMidi: targetMidi),
            centsDeviation: 42.0, // exceeds ±35c limit!
            rmsDecibels: -22.0
        )
        vc.pitchEngine(pitchEngine, didDetectSnapshot: outOfToleranceSnapshot)
        
        // Timer and hold frames must reset IMMEDIATELY
        XCTAssertEqual(vc.vocalHoldFrames, 0, "Hold frames must immediately reset to 0 when pitch slips out of tolerance")
        XCTAssertNil(vc.pitchLockStartTime, "pitchLockStartTime must reset to nil when pitch slips")
        XCTAssertFalse(vc.vocalFirstTrySuccess, "vocalFirstTrySuccess must be flagged false on pitch slip")
        XCTAssertEqual(vc.vocalNoteStepIndex, 0, "Step index must not advance")
        XCTAssertEqual(vc.statusReadoutLabel.textColor, AvsTheme.amberWarning)
        
        // Deliver 4 in-tune frames again
        for _ in 0..<4 {
            vc.pitchEngine(pitchEngine, didDetectSnapshot: inTuneSnapshot)
        }
        XCTAssertEqual(vc.vocalHoldFrames, 4)
        XCTAssertNotNil(vc.pitchLockStartTime)
        
        // Deliver nil snapshot (silence)
        vc.pitchEngine(pitchEngine, didDetectSnapshot: nil)
        XCTAssertEqual(vc.vocalHoldFrames, 0, "Hold frames must reset to 0 on silence")
        XCTAssertNil(vc.pitchLockStartTime, "pitchLockStartTime must reset to nil on silence")
    }
    
    // MARK: - 7. 0.6-Second Continuous Pitch Lock (12 Frames at ~20fps)
    
    func testStageB_twelveFrames_triggersPitchLockEmerald_andHaptic() {
        vc.enterStageBVocalImitation()
        let targetMidi = vc.currentDrill.targetMidiSequence[0]
        
        let inTuneSnapshot = AcousticPitchSnapshot(
            frequency: AcousticMath.frequency(forMidi: targetMidi),
            midiNote: targetMidi,
            noteName: AcousticMath.noteName(forMidi: targetMidi),
            centsDeviation: 8.0, // within ±35 cents
            rmsDecibels: -20.0
        )
        
        // 11 frames: accumulating hold (centsGauge needle reflects live deviation without premature lock)
        for f in 1...11 {
            vc.pitchEngine(pitchEngine, didDetectSnapshot: inTuneSnapshot)
            XCTAssertEqual(vc.vocalHoldFrames, f)
            XCTAssertEqual(vc.vocalNoteStepIndex, 0)
            XCTAssertEqual(vc.statusReadoutLabel.textColor, AvsTheme.auralPhosphor)
            XCTAssertTrue(vc.statusReadoutLabel.text?.contains("Target Acquired") == true)
            XCTAssertEqual(vc.centsGaugeView.needleIndicator.backgroundColor, AvsTheme.vocalWarmth)
        }
        
        // 12th frame: triggers pitch lock!
        vc.pitchEngine(pitchEngine, didDetectSnapshot: inTuneSnapshot)
        
        // Target locks and advances to step index 1
        XCTAssertEqual(vc.vocalNoteStepIndex, 1)
        XCTAssertEqual(vc.vocalHoldFrames, 0, "Hold frames reset after note lock")
        XCTAssertNil(vc.pitchLockStartTime, "pitchLockStartTime resets after note lock")
        
        // Cents gauge reflects Pitch Lock Emerald
        XCTAssertEqual(vc.centsGaugeView.needleIndicator.backgroundColor, AvsTheme.pitchLockEmerald)
        XCTAssertTrue(vc.centsGaugeView.isWithinSafeZone)
    }
    
    // MARK: - 8. Duration-Based Pitch Lock Window (>= 0.6s)
    
    func testStageB_durationBasedContinuousPitchLock_locksWhenTimeElapsedExceedsWindow() {
        vc.enterStageBVocalImitation()
        let targetMidi = vc.currentDrill.targetMidiSequence[0]
        
        let inTuneSnapshot = AcousticPitchSnapshot(
            frequency: AcousticMath.frequency(forMidi: targetMidi),
            midiNote: targetMidi,
            noteName: AcousticMath.noteName(forMidi: targetMidi),
            centsDeviation: -12.0, // within ±35 cents
            rmsDecibels: -21.0
        )
        
        // First frame records pitchLockStartTime
        vc.pitchEngine(pitchEngine, didDetectSnapshot: inTuneSnapshot)
        XCTAssertEqual(vc.vocalHoldFrames, 1)
        XCTAssertNotNil(vc.pitchLockStartTime)
        
        // Simulate elapsed time >= 0.6 seconds by setting start time 0.65s in past
        vc.pitchLockStartTime = Date().addingTimeInterval(-0.65)
        
        // Next frame with matching pitch: elapsed time >= 0.6s -> triggers lock!
        vc.pitchEngine(pitchEngine, didDetectSnapshot: inTuneSnapshot)
        
        XCTAssertEqual(vc.vocalNoteStepIndex, 1, "Must advance to step 1 when duration >= 0.6s")
        XCTAssertEqual(vc.vocalHoldFrames, 0)
        XCTAssertNil(vc.pitchLockStartTime)
    }
    
    // MARK: - 9. Complete Drill Persists Bivariate Telemetry and Illuminates Stage C
    
    func testStageB_completeAllNotes_persistsTelemetry_andIlluminatesStageC() {
        vc.enterStageBVocalImitation()
        let drill = vc.currentDrill!
        
        let initialRecord = testStore.loadDiscrepancyRecords().first(where: { $0.itemTitle == drill.itemTitle })
        let initialEar = initialRecord?.earAttempts ?? 0
        let initialVocal = initialRecord?.vocalAttempts ?? 0
        
        // Sings each target note for 12 frames
        for midi in drill.targetMidiSequence {
            let snap = AcousticPitchSnapshot(
                frequency: AcousticMath.frequency(forMidi: midi),
                midiNote: midi,
                noteName: AcousticMath.noteName(forMidi: midi),
                centsDeviation: 4.0,
                rmsDecibels: -20.0
            )
            for _ in 0..<12 {
                vc.pitchEngine(pitchEngine, didDetectSnapshot: snap)
            }
        }
        
        // Transition to Stage C: Completed Item
        XCTAssertEqual(vc.currentStage, .stageC_CompletedItem)
        XCTAssertEqual(vc.stageBannerBadge.currentTitle, "CLOSED-LOOP COMPLETE · EAR & VOICE LOCKED ✓")
        XCTAssertEqual(vc.stageBannerBadge.currentLedColor, AvsTheme.pitchLockEmerald)
        XCTAssertEqual(vc.statusReadoutLabel.textColor, AvsTheme.pitchLockEmerald)
        XCTAssertEqual(vc.statusReadoutLabel.text, "✓ Session Telemetry Persisted")
        
        // Verify persistent store has recorded bivariate telemetry
        let records = testStore.loadDiscrepancyRecords()
        guard let saved = records.first(where: { $0.itemTitle == drill.itemTitle }) else {
            XCTFail("Discrepancy record for \(drill.itemTitle) must be saved in persistence store")
            return
        }
        XCTAssertEqual(saved.earAttempts, initialEar + 1)
        XCTAssertEqual(saved.earCorrect, (initialRecord?.earCorrect ?? 0) + 1)
        XCTAssertEqual(saved.vocalAttempts, initialVocal + 1)
        XCTAssertEqual(saved.vocalFirstTryHit, (initialRecord?.vocalFirstTryHit ?? 0) + 1)
    }
}
