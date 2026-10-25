import XCTest
import AVFoundation
@testable import AuralVocalStudio

final class Ticket01AcousticEngineTests: XCTestCase {

    // MARK: - Test Helpers
    
    private func makeSineBuffer(
        frequency: Float,
        sampleRate: Double = 44100.0,
        frameCount: Int = 2048,
        amplitude: Float = 0.5
    ) -> AVAudioPCMBuffer {
        let format = AVAudioFormat(standardFormatWithSampleRate: sampleRate, channels: 1)!
        let buffer = AVAudioPCMBuffer(pcmFormat: format, frameCapacity: AVAudioFrameCount(frameCount))!
        buffer.frameLength = AVAudioFrameCount(frameCount)
        let data = buffer.floatChannelData![0]
        for i in 0..<frameCount {
            let t = Float(i) / Float(sampleRate)
            data[i] = amplitude * sin(2.0 * .pi * frequency * t)
        }
        return buffer
    }
    
    private func makeNoiseBuffer(
        sampleRate: Double = 44100.0,
        frameCount: Int = 2048,
        amplitude: Float = 0.2
    ) -> AVAudioPCMBuffer {
        let format = AVAudioFormat(standardFormatWithSampleRate: sampleRate, channels: 1)!
        let buffer = AVAudioPCMBuffer(pcmFormat: format, frameCapacity: AVAudioFrameCount(frameCount))!
        buffer.frameLength = AVAudioFrameCount(frameCount)
        let data = buffer.floatChannelData![0]
        var seed: UInt64 = 987654321
        for i in 0..<frameCount {
            // deterministic pseudo-random white noise
            seed = seed &* 6364136223846793005 &+ 1442695040888963407
            let norm = Float(seed >> 32) / Float(UInt32.max)
            data[i] = (norm * 2.0 - 1.0) * amplitude
        }
        return buffer
    }
    
    private func makeSilentBuffer(
        sampleRate: Double = 44100.0,
        frameCount: Int = 2048,
        amplitude: Float = 0.000001
    ) -> AVAudioPCMBuffer {
        let format = AVAudioFormat(standardFormatWithSampleRate: sampleRate, channels: 1)!
        let buffer = AVAudioPCMBuffer(pcmFormat: format, frameCapacity: AVAudioFrameCount(frameCount))!
        buffer.frameLength = AVAudioFrameCount(frameCount)
        let data = buffer.floatChannelData![0]
        for i in 0..<frameCount {
            data[i] = amplitude
        }
        return buffer
    }

    // MARK: - 1. AcousticMath Frequency Mapping Tests
    
    func testFrequencyForMidi_mapsStandardPitchesAccurately() {
        // A4 (MIDI 69) must be exactly 440.0 Hz
        let freq69 = AcousticMath.frequency(forMidi: 69)
        XCTAssertEqual(freq69, 440.0, accuracy: 0.001)
        
        // C4 (Middle C, MIDI 60) must be ~261.63 Hz (440 * 2^(-9/12) ≈ 261.6256)
        let freq60 = AcousticMath.frequency(forMidi: 60)
        XCTAssertEqual(freq60, 261.6256, accuracy: 0.05)
        
        // A3 (MIDI 57) must be 220.0 Hz
        let freq57 = AcousticMath.frequency(forMidi: 57)
        XCTAssertEqual(freq57, 220.0, accuracy: 0.001)
        
        // A5 (MIDI 81) must be 880.0 Hz
        let freq81 = AcousticMath.frequency(forMidi: 81)
        XCTAssertEqual(freq81, 880.0, accuracy: 0.001)
        
        // Equal temperament ratio between adjacent semitones is ~1.059463
        let semitoneRatio = AcousticMath.frequency(forMidi: 70) / freq69
        XCTAssertEqual(semitoneRatio, pow(2.0, 1.0 / 12.0), accuracy: 0.0001)
        
        // Strict monotonic ordering
        XCTAssertLessThan(freq60, freq69)
        XCTAssertLessThan(freq69, freq81)
    }

    // MARK: - 2. AcousticMath Analyze Frequency Tests
    
