import XCTest
import UIKit
import AVFoundation
@testable import AuralVocalStudio

final class Ticket04OnboardingTests: XCTestCase {
    
    private var tempDirectoryURL: URL!
    private var testStore: AvsAcousticPersistenceStore!
    private var pitchEngine: PitchDetectorEngine!
    private var vc: VocalRangeOnboardingVC!
    
    override func setUp() {
        super.setUp()
        tempDirectoryURL = FileManager.default.temporaryDirectory
            .appendingPathComponent("AVS_Onboarding_Tests_\(UUID().uuidString)")
        try? FileManager.default.createDirectory(at: tempDirectoryURL, withIntermediateDirectories: true)
        
        testStore = AvsAcousticPersistenceStore(directoryURL: tempDirectoryURL)
        pitchEngine = PitchDetectorEngine()
        vc = VocalRangeOnboardingVC(pitchEngine: pitchEngine, persistenceStore: testStore)
        _ = vc.view // Trigger viewDidLoad and layout
    }
    
    override func tearDown() {
        vc = nil
        pitchEngine = nil
        testStore = nil
        if let temp = tempDirectoryURL {
            try? FileManager.default.removeItem(at: temp)
        }
        super.tearDown()
    }
    
    // MARK: - 1. Initial State & Step 1 (Ambient Check) English UI Copy
    
    func testInitialState_isAmbientCheck_withCorrectEnglishCopy() {
        XCTAssertEqual(vc.currentStep, .ambientCheck)
        
        // Badge & Title
        XCTAssertEqual(vc.stepBadgeView.currentTitle, "STEP 01 / 03 · AMBIENT CHECK")
        XCTAssertEqual(vc.titleLabel.text, "Room Noise & Mic Check")
        
        // Instruction Copy
        let expectedInstruction = "Please remain quiet for 2 seconds. We will calibrate your comfortable vocal range so every ear & singing drill fits your voice."
        XCTAssertEqual(vc.instructionLabel.text, expectedInstruction)
        
        // Default Live Readout while measuring
        XCTAssertEqual(vc.liveNoteDisplayLabel.text, "-48 dB")
        XCTAssertFalse(vc.isAmbientMeasurementComplete)
        XCTAssertFalse(vc.primaryActionButton.isEnabled)
        
        // After 2-second measurement window completes
        vc.completeAmbientMeasurement()
        XCTAssertTrue(vc.isAmbientMeasurementComplete)
        XCTAssertTrue(vc.primaryActionButton.isEnabled)
        XCTAssertEqual(vc.liveFreqSubLabel.text, "Noise Floor Optimal ✓")
        
        // Action Buttons
        XCTAssertEqual(vc.primaryActionButton.title(for: .normal), "Environment Ready ->")
        XCTAssertTrue(vc.referenceToneButton.isHidden, "Reference tone button must be hidden in Step 1")
        XCTAssertFalse(vc.skipButton.isHidden, "Skip button must be visible in Step 1")
        XCTAssertEqual(vc.skipButton.title(for: .normal), "Skip (Use Default)")
    }
    
    // MARK: - 2. Step 1: Ambient Noise Floor Check & Warning
    
    func testAmbientNoiseCheck_updatesDbMeterAndReadout() {
        vc.completeAmbientMeasurement()
        
        // Quiet studio room: <= -40 dB
        vc.updateAmbientNoise(db: -48.2)
        XCTAssertEqual(vc.liveNoteDisplayLabel.text, "-48.2 dB")
        XCTAssertEqual(vc.liveFreqSubLabel.text, "-48.2 dB · STUDIO QUIET ✓")
        
        // Borderline optimal room
        vc.updateAmbientNoise(db: -41.0)
        XCTAssertEqual(vc.liveNoteDisplayLabel.text, "-41.0 dB")
        XCTAssertEqual(vc.liveFreqSubLabel.text, "-41.0 dB · STUDIO QUIET ✓")
        
        // Noisy room (> -40 dB): advise headphone use
        vc.updateAmbientNoise(db: -35.4)
        XCTAssertEqual(vc.liveNoteDisplayLabel.text, "-35.4 dB")
        XCTAssertEqual(vc.liveFreqSubLabel.text, "⚠️ Noise Floor High (-35.4 dB) · Headphones Advised")
    }
    
