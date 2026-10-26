import XCTest
import UIKit
@testable import AuralVocalStudio

final class ObsidianVocalGymSandboxTests: XCTestCase {
    
    private var tempDirectoryURL: URL!
    private var testStore: AvsAcousticPersistenceStore!
    
    override func setUp() {
        super.setUp()
        tempDirectoryURL = FileManager.default.temporaryDirectory
            .appendingPathComponent("AVS_ObsidianVocalGym_Tests_\(UUID().uuidString)")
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
    
    // MARK: - 1. Title, Navigation, and Obsidian Canvas Background
    
    func testVocalGym_screenTitleAndNavigationAndCanvasBackground() {
        let vc = VocalPitchSandboxVC(persistenceStore: testStore)
        _ = vc.view
        
        XCTAssertEqual(vc.title, "Vocal Gym", "Screen title must match Obsidian English specification")
        XCTAssertEqual(vc.navigationItem.title, "Vocal Gym", "Navigation title must match Obsidian English specification")
        XCTAssertEqual(vc.view.backgroundColor, AvsTheme.obsidianVoid, "Root background must be Obsidian Void (L0 #08090C)")
    }
    
    // MARK: - 2. Top Pattern & Transpose Rack (AvsObsidianCardView)
    
    func testVocalGym_patternAndTransposeRack_isObsidianCardView_withoutCornerScrews() {
        let vc = VocalPitchSandboxVC(persistenceStore: testStore)
        _ = vc.view
        
        // Pattern rack card
        XCTAssertEqual(vc.patternRackView.layer.cornerRadius, AvsTheme.cardCornerRadius)
        XCTAssertEqual(vc.patternRackView.layer.borderWidth, 0.5)
        XCTAssertNotNil(vc.patternRackView.blurEffectView, "Pattern rack must contain blur effect view")
        
        // Pattern segment
        XCTAssertEqual(vc.patternSegment.numberOfSegments, 3)
        XCTAssertEqual(vc.patternSegment.titleForSegment(at: 0), "5-Tone Scale")
        XCTAssertEqual(vc.patternSegment.titleForSegment(at: 1), "Octave Arpeggio")
        XCTAssertEqual(vc.patternSegment.titleForSegment(at: 2), "Sustain Hold")
        
        // Verify 50pt height constraint for pattern segment & card view alias
        let segmentHeight = vc.patternSegment.constraints.first { $0.firstAttribute == .height }?.constant
        XCTAssertEqual(segmentHeight, 50.0, "patternSegment constraint must be >= 50pt to comply with Universal Height Floor")
        XCTAssertTrue(vc.patternCardView === vc.patternRackView, "patternCardView alias must point to patternRackView")
        let rackHeight = vc.patternRackView.constraints.first { $0.firstAttribute == .height }?.constant
        XCTAssertGreaterThanOrEqual(rackHeight ?? 0, 134.0, "patternRackView height must accommodate 50pt segment and transpose controls")
        
        // Pattern offsets
        vc.patternSegment.selectedSegmentIndex = 0
        vc.patternSegment.sendActions(for: .valueChanged)
        XCTAssertEqual(vc.activePatternOffsets, [0, 2, 4, 5, 7, 5, 4, 2, 0])
        
        vc.patternSegment.selectedSegmentIndex = 1
        vc.patternSegment.sendActions(for: .valueChanged)
        XCTAssertEqual(vc.activePatternOffsets, [0, 4, 7, 12, 7, 4, 0])
        
        vc.patternSegment.selectedSegmentIndex = 2
        vc.patternSegment.sendActions(for: .valueChanged)
        XCTAssertEqual(vc.activePatternOffsets, [0, 0, 0, 0])
    }
    
    // MARK: - 3. Transpose Controls (50pt Tactile Pad Buttons & Key Center)
    
    func testVocalGym_transposeControls_enforces50ptHeightAndUpdatesKeyCenter() {
        let vc = VocalPitchSandboxVC(persistenceStore: testStore)
        _ = vc.view
        
        // Buttons must be AvsTactilePadButton with min-height 50pt
        XCTAssertEqual(vc.transposeDownButton.style, .standardTactile)
        XCTAssertGreaterThanOrEqual(vc.transposeDownButton.style.minHeight, 50.0)
        XCTAssertEqual(vc.transposeUpButton.style, .standardTactile)
        XCTAssertGreaterThanOrEqual(vc.transposeUpButton.style.minHeight, 50.0)
        
        // Explicit height constraint check
        let downHeight = vc.transposeDownButton.constraints.first { $0.firstAttribute == .height }?.constant
        let upHeight = vc.transposeUpButton.constraints.first { $0.firstAttribute == .height }?.constant
        XCTAssertEqual(downHeight, 50.0, "transposeDownButton constraint must be 50pt")
        XCTAssertEqual(upHeight, 50.0, "transposeUpButton constraint must be 50pt")
        
        // Button titles
        XCTAssertTrue(vc.transposeDownButton.title(for: .normal)?.contains("Flat") == true)
        XCTAssertTrue(vc.transposeUpButton.title(for: .normal)?.contains("Sharp") == true)
        
        // Key Center formatting
        XCTAssertEqual(vc.keyCenterLabel.font, AvsTheme.telemetryMonoFont)
        XCTAssertEqual(vc.keyCenterLabel.textColor, AvsTheme.auralPhosphor)
        let initialNote = AcousticMath.noteName(forMidi: vc.baseMidi)
        XCTAssertTrue(vc.keyCenterLabel.text?.contains(initialNote) == true)
        
        // Transpose Up
        let startMidi = vc.baseMidi
        vc.transposeUpButton.sendActions(for: .touchUpInside)
        XCTAssertEqual(vc.baseMidi, startMidi + 1)
        let upNote = AcousticMath.noteName(forMidi: startMidi + 1)
        XCTAssertTrue(vc.keyCenterLabel.text?.contains(upNote) == true)
        
        // Transpose Down
        vc.transposeDownButton.sendActions(for: .touchUpInside)
        XCTAssertEqual(vc.baseMidi, startMidi)
        XCTAssertTrue(vc.keyCenterLabel.text?.contains(initialNote) == true)
    }
    
    // MARK: - 4. 60FPS Pitch Canvas (RealTimePitchCanvasView)
    
    func testVocalGym_realTimePitchCanvasView_obsidianStyling_splineCurve_andLeadingParticle() {
        let canvas = RealTimePitchCanvasView(frame: CGRect(x: 0, y: 0, width: 320, height: 215))
        canvas.configureTargets(midiSequence: [60, 62, 64], currentStepIndex: 1)
        canvas.layoutIfNeeded()
        
        // Styling
        XCTAssertEqual(canvas.backgroundColor, AvsTheme.oscilloscopeWellBg)
        XCTAssertEqual(canvas.layer.cornerRadius, AvsTheme.cardCornerRadius)
        XCTAssertEqual(canvas.layer.borderWidth, 0.5)
        
        // Trace layer styling (Vocal Warmth coral)
        XCTAssertEqual(canvas.vocalTraceLayer.strokeColor, AvsTheme.vocalWarmth.cgColor)
        XCTAssertEqual(canvas.vocalTraceLayer.lineWidth, 3.0)
        
        // Leading particle layer exists
        XCTAssertNotNil(canvas.leadingParticleLayer)
        XCTAssertEqual(canvas.leadingParticleLayer.fillColor, AvsTheme.vocalWarmth.cgColor)
        XCTAssertTrue(canvas.leadingParticleLayer.isHidden, "Leading particle must be hidden initially")
        
        // Feed pitch data
        canvas.appendDetectedMidiFloat(60.0)
        XCTAssertEqual(canvas.pitchHistory.count, 1)
        
        // Stream second point -> builds spline curve and shows leading particle
        canvas.appendDetectedMidiFloat(60.5)
        canvas.layoutIfNeeded()
        XCTAssertEqual(canvas.pitchHistory.count, 2)
        XCTAssertNotNil(canvas.vocalTraceLayer.path, "Trace layer should render path when 2+ points exist")
        XCTAssertFalse(canvas.leadingParticleLayer.isHidden, "Leading particle must be visible when valid pitch exists")
        XCTAssertNotNil(canvas.leadingParticleLayer.path, "Leading particle must have a circular path at leading position")
        
        // Reset
        canvas.resetTrace()
        XCTAssertTrue(canvas.pitchHistory.isEmpty)
        XCTAssertNil(canvas.vocalTraceLayer.path)
        XCTAssertTrue(canvas.leadingParticleLayer.isHidden)
    }
    
    // MARK: - 5. Cents Deviation Gauge (AvsCentsGaugeBarView)
    
    func testVocalGym_centsGaugeBarView_inTuneEmeraldGlow_andStatusLabels() {
        let gauge = AvsCentsGaugeBarView(frame: CGRect(x: 0, y: 0, width: 300, height: 44))
        gauge.layoutIfNeeded()
        
        // Idle
        gauge.updateCents(nil, isMatched: false)
        XCTAssertFalse(gauge.isWithinSafeZone)
        XCTAssertEqual(gauge.safeZoneView.layer.shadowOpacity, 0.0)
        XCTAssertEqual(gauge.needleIndicator.backgroundColor, AvsTheme.textMuted)
        
        // In-tune locked (+10 cents)
        gauge.updateCents(10.0, isMatched: true)
        XCTAssertTrue(gauge.isWithinSafeZone)
        XCTAssertGreaterThan(gauge.safeZoneView.layer.shadowOpacity, 0.5)
        XCTAssertEqual(gauge.needleIndicator.backgroundColor, AvsTheme.pitchLockEmerald)
        XCTAssertTrue(gauge.centerLabel.text?.contains("LOCKED") == true)
        
        // Adjusting (+30 cents, within safe zone but not matched)
        gauge.updateCents(30.0, isMatched: false)
        XCTAssertTrue(gauge.isWithinSafeZone)
        XCTAssertEqual(gauge.needleIndicator.backgroundColor, AvsTheme.vocalWarmth)
        XCTAssertTrue(gauge.centerLabel.text?.contains("ADJUSTING") == true)
        
        // Out of tune (+45 cents, outside safe zone)
        gauge.updateCents(45.0, isMatched: false)
        XCTAssertFalse(gauge.isWithinSafeZone)
        XCTAssertEqual(gauge.safeZoneView.layer.shadowOpacity, 0.0)
        XCTAssertEqual(gauge.needleIndicator.backgroundColor, AvsTheme.vocalWarmth)
        XCTAssertTrue(gauge.centerLabel.text?.contains("ADJUSTING") == true)
    }
    
    // MARK: - 6. Action Buttons: 50pt Play Guide & 54pt Primary Workout CTA
    
    func testVocalGym_actionButtons_touchTargetFloorsAndMicStates() {
        let vc = VocalPitchSandboxVC(persistenceStore: testStore)
        _ = vc.view
        
        // Play Guide Button (50pt)
        XCTAssertEqual(vc.playGuideButton.style, .standardTactile)
        let guideHeight = vc.playGuideButton.constraints.first { $0.firstAttribute == .height }?.constant
        XCTAssertEqual(guideHeight, 50.0, "Play Guide button constraint must be 50pt")
        XCTAssertTrue(vc.playGuideButton.title(for: .normal)?.contains("Piano Guide Track") == true)
        
        // Microphone Primary CTA (54pt)
        XCTAssertEqual(vc.toggleMicButton.style, .primaryWorkout, "Mic toggle CTA must be primaryWorkout style")
        XCTAssertEqual(vc.toggleMicButton.style.minHeight, 54.0)
        let micHeight = vc.toggleMicButton.constraints.first { $0.firstAttribute == .height }?.constant
        XCTAssertEqual(micHeight, 54.0, "Mic toggle CTA constraint must be 54pt")
        
        // Stopped state initial
        XCTAssertFalse(vc.isRunningMic)
        XCTAssertTrue(vc.toggleMicButton.title(for: .normal)?.contains("Start Live Vocal Pitch Monitor") == true)
        XCTAssertEqual(vc.toggleMicButton.backgroundColor, AvsTheme.auralPhosphor)
        
        // Tap to start mic
        vc.toggleMicButton.sendActions(for: .touchUpInside)
        XCTAssertTrue(vc.isRunningMic)
        XCTAssertTrue(vc.toggleMicButton.title(for: .normal)?.contains("Microphone Active (Tap to Pause)") == true)
        XCTAssertEqual(vc.toggleMicButton.backgroundColor, AvsTheme.vocalWarmth)
        
        // Tap to pause mic
        vc.toggleMicButton.sendActions(for: .touchUpInside)
        XCTAssertFalse(vc.isRunningMic)
        XCTAssertTrue(vc.toggleMicButton.title(for: .normal)?.contains("Start Live Vocal Pitch Monitor") == true)
        XCTAssertEqual(vc.toggleMicButton.backgroundColor, AvsTheme.auralPhosphor)
    }
    
    // MARK: - 7. Delegate Snapshot & Telemetry
    
    func testVocalGym_pitchDetectorDelegate_updatesTelemetryAndGauge() {
        let vc = VocalPitchSandboxVC(persistenceStore: testStore)
        _ = vc.view
        
        let snap = AcousticPitchSnapshot(
            frequency: 220.0,
            midiNote: 57, // A3
            noteName: "A3",
            centsDeviation: 4.0,
            rmsDecibels: -14.2
        )
        
        vc.pitchEngine(vc.pitchEngine, didDetectSnapshot: snap)
        
        XCTAssertEqual(vc.gaugeView.currentCents, 4.0)
        XCTAssertTrue(vc.gaugeView.isWithinSafeZone)
        XCTAssertTrue(vc.telemetryReadoutLabel.text?.contains("LIVE F0: 220.0 Hz") == true)
        XCTAssertTrue(vc.telemetryReadoutLabel.text?.contains("A3") == true)
        XCTAssertTrue(vc.telemetryReadoutLabel.text?.contains("-14.2 dB") == true)
    }
    
    // MARK: - 8. Lifecycle Teardown
    
    func testVocalGym_viewWillDisappear_stopsAudioAndResetsTrace() {
        let vc = VocalPitchSandboxVC(persistenceStore: testStore)
        _ = vc.view
        
        vc.toggleMicButton.sendActions(for: .touchUpInside)
        XCTAssertTrue(vc.isRunningMic)
        
        vc.viewWillDisappear(false)
        XCTAssertFalse(vc.isRunningMic)
        XCTAssertNil(vc.gaugeView.currentCents)
        XCTAssertTrue(vc.toggleMicButton.title(for: .normal)?.contains("Start Live Vocal Pitch Monitor") == true)
    }
    
    // MARK: - 9. 0.6s Pitch Lock Invariant
    
    func testVocalGym_pitchLockInvariant_requiresSustainedSafeZoneHoldForPointSixSeconds() {
        let vc = VocalPitchSandboxVC(persistenceStore: testStore)
        _ = vc.view
        
        var simulatedTime: TimeInterval = 100.0
        vc.currentTimeProvider = { simulatedTime }
        
        // 1. Snapshot within ±35 cents but held for < 0.6s
        let snap1 = AcousticPitchSnapshot(
            frequency: 261.63,
            midiNote: 60,
            noteName: "C4",
            centsDeviation: 12.0,
            rmsDecibels: -18.0
        )
        vc.pitchEngine(vc.pitchEngine, didDetectSnapshot: snap1)
        
        XCTAssertTrue(vc.gaugeView.isWithinSafeZone)
        XCTAssertFalse(vc.isPitchLocked, "Must not lock pitch on instantaneous arrival (< 0.6s)")
        XCTAssertTrue(vc.gaugeView.centerLabel.text?.contains("HOLD...") == true, "Gauge label must indicate hold/in-tune state when < 0.6s")
        XCTAssertEqual(vc.gaugeView.needleIndicator.backgroundColor, AvsTheme.vocalWarmth)
        
        // 2. Advance time by 0.3s (total 0.3s < 0.6s) -> still holding
        simulatedTime += 0.30
        let snap2 = AcousticPitchSnapshot(
            frequency: 261.80,
            midiNote: 60,
            noteName: "C4",
            centsDeviation: 8.0,
            rmsDecibels: -17.5
        )
        vc.pitchEngine(vc.pitchEngine, didDetectSnapshot: snap2)
        XCTAssertTrue(vc.gaugeView.isWithinSafeZone)
        XCTAssertFalse(vc.isPitchLocked, "Must remain unlocked when held for only 0.30s")
        XCTAssertTrue(vc.gaugeView.centerLabel.text?.contains("HOLD...") == true)
        
        // 3. Advance time to 0.65s (>= 0.6s sustained hold) -> locks in tune!
        simulatedTime += 0.35 // total duration from start: 0.65s
        let snap3 = AcousticPitchSnapshot(
            frequency: 262.00,
            midiNote: 60,
            noteName: "C4",
            centsDeviation: 5.0,
            rmsDecibels: -17.0
        )
        vc.pitchEngine(vc.pitchEngine, didDetectSnapshot: snap3)
        XCTAssertTrue(vc.gaugeView.isWithinSafeZone)
        XCTAssertTrue(vc.isPitchLocked, "Must lock pitch after >= 0.6s sustained hold in safe zone")
        XCTAssertTrue(vc.gaugeView.centerLabel.text?.contains("LOCKED ✓") == true)
        XCTAssertEqual(vc.gaugeView.needleIndicator.backgroundColor, AvsTheme.pitchLockEmerald)
        
        // 4. Pitch deviation drops outside safe zone (e.g. +42 cents) -> immediately resets hold
        simulatedTime += 0.10
        let snapOut = AcousticPitchSnapshot(
            frequency: 268.00,
            midiNote: 60,
            noteName: "C4",
            centsDeviation: 42.0,
            rmsDecibels: -16.0
        )
        vc.pitchEngine(vc.pitchEngine, didDetectSnapshot: snapOut)
        XCTAssertFalse(vc.gaugeView.isWithinSafeZone)
        XCTAssertFalse(vc.isPitchLocked, "Must break pitch lock when deviation exceeds ±35c")
        XCTAssertNil(vc.safeZoneHoldStartTime, "Hold start time must be reset")
        XCTAssertTrue(vc.gaugeView.centerLabel.text?.contains("ADJUSTING") == true)
        
        // 5. Returning to safe zone restarts the 0.6s timer
        simulatedTime += 0.10
        vc.pitchEngine(vc.pitchEngine, didDetectSnapshot: snap3)
        XCTAssertTrue(vc.gaugeView.isWithinSafeZone)
        XCTAssertFalse(vc.isPitchLocked, "Must restart hold duration timer from 0s")
        XCTAssertTrue(vc.gaugeView.centerLabel.text?.contains("HOLD...") == true)
        
        // 6. Signal lost (nil snapshot) resets hold
        vc.pitchEngine(vc.pitchEngine, didDetectSnapshot: nil)
        XCTAssertFalse(vc.isPitchLocked)
        XCTAssertNil(vc.safeZoneHoldStartTime)
        XCTAssertNil(vc.gaugeView.currentCents)
    }
}