    func testAnalyzeFrequency_validRangeAndCentsDeviation() {
        // 440.0 Hz at -18 dB -> A4, MIDI 69, 0.0 cents deviation
        let snapA4 = AcousticMath.analyzeFrequency(440.0, rms: -18.0)
        XCTAssertNotNil(snapA4)
        XCTAssertEqual(snapA4?.midiNote, 69)
        XCTAssertEqual(snapA4?.noteName, "A4")
        XCTAssertEqual(snapA4?.centsDeviation ?? 999, 0.0, accuracy: 0.05)
        XCTAssertEqual(snapA4?.rmsDecibels, -18.0)
        
        // C4 (~261.63 Hz)
        let snapC4 = AcousticMath.analyzeFrequency(261.63, rms: -12.0)
        XCTAssertNotNil(snapC4)
        XCTAssertEqual(snapC4?.midiNote, 60)
        XCTAssertEqual(snapC4?.noteName, "C4")
        XCTAssertEqual(snapC4?.centsDeviation ?? 999, 0.0, accuracy: 0.2)
        
        // Sharp pitch: 445.0 Hz -> MIDI 69, positive cents deviation (+19.5 cents)
        let snapSharp = AcousticMath.analyzeFrequency(445.0, rms: -20.0)
        XCTAssertNotNil(snapSharp)
        XCTAssertEqual(snapSharp?.midiNote, 69)
        XCTAssertGreaterThan(snapSharp?.centsDeviation ?? 0, 15.0)
        XCTAssertLessThan(snapSharp?.centsDeviation ?? 100, 25.0)
        
        // Flat pitch: 435.0 Hz -> MIDI 69, negative cents deviation (-19.9 cents)
        let snapFlat = AcousticMath.analyzeFrequency(435.0, rms: -20.0)
        XCTAssertNotNil(snapFlat)
        XCTAssertEqual(snapFlat?.midiNote, 69)
        XCTAssertLessThan(snapFlat?.centsDeviation ?? 0, -15.0)
        XCTAssertGreaterThan(snapFlat?.centsDeviation ?? -100, -25.0)
        
        // All signed cents deviations must strictly lie within [-50.0, +50.0]
        for f in stride(from: 70.0, through: 1000.0, by: 13.5) {
            if let snap = AcousticMath.analyzeFrequency(Float(f), rms: -20.0) {
                XCTAssertGreaterThanOrEqual(snap.centsDeviation, -50.0)
                XCTAssertLessThanOrEqual(snap.centsDeviation, 50.0)
            }
        }
        
        // Chromatic 12 pitch classes in octave 4
        let chromaticNames = ["C4", "C#4", "D4", "D#4", "E4", "F4", "F#4", "G4", "G#4", "A4", "A#4", "B4"]
        for (i, name) in chromaticNames.enumerated() {
            let midi = 60 + i
            let freq = AcousticMath.frequency(forMidi: midi)
            let snap = AcousticMath.analyzeFrequency(freq, rms: -15.0)
            XCTAssertEqual(snap?.midiNote, midi)
            XCTAssertEqual(snap?.noteName, name)
            XCTAssertEqual(snap?.centsDeviation ?? 999, 0.0, accuracy: 0.1)
        }
        
        // Boundary gating: valid range is [65.0, 1150.0]
        XCTAssertNotNil(AcousticMath.analyzeFrequency(65.0, rms: -20.0))
        XCTAssertNotNil(AcousticMath.analyzeFrequency(1150.0, rms: -20.0))
        XCTAssertNil(AcousticMath.analyzeFrequency(64.9, rms: -20.0))
        XCTAssertNil(AcousticMath.analyzeFrequency(1150.1, rms: -20.0))
        XCTAssertNil(AcousticMath.analyzeFrequency(0.0, rms: -20.0))
        XCTAssertNil(AcousticMath.analyzeFrequency(-100.0, rms: -20.0))
    }

    // MARK: - 3. Vocal Classification Tests
    