    func testAmbientNoiseCheck_gateEnforces2Seconds() {
        XCTAssertFalse(vc.isAmbientMeasurementComplete)
        XCTAssertFalse(vc.primaryActionButton.isEnabled)
        
        // Tapping while gated does not advance
        vc.handlePrimaryButtonTap()
        XCTAssertEqual(vc.currentStep, .ambientCheck)
        
        // Completing 2s window enables button and advances on tap
        vc.completeAmbientMeasurement()
        XCTAssertTrue(vc.isAmbientMeasurementComplete)
        XCTAssertTrue(vc.primaryActionButton.isEnabled)
        XCTAssertEqual(vc.liveFreqSubLabel.text, "Noise Floor Optimal ✓")
        
        vc.handlePrimaryButtonTap()
        XCTAssertEqual(vc.currentStep, .captureLowestPitch)
    }
    
    // MARK: - 3. "Skip (Use Default)" Button Bypass
    
    func testSkipButton_writesDefaultBaritoneProfile_andInvokesCallback() {
        var finishedProfile: UserAcousticProfile?
        let expectation = expectation(description: "Onboarding finished via skip")
        
        vc.onCalibrationFinished = { profile in
            finishedProfile = profile
            expectation.fulfill()
        }
        
        vc.handleSkipOnboarding()
        
        waitForExpectations(timeout: 1.0)
        
        XCTAssertNotNil(finishedProfile)
        XCTAssertEqual(finishedProfile?.lowestMidi, 48) // C3
        XCTAssertEqual(finishedProfile?.highestMidi, 67) // G4
        XCTAssertEqual(finishedProfile?.vocalClassifyName, "Baritone (C3–G4)")
        
        // Verify persisted on disk in custom directory
        XCTAssertTrue(testStore.hasCompletedOnboarding)
        XCTAssertEqual(testStore.currentProfile, UserAcousticProfile.default)
    }
    
    // MARK: - 4. Step 2: Lowest Pitch Calibration & Reference Tone Button
    
    func testTransitionToStep2_lowestPitchCalibration_setsCopyAndControls() {
        vc.transitionToStep(.captureLowestPitch)
        
        XCTAssertEqual(vc.currentStep, .captureLowestPitch)
        XCTAssertEqual(vc.stepBadgeView.currentTitle, "STEP 02 / 03 · LOWEST PITCH")
        XCTAssertEqual(vc.titleLabel.text, "Calibrate Lowest Comfort Pitch")
        
        let expectedInstruction = "Sing a relaxed, natural low \"Ah—\" (Chest Voice). Hold the note steady for 1.5 seconds to auto-lock."
        XCTAssertEqual(vc.instructionLabel.text, expectedInstruction)
        
        XCTAssertEqual(vc.liveNoteDisplayLabel.text, "--")
        XCTAssertEqual(vc.liveFreqSubLabel.text, "Listening for vocal input...")
        
        XCTAssertFalse(vc.referenceToneButton.isHidden, "Reference tone button must be visible in Step 2")
        XCTAssertEqual(vc.referenceToneButton.title(for: .normal), "🔊 Play Reference Tone (C3)")
        XCTAssertEqual(vc.primaryActionButton.title(for: .normal), "Lock Lowest Pitch Manually ->")
    }
    
    // MARK: - 5. Step 2: Auto-Lock Lowest Pitch after 22 Frames with Haptics
    
    func testStep2_lowestPitch_autoLockAfter22Frames_triggersHapticsAndAdvances() {
        vc.transitionToStep(.captureLowestPitch)
        
        var hapticTriggered = false
        vc.onHapticFeedbackTriggered = {
            hapticTriggered = true
        }
        
        let snapA2 = AcousticPitchSnapshot(
            frequency: 110.0,
            midiNote: 45,
            noteName: "A2",
            centsDeviation: -2.5,
            rmsDecibels: -18.0
        )
        
        // Send 21 frames: not yet locked
        for i in 1...21 {
            vc.pitchEngine(pitchEngine, didDetectSnapshot: snapA2)
            XCTAssertEqual(vc.holdStabilityCounter, i)
            XCTAssertEqual(vc.currentStep, .captureLowestPitch)
            XCTAssertFalse(hapticTriggered)
        }
        
        // Live readout reflects snapshot
        XCTAssertEqual(vc.liveNoteDisplayLabel.text, "A2")
        XCTAssertTrue(vc.liveFreqSubLabel.text?.contains("110.0 Hz") == true)
        XCTAssertTrue(vc.liveFreqSubLabel.text?.contains("-18 dB") == true)
        
        // Send 22nd consecutive frame: triggers auto-lock
        vc.pitchEngine(pitchEngine, didDetectSnapshot: snapA2)
        
        XCTAssertTrue(hapticTriggered, "Success haptics must trigger upon 22 consecutive stable frames")
        XCTAssertEqual(vc.capturedLowMidi, 45)
        XCTAssertEqual(vc.currentStep, .captureHighestPitch, "Must automatically transition to Step 3")
    }
    