    func testVocalClassification_mapsStandardRanges() {
        // Bass: lowMidi <= 43 (e.g. E2 = 40, G2 = 43)
        let bass = AcousticMath.vocalClassification(lowMidi: 40, highMidi: 60)
        XCTAssertTrue(bass.contains("Bass"), "Expected Bass but got \(bass)")
        XCTAssertTrue(bass.contains("E2"), "Expected E2 in \(bass)")
        
        // Baritone: covers lowMidi 44...48 (including default C3 = 48)
        let baritone45 = AcousticMath.vocalClassification(lowMidi: 45, highMidi: 65)
        XCTAssertTrue(baritone45.contains("Baritone"), "Expected Baritone but got \(baritone45)")
        
        let baritoneDefault = AcousticMath.vocalClassification(lowMidi: 48, highMidi: 67)
        XCTAssertTrue(baritoneDefault.contains("Baritone"), "Expected Baritone for C3(48) but got \(baritoneDefault)")
        XCTAssertTrue(baritoneDefault.contains("C3"), "Expected C3 in \(baritoneDefault)")
        XCTAssertTrue(baritoneDefault.contains("G4"), "Expected G4 in \(baritoneDefault)")
        
        // Tenor / Alto: covers lowMidi 49...52
        let tenorAlto = AcousticMath.vocalClassification(lowMidi: 50, highMidi: 70)
        XCTAssertTrue(tenorAlto.contains("Tenor"), "Expected Tenor in \(tenorAlto)")
        XCTAssertTrue(tenorAlto.contains("Alto"), "Expected Alto in \(tenorAlto)")
        
        let tenorAlto52 = AcousticMath.vocalClassification(lowMidi: 52, highMidi: 72)
        XCTAssertTrue(tenorAlto52.contains("Tenor"), "Expected Tenor in \(tenorAlto52)")
        
        // Soprano: covers lowMidi > 52 (e.g. 55, 60)
        let soprano = AcousticMath.vocalClassification(lowMidi: 57, highMidi: 77)
        XCTAssertTrue(soprano.contains("Soprano"), "Expected Soprano but got \(soprano)")
    }
    
    func testNoteNameForMidi_acrossOctaves() {
        XCTAssertEqual(AcousticMath.noteName(forMidi: 21), "A0")
        XCTAssertEqual(AcousticMath.noteName(forMidi: 36), "C2")
        XCTAssertEqual(AcousticMath.noteName(forMidi: 48), "C3")
        XCTAssertEqual(AcousticMath.noteName(forMidi: 60), "C4")
        XCTAssertEqual(AcousticMath.noteName(forMidi: 69), "A4")
        XCTAssertEqual(AcousticMath.noteName(forMidi: 84), "C6")
    }

    func testUserAcousticProfile_defaultProfile() {
        let profile = UserAcousticProfile.default
        XCTAssertEqual(profile.lowestMidi, 48)
        XCTAssertEqual(profile.highestMidi, 67)
        XCTAssertTrue(profile.vocalClassifyName.contains("Baritone"))
        XCTAssertTrue(profile.vocalClassifyName.contains("C3"))
        XCTAssertTrue(profile.vocalClassifyName.contains("G4"))
    }

    // MARK: - 4. Anti-Feedback Muting & PlayReferenceSequence Tests
    
    func testAntiFeedbackMuting_stateDuringAndAfterPlayback() {
        let engine = PitchDetectorEngine()
        
        // Initial state: not muted
        XCTAssertFalse(engine.isAntiFeedbackMuted)
        
        let exp = expectation(description: "Playback completes and restores muting")
        
        // Play short 20ms reference sequence to verify anti-feedback muting transition
        engine.playReferenceSequence(midiNotes: [60], noteDuration: 0.05) {
            // After callback (which includes the 80ms decay delay), muting must be restored to false
            XCTAssertFalse(engine.isAntiFeedbackMuted)
            exp.fulfill()
        }
        
        // Immediately after initiating playback, engine must be in anti-feedback muted state
        XCTAssertTrue(engine.isAntiFeedbackMuted)
        
        waitForExpectations(timeout: 2.0)
    }
    