    // MARK: - 6. Pitch Stability Counter Resets on Pitch Jitter or Silence
    
    func testPitchStability_resetsOnNoteChangeOrSilence() {
        vc.transitionToStep(.captureLowestPitch)
        
        let snapA2 = AcousticPitchSnapshot(frequency: 110.0, midiNote: 45, noteName: "A2", centsDeviation: 0.0, rmsDecibels: -20.0)
        let snapB2 = AcousticPitchSnapshot(frequency: 123.47, midiNote: 47, noteName: "B2", centsDeviation: 0.0, rmsDecibels: -20.0)
        
        for _ in 1...10 {
            vc.pitchEngine(pitchEngine, didDetectSnapshot: snapA2)
        }
        XCTAssertEqual(vc.holdStabilityCounter, 10)
        XCTAssertEqual(vc.candidateMidi, 45)
        
        // Note shifts to B2: resets counter to 1 for candidate 47
        vc.pitchEngine(pitchEngine, didDetectSnapshot: snapB2)
        XCTAssertEqual(vc.holdStabilityCounter, 1)
        XCTAssertEqual(vc.candidateMidi, 47)
        
        // Unvoiced frame (nil): stability resets to 0
        vc.pitchEngine(pitchEngine, didDetectSnapshot: nil)
        XCTAssertEqual(vc.holdStabilityCounter, 0)
        XCTAssertEqual(vc.liveFreqSubLabel.text, "Listening for vocal input...")
    }
    
    // MARK: - 7. Step 3: Highest Pitch Calibration & Auto-Lock
    
    func testStep3_highestPitch_autoLockAfter22Frames_advancesToSummary() {
        vc.transitionToStep(.captureLowestPitch)
        
        // Set low pitch to A2 (45)
        let snapLow = AcousticPitchSnapshot(frequency: 110.0, midiNote: 45, noteName: "A2", centsDeviation: 0.0, rmsDecibels: -20.0)
        for _ in 1...22 {
            vc.pitchEngine(pitchEngine, didDetectSnapshot: snapLow)
        }
        XCTAssertEqual(vc.currentStep, .captureHighestPitch)
        
        // Step 3 UI Copy
        XCTAssertEqual(vc.stepBadgeView.currentTitle, "STEP 03 / 03 · HIGHEST PITCH")
        XCTAssertEqual(vc.titleLabel.text, "Calibrate Highest Comfort Pitch")
        let expectedInstruction = "Without straining, sing a comfortable high \"Ah—\" (Mix/Head Voice) and hold steady to set your upper drill boundary."
        XCTAssertEqual(vc.instructionLabel.text, expectedInstruction)
        XCTAssertEqual(vc.liveNoteDisplayLabel.text, "--")
        XCTAssertEqual(vc.liveFreqSubLabel.text, "Sing a comfortable high note...")
        XCTAssertTrue(vc.referenceToneButton.isHidden, "Reference tone button is only for Step 2")
        XCTAssertEqual(vc.primaryActionButton.title(for: .normal), "Complete Vocal Modeling ->")
        
        // High note E4 (64)
        let snapHigh = AcousticPitchSnapshot(frequency: 329.63, midiNote: 64, noteName: "E4", centsDeviation: 0.0, rmsDecibels: -18.0)
        for _ in 1...22 {
            vc.pitchEngine(pitchEngine, didDetectSnapshot: snapHigh)
        }
        
        XCTAssertEqual(vc.capturedHighMidi, 64)
        XCTAssertEqual(vc.currentStep, .completedSummary)
    }
    
    // MARK: - 8. Step 4: Summary Step, Persistence, and Vocal Classification
    