    func testAntiFeedbackMuting_dropsBuffersWhileMuted() {
        let engine = PitchDetectorEngine()
        let delegate = MockPitchDetectorDelegate()
        engine.delegate = delegate
        
        // Start playback so engine enters anti-feedback muting
        engine.playReferenceSequence(midiNotes: [60, 64, 67], noteDuration: 0.5)
        XCTAssertTrue(engine.isAntiFeedbackMuted)
        
        // Process a strong 440 Hz voiced buffer during muting
        let voicedBuffer = makeSineBuffer(frequency: 440.0, amplitude: 0.5)
        engine.processMicrophoneBuffer(voicedBuffer)
        
        // Wait a brief moment to ensure no delegate callback was posted to main queue
        let waitExp = expectation(description: "Wait brief runloop turn")
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.05) {
            XCTAssertTrue(delegate.detectedSnapshots.isEmpty, "No snapshots should be emitted while anti-feedback muted")
            waitExp.fulfill()
        }
        waitForExpectations(timeout: 1.0)
    }

    func testPlayReferenceSequence_emptyNotesCallsCompletionImmediately() {
        let engine = PitchDetectorEngine()
        let exp = expectation(description: "Empty sequence completes immediately")
        engine.playReferenceSequence(midiNotes: []) {
            exp.fulfill()
        }
        waitForExpectations(timeout: 0.5)
    }

    func testSynthTimbres_andHarmonicPlayback() {
        let engine = PitchDetectorEngine()
        for timbre in AvsSynthTimbre.allCases {
            engine.activeTimbre = timbre
            let exp = expectation(description: "Playback for \(timbre.title)")
            engine.playReferenceSequence(midiNotes: [60, 64, 67], noteDuration: 0.02, harmonic: true) {
                exp.fulfill()
            }
            waitForExpectations(timeout: 1.0)
        }
    }

    // MARK: - 5. Cello Tonic Drone Generation & Loop Configuration
    
    func testCelloTonicDrone_bufferGenerationAndLoopConfiguration() {
        let engine = PitchDetectorEngine()
        
        // Buffer generation check for C4 (rootMidi 60 -> droneMidi 48)
        guard let buffer = engine.generateCelloDroneBuffer(rootMidi: 60) else {
            XCTFail("generateCelloDroneBuffer returned nil")
            return
        }
        
        XCTAssertEqual(buffer.format.sampleRate, 44100.0)
        XCTAssertEqual(buffer.format.channelCount, 1)
        XCTAssertGreaterThan(buffer.frameLength, 0)
        
        // Verify buffer values are non-silent and bounded
        guard let data = buffer.floatChannelData?[0] else {
            XCTFail("Buffer floatChannelData is nil")
            return
        }
        var maxAbs: Float = 0.0
        for i in 0..<Int(buffer.frameLength) {
            maxAbs = max(maxAbs, abs(data[i]))
        }
        XCTAssertGreaterThan(maxAbs, 0.01, "Cello drone buffer should contain audible waveform")
        XCTAssertLessThanOrEqual(maxAbs, 1.0, "Cello drone buffer should not clip")
        
        // Toggle drone playback state check
        XCTAssertFalse(engine.isPlayingDrone)
        engine.toggleTonicDrone(rootMidi: 60, enable: true)
        XCTAssertTrue(engine.isPlayingDrone)
        
        engine.toggleTonicDrone(rootMidi: 60, enable: false)
        XCTAssertFalse(engine.isPlayingDrone)
    }

    // MARK: - 6. NSDF Autocorrelation & Volume Gating Tests
    
    func testNSDF_rejectsFramesBelowRmsThreshold() {
        let engine = PitchDetectorEngine()
        let delegate = MockPitchDetectorDelegate()
        engine.delegate = delegate
        
        let exp = expectation(description: "Silent buffer is rejected")
        delegate.onSnapshot = { snapshot in
            XCTAssertNil(snapshot, "Frames below -43 dB RMS must produce nil snapshot")
            exp.fulfill()
        }
        
        // Buffer with amplitude 1e-6 (-120 dB RMS)
        let silentBuffer = makeSilentBuffer(amplitude: 1e-6)
        engine.processMicrophoneBuffer(silentBuffer)
        
        waitForExpectations(timeout: 1.0)
    }
    
    func testNSDF_rejectsUnvoicedNoiseBelowCorrelationThreshold() {
        let engine = PitchDetectorEngine()
        let delegate = MockPitchDetectorDelegate()
        engine.delegate = delegate
        
        let exp = expectation(description: "Noise buffer should be rejected")
        delegate.onSnapshot = { snapshot in
            // Unvoiced noise should not produce a valid pitch snapshot
            XCTAssertNil(snapshot, "Unvoiced noise with correlation < 0.62 must be rejected")
            exp.fulfill()
        }
        
        let noiseBuffer = makeNoiseBuffer(amplitude: 0.3)
        engine.processMicrophoneBuffer(noiseBuffer)
        
        waitForExpectations(timeout: 1.0)
    }
    
    func testNSDF_detectsCleanVoicedSignal() {
        let engine = PitchDetectorEngine()
        let delegate = MockPitchDetectorDelegate()
        engine.delegate = delegate
        
        let exp = expectation(description: "440 Hz sine wave detected")
        delegate.onSnapshot = { snapshot in
            guard let snap = snapshot else { return }
            XCTAssertEqual(snap.midiNote, 69)
            XCTAssertEqual(snap.noteName, "A4")
            XCTAssertEqual(snap.frequency, 440.0, accuracy: 5.0)
            exp.fulfill()
        }
        
        // Voiced 440 Hz sine wave with healthy amplitude
        let voicedBuffer = makeSineBuffer(frequency: 440.0, amplitude: 0.5)
        engine.processMicrophoneBuffer(voicedBuffer)
        
        waitForExpectations(timeout: 1.0)
    }

    // MARK: - 7. 5-Frame Running Median Filter Tests
    
    func testFiveFrameMedianFilter_preventsOctaveHoppingAndFlutter() {
        let engine = PitchDetectorEngine()
        let delegate = MockPitchDetectorDelegate()
        engine.delegate = delegate
        
        // Sequence: 440, 440, 880 (octave hop artifact), 440, 440
        let buffer440 = makeSineBuffer(frequency: 440.0, amplitude: 0.5)
        let buffer880 = makeSineBuffer(frequency: 880.0, amplitude: 0.5)
        
        var receivedSnapshots: [AcousticPitchSnapshot] = []
        let exp = expectation(description: "Processed 5 frames")
        exp.expectedFulfillmentCount = 5
        
        delegate.onSnapshot = { snapshot in
            if let s = snapshot {
                receivedSnapshots.append(s)
            }
            exp.fulfill()
        }
        
        // Feed frames sequentially
        engine.processMicrophoneBuffer(buffer440)
        engine.processMicrophoneBuffer(buffer440)
        engine.processMicrophoneBuffer(buffer880) // Outlier frame!
        engine.processMicrophoneBuffer(buffer440)
        engine.processMicrophoneBuffer(buffer440)
        
        waitForExpectations(timeout: 2.0)
        
        // Verify buffer window does not exceed 5 frames
        XCTAssertLessThanOrEqual(engine.recentFrequencies.count, 5)
        
        // Check snapshots after 5 frames: running median of [440, 440, 880, 440, 440]
        // sorted: [440, 440, 440, 440, 880] -> median is 440!
        if let lastSnapshot = receivedSnapshots.last {
            XCTAssertEqual(lastSnapshot.midiNote, 69, "Median filter should lock on 440 Hz (MIDI 69), suppressing 880 Hz glitch")
            XCTAssertEqual(lastSnapshot.noteName, "A4")
        } else {
            XCTFail("Expected valid snapshot from voiced frames")
        }
    }
}

// MARK: - Mock Delegate
final class MockPitchDetectorDelegate: PitchDetectorEngineDelegate {
    var detectedSnapshots: [AcousticPitchSnapshot?] = []
    var onSnapshot: ((AcousticPitchSnapshot?) -> Void)?
    
    func pitchEngine(_ engine: PitchDetectorEngine, didDetectSnapshot snapshot: AcousticPitchSnapshot?) {
        detectedSnapshots.append(snapshot)
        onSnapshot?(snapshot)
    }
}