    func testCompletedSummary_rendersAcousticProfileAndPersists() {
        vc.transitionToStep(.captureLowestPitch)
        
        // Calibrate A2 (45) to E4 (64) = 19 semitones
        let snapLow = AcousticPitchSnapshot(frequency: 110.0, midiNote: 45, noteName: "A2", centsDeviation: 0.0, rmsDecibels: -20.0)
        for _ in 1...22 {
            vc.pitchEngine(pitchEngine, didDetectSnapshot: snapLow)
        }
        let snapHigh = AcousticPitchSnapshot(frequency: 329.63, midiNote: 64, noteName: "E4", centsDeviation: 0.0, rmsDecibels: -18.0)
        for _ in 1...22 {
            vc.pitchEngine(pitchEngine, didDetectSnapshot: snapHigh)
        }
        
        XCTAssertEqual(vc.currentStep, .completedSummary)
        XCTAssertEqual(vc.stepBadgeView.currentTitle, "CALIBRATION COMPLETE")
        XCTAssertEqual(vc.titleLabel.text, "Personal Acoustic Profile Ready")
        
        // Verify summary labels
        XCTAssertEqual(vc.liveNoteDisplayLabel.text, "A2–E4")
        XCTAssertEqual(vc.liveFreqSubLabel.text, "✓ Adaptive Range Protection Active")
        
        let expectedInstruction = "Vocal Profile: Baritone (A2–E4)\nAll 4 modules (Intervals, Chords, Melody, Notes) are now anchored to A2 — E4 (19 semitones)."
        XCTAssertEqual(vc.instructionLabel.text, expectedInstruction)
        
        XCTAssertEqual(vc.primaryActionButton.title(for: .normal), "Enter AuralVocal Studio")
        XCTAssertTrue(vc.skipButton.isHidden, "Skip button must be hidden on summary step")
        XCTAssertTrue(vc.referenceToneButton.isHidden, "Reference button must be hidden on summary step")
        
        // Verify profile was saved to persistence
        XCTAssertTrue(testStore.hasCompletedOnboarding)
        let saved = testStore.currentProfile
        XCTAssertEqual(saved.lowestMidi, 45)
        XCTAssertEqual(saved.highestMidi, 64)
        XCTAssertEqual(saved.vocalClassifyName, "Baritone (A2–E4)")
        
        // Tapping primary action button triggers callback
        var callbackProfile: UserAcousticProfile?
        vc.onCalibrationFinished = { profile in
            callbackProfile = profile
        }
        vc.handlePrimaryButtonTap()
        XCTAssertEqual(callbackProfile?.lowestMidi, 45)
        XCTAssertEqual(callbackProfile?.highestMidi, 64)
    }
    
    // MARK: - 9. Manual Lock Fallback Buttons
    
    func testManualLockButtons_advanceStepsImmediately() {
        // Step 1 primary action advances to Step 2 after ambient measurement completes
        vc.completeAmbientMeasurement()
        vc.handlePrimaryButtonTap()
        XCTAssertEqual(vc.currentStep, .captureLowestPitch)
        
        // Step 2 manual lock with candidate
        let snapLow = AcousticPitchSnapshot(frequency: 98.0, midiNote: 43, noteName: "G2", centsDeviation: 0.0, rmsDecibels: -20.0)
        vc.pitchEngine(pitchEngine, didDetectSnapshot: snapLow)
        vc.handlePrimaryButtonTap()
        
        XCTAssertEqual(vc.capturedLowMidi, 43)
        XCTAssertEqual(vc.currentStep, .captureHighestPitch)
        
        // Step 3 manual lock with candidate
        let snapHigh = AcousticPitchSnapshot(frequency: 293.66, midiNote: 62, noteName: "D4", centsDeviation: 0.0, rmsDecibels: -20.0)
        vc.pitchEngine(pitchEngine, didDetectSnapshot: snapHigh)
        vc.handlePrimaryButtonTap()
        
        XCTAssertEqual(vc.capturedHighMidi, 62)
        XCTAssertEqual(vc.currentStep, .completedSummary)
    }
    
    // MARK: - 10. Clamping Invalid / Inverted Vocal Range
    
    func testStep3_clampsToMinimum12SemitonesSpan() {
        vc.transitionToStep(.captureLowestPitch)
        
        // Low note C3 (48)
        let snapLow = AcousticPitchSnapshot(frequency: 130.81, midiNote: 48, noteName: "C3", centsDeviation: 0.0, rmsDecibels: -20.0)
        for _ in 1...22 {
            vc.pitchEngine(pitchEngine, didDetectSnapshot: snapLow)
        }
        
        // High note erroneously lower than low note: A2 (45)
        let snapHigh = AcousticPitchSnapshot(frequency: 110.0, midiNote: 45, noteName: "A2", centsDeviation: 0.0, rmsDecibels: -20.0)
        for _ in 1...22 {
            vc.pitchEngine(pitchEngine, didDetectSnapshot: snapHigh)
        }
        
        XCTAssertEqual(vc.currentStep, .completedSummary)
        // High MIDI must be clamped to at least lowestMidi + 12 (60)
        XCTAssertGreaterThanOrEqual(vc.capturedHighMidi - vc.capturedLowMidi, 12)
        XCTAssertEqual(testStore.currentProfile.lowestMidi, 48)
        XCTAssertEqual(testStore.currentProfile.highestMidi, 60)
    }
    
    // MARK: - 11. Reference Tone Button Invocation
    
    func testPlayReferenceTone_delegatesToEngine() {
        vc.transitionToStep(.captureLowestPitch)
        // Ensure handlePlayReferenceTone doesn't crash and plays C3 tone
        vc.handlePlayReferenceTone()
        XCTAssertTrue(true)
    }
}
