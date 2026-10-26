import UIKit
import AVFoundation
import Accelerate

// MARK: - User Acoustic Profile & Range Model
public struct UserAcousticProfile: Codable, Equatable {
    public var lowestMidi: Int      // e.g. 45 (A2)
    public var highestMidi: Int     // e.g. 64 (E4)
    public var vocalClassifyName: String
    
    public init(lowestMidi: Int, highestMidi: Int, vocalClassifyName: String) {
        self.lowestMidi = lowestMidi
        self.highestMidi = highestMidi
        self.vocalClassifyName = vocalClassifyName
    }
    
    public static var `default`: UserAcousticProfile {
        return UserAcousticProfile(
            lowestMidi: 48,
            highestMidi: 67,
            vocalClassifyName: AcousticMath.vocalClassification(lowMidi: 48, highMidi: 67)
        )
    }
}

// MARK: - Real-time Acoustic Pitch Snapshot
public struct AcousticPitchSnapshot {
    public let frequency: Float          // Smoothed frequency in Hz
    public let midiNote: Int             // Nearest standard MIDI note number (60 = C4)
    public let noteName: String          // Note name (e.g. "C4", "F#3")
    public let centsDeviation: Float     // Pitch deviation (-50.0 ~ +50.0 cents)
    public let rmsDecibels: Float        // Real-time microphone input volume in dB
}

// MARK: - Algorithmic Synthesizer Timbre
public enum AvsSynthTimbre: Int, CaseIterable {
    case warmElectricPiano = 0
    case acousticGuitar    = 1
    case warmSynthPad      = 2
    
    public var title: String {
        switch self {
        case .warmElectricPiano: return "Warm EP"
        case .acousticGuitar:    return "Acoustic Guitar"
        case .warmSynthPad:      return "Warm Pad"
        }
    }
}

// MARK: - Acoustic Math Helpers
public enum AcousticMath {
    private static let pitchClasses = ["C", "C#", "D", "D#", "E", "F", "F#", "G", "G#", "A", "A#", "B"]
    
    /// Converts MIDI note number to fundamental frequency (A4 = 69 = 440.0 Hz)
    public static func frequency(forMidi midi: Int) -> Float {
        return 440.0 * pow(2.0, Float(midi - 69) / 12.0)
    }
    
    /// Analyzes raw frequency and RMS volume into an AcousticPitchSnapshot
    public static func analyzeFrequency(_ freq: Float, rms: Float) -> AcousticPitchSnapshot? {
        guard freq >= 65.0 && freq <= 1150.0 else { return nil }
        let exactMidi = 69.0 + 12.0 * log2(freq / 440.0)
        let nearestMidi = Int(round(exactMidi))
        let cents = (exactMidi - Float(nearestMidi)) * 100.0
        
        let octave = (nearestMidi / 12) - 1
        let noteIndex = ((nearestMidi % 12) + 12) % 12
        let name = "\(pitchClasses[noteIndex])\(octave)"
        
        return AcousticPitchSnapshot(
            frequency: freq,
            midiNote: nearestMidi,
            noteName: name,
            centsDeviation: cents,
            rmsDecibels: rms
        )
    }
    
    public static func noteName(forMidi midi: Int) -> String {
        let octave = (midi / 12) - 1
        let noteIndex = ((midi % 12) + 12) % 12
        return "\(pitchClasses[noteIndex])\(octave)"
    }
    
    public static func vocalClassification(lowMidi: Int, highMidi: Int) -> String {
        let low = noteName(forMidi: lowMidi)
        let high = noteName(forMidi: highMidi)
        if lowMidi <= 43 || highMidi <= 60 {
            return "Bass (\(low)–\(high))"
        } else if lowMidi <= 48 && highMidi <= 68 {
            return "Baritone (\(low)–\(high))"
        } else if lowMidi <= 53 && highMidi <= 75 {
            return "Tenor / Alto (\(low)–\(high))"
        } else {
            return "Soprano / High Range (\(low)–\(high))"
        }
    }
}

// MARK: - Engine Delegate Protocol
public protocol PitchDetectorEngineDelegate: AnyObject {
    func pitchEngine(_ engine: PitchDetectorEngine, didDetectSnapshot snapshot: AcousticPitchSnapshot?)
    func pitchEngine(_ engine: PitchDetectorEngine, didUpdateInputDb db: Float)
}

public extension PitchDetectorEngineDelegate {
    func pitchEngine(_ engine: PitchDetectorEngine, didUpdateInputDb db: Float) {}
}

// MARK: - Pitch Detector & Synthesizer Core Engine
public final class PitchDetectorEngine {
    public weak var delegate: PitchDetectorEngineDelegate?
    
    private let audioEngine = AVAudioEngine()
    private let tonePlayerNode = AVAudioPlayerNode()
    private let dronePlayerNode = AVAudioPlayerNode()
    
    public private(set) var isCapturingMicrophone = false
    public private(set) var isPlayingDrone = false
    public var activeTimbre: AvsSynthTimbre = .warmElectricPiano
    
    public static let antiFeedbackDecayDelay: TimeInterval = 0.08
    public private(set) var isAntiFeedbackMuted = false
    
    private let sampleRate: Double = 44100.0
    public private(set) var recentFrequencies: [Float] = []
    public let medianWindowSize = 5
    
    public func resetSmoothingFilter() {
        recentFrequencies.removeAll()
    }
    
    public init() {
        configureAudioSession()
        setupSynthGraph()
    }
    
    deinit {
        tonePlayerNode.stop()
        dronePlayerNode.stop()
        if audioEngine.isRunning {
            audioEngine.stop()
        }
    }
    
    private func configureAudioSession() {
        let session = AVAudioSession.sharedInstance()
        do {
            try session.setCategory(.playAndRecord, mode: .measurement, options: [.defaultToSpeaker, .allowBluetoothHFP])
            try session.setPreferredSampleRate(sampleRate)
            try session.setPreferredIOBufferDuration(0.02)
            try session.setActive(true)
        } catch {
            print("[AvsAcousticEngine] AudioSession error: \(error)")
        }
    }
    
    private func setupSynthGraph() {
        let format = AVAudioFormat(standardFormatWithSampleRate: sampleRate, channels: 1)!
        audioEngine.attach(tonePlayerNode)
        audioEngine.attach(dronePlayerNode)
        audioEngine.connect(tonePlayerNode, to: audioEngine.mainMixerNode, format: format)
        audioEngine.connect(dronePlayerNode, to: audioEngine.mainMixerNode, format: format)
    }
    
    // MARK: - Reference Tone Sequence Playback (with Anti-Feedback Muting)
    public func playReferenceSequence(
        midiNotes: [Int],
        noteDuration: TimeInterval = 0.62,
        harmonic: Bool = false,
        completion: (() -> Void)? = nil
    ) {
        guard !midiNotes.isEmpty else {
            completion?()
            return
        }
        
        // Anti-Feedback Muting: Mute mic analysis during reference tone playback
        let wasCapturingMic = isCapturingMicrophone
        isAntiFeedbackMuted = true
        if wasCapturingMic {
            stopVocalPitchCapture()
        }
        
        if !audioEngine.isRunning {
            try? audioEngine.start()
        }
        tonePlayerNode.stop()
        
        let format = AVAudioFormat(standardFormatWithSampleRate: sampleRate, channels: 1)!
        let totalSamples = harmonic
            ? AVAudioFrameCount(sampleRate * noteDuration)
            : AVAudioFrameCount(sampleRate * noteDuration * Double(midiNotes.count))
        
        guard let buffer = AVAudioPCMBuffer(pcmFormat: format, frameCapacity: totalSamples) else {
            isAntiFeedbackMuted = false
            completion?()
            return
        }
        buffer.frameLength = totalSamples
        guard let channelData = buffer.floatChannelData?[0] else {
            isAntiFeedbackMuted = false
            completion?()
            return
        }
        
        let framesPerNote = max(1, Int(sampleRate * noteDuration))
        
        for i in 0..<Int(totalSamples) {
            var sampleValue: Float = 0.0
            if harmonic {
                for midi in midiNotes {
                    let freq = AcousticMath.frequency(forMidi: midi)
                    sampleValue += synthesizeWaveSample(freq: freq, frame: i, totalFrames: Int(totalSamples))
                }
                sampleValue /= Float(max(1, midiNotes.count))
            } else {
                let noteIdx = min(i / framesPerNote, midiNotes.count - 1)
                let localFrame = i % framesPerNote
                let freq = AcousticMath.frequency(forMidi: midiNotes[noteIdx])
                sampleValue = synthesizeWaveSample(freq: freq, frame: localFrame, totalFrames: framesPerNote)
            }
            channelData[i] = sampleValue * 0.45
        }
        
        tonePlayerNode.scheduleBuffer(buffer, at: nil, options: .interrupts) { [weak self] in
            // Allow 80ms room reverberation to settle before restoring microphone
            DispatchQueue.main.asyncAfter(deadline: .now() + PitchDetectorEngine.antiFeedbackDecayDelay) {
                self?.isAntiFeedbackMuted = false
                if wasCapturingMic {
                    self?.startVocalPitchCapture()
                }
                completion?()
            }
        }
        tonePlayerNode.play()
    }
    
    public func stopReferencePlayback() {
        tonePlayerNode.stop()
        isAntiFeedbackMuted = false
    }
    
    // MARK: - Cello Tonic Drone (Continuous Tonal Anchor)
    public func generateCelloDroneBuffer(rootMidi: Int) -> AVAudioPCMBuffer? {
        let droneMidi = max(36, rootMidi - 12) // Low octave cello support
        let freq = AcousticMath.frequency(forMidi: droneMidi)
        let format = AVAudioFormat(standardFormatWithSampleRate: sampleRate, channels: 1)!
        
        // Target ~1.0 second buffer for seamless looping
        let targetDuration = 1.0
        let cycles = max(1, Int(round(targetDuration * Double(freq))))
        let exactDuration = Double(cycles) / Double(freq)
        let periodFrames = AVAudioFrameCount(round(exactDuration * sampleRate))
        
        guard let buffer = AVAudioPCMBuffer(pcmFormat: format, frameCapacity: periodFrames),
              let channelData = buffer.floatChannelData?[0] else { return nil }
        buffer.frameLength = periodFrames
        
        // Exact frequency that fits perfectly into periodFrames to guarantee glitchless loop
        let loopFreq = Float(Double(cycles) / (Double(periodFrames) / sampleRate))
        
        for i in 0..<Int(periodFrames) {
            let t = Float(i) / Float(sampleRate)
            let w1 = sin(2.0 * .pi * loopFreq * t)
            let w2 = 0.45 * sin(2.0 * .pi * (loopFreq * 2.0) * t)
            let w3 = 0.20 * sin(2.0 * .pi * (loopFreq * 3.0) * t)
            channelData[i] = (w1 + w2 + w3) * 0.12 // Gentle pad level
        }
        return buffer
    }

    public func toggleTonicDrone(rootMidi: Int, enable: Bool) {
        if !enable {
            dronePlayerNode.stop()
            isPlayingDrone = false
            return
        }
        if !audioEngine.isRunning {
            try? audioEngine.start()
        }
        dronePlayerNode.stop()
        
        guard let buffer = generateCelloDroneBuffer(rootMidi: rootMidi) else { return }
        dronePlayerNode.scheduleBuffer(buffer, at: nil, options: .loops, completionHandler: nil)
        dronePlayerNode.play()
        isPlayingDrone = true
    }
    
    // MARK: - Algorithmic Wave Synthesis with ADSR
    private func synthesizeWaveSample(freq: Float, frame: Int, totalFrames: Int) -> Float {
        let t = Float(frame) / Float(sampleRate)
        let progress = Float(frame) / Float(max(1, totalFrames))
        
        switch activeTimbre {
        case .warmElectricPiano:
            let f1 = sin(2.0 * .pi * freq * t)
            let f2 = 0.35 * sin(2.0 * .pi * (freq * 2.0) * t)
            let f3 = 0.12 * sin(2.0 * .pi * (freq * 3.0) * t)
            let attack = min(1.0, Float(frame) / (0.015 * Float(sampleRate)))
            let release = max(0.0, 1.0 - pow(progress, 1.8))
            return (f1 + f2 + f3) * attack * release
            
        case .acousticGuitar:
            let f1 = sin(2.0 * .pi * freq * t)
            let f2 = 0.55 * sin(2.0 * .pi * (freq * 2.0) * t)
            let f3 = 0.28 * sin(2.0 * .pi * (freq * 3.0) * t)
            let f4 = 0.15 * sin(2.0 * .pi * (freq * 4.0) * t)
            let attack = min(1.0, Float(frame) / (0.006 * Float(sampleRate)))
            let decay = exp(-3.2 * progress)
            return (f1 + f2 + f3 + f4) * attack * decay
            
        case .warmSynthPad:
            let f1 = sin(2.0 * .pi * freq * t)
            let detune = 0.45 * sin(2.0 * .pi * (freq * 1.003) * t)
            let sub = 0.25 * sin(2.0 * .pi * (freq * 0.5) * t)
            let attack = min(1.0, Float(frame) / (0.08 * Float(sampleRate)))
            let release = max(0.0, 1.0 - pow(progress, 3.0))
            return (f1 + detune + sub) * attack * release
        }
    }
    
    // MARK: - Real-time Microphone Pitch Capture
    public func startVocalPitchCapture() {
        guard !isCapturingMicrophone else { return }
        recentFrequencies.removeAll()
        
        let inputNode = audioEngine.inputNode
        let hwFormat = inputNode.inputFormat(forBus: 0)
        if hwFormat.sampleRate > 0 {
            inputNode.removeTap(onBus: 0)
            inputNode.installTap(onBus: 0, bufferSize: 2048, format: hwFormat) { [weak self] buffer, _ in
                self?.processMicrophoneBuffer(buffer)
            }
            if !audioEngine.isRunning {
                try? audioEngine.start()
            }
        }
        isCapturingMicrophone = true
    }
    
    public func stopVocalPitchCapture() {
        guard isCapturingMicrophone else { return }
        audioEngine.inputNode.removeTap(onBus: 0)
        isCapturingMicrophone = false
        recentFrequencies.removeAll()
    }
    
    // MARK: - NSDF Pitch Detection & 5-Frame Median Smoothing
    public func processMicrophoneBuffer(_ buffer: AVAudioPCMBuffer) {
        guard !isAntiFeedbackMuted else { return }
        guard let floatData = buffer.floatChannelData?[0] else { return }
        let frameCount = Int(buffer.frameLength)
        guard frameCount > 256 else { return }
        
        // 1. RMS Energy Calculation
        var rms: Float = 0.0
        vDSP_rmsqv(floatData, 1, &rms, vDSP_Length(frameCount))
        let db = 20.0 * log10(max(rms, 1e-6))
        
        DispatchQueue.main.async { [weak self] in
            guard let self = self else { return }
            self.delegate?.pitchEngine(self, didUpdateInputDb: db)
        }
        
        guard db > -43.0 else {
            recentFrequencies.removeAll()
            notifySnapshot(nil)
            return
        }
        
        // 2. Normalized Square Difference Function (NSDF) Auto-correlation
        let actualRate = Float(buffer.format.sampleRate)
        let minLag = Int(actualRate / 1050.0) // ~C6 upper limit
        let maxLag = min(frameCount / 2, Int(actualRate / 70.0)) // ~C#2 lower limit
        guard minLag < maxLag else { return }
        
        var correlations = [Float](repeating: 0.0, count: maxLag)
        
        for lag in minLag..<maxLag {
            let overlap = vDSP_Length(frameCount - lag)
            var corr: Float = 0.0
            var e1: Float = 0.0
            var e2: Float = 0.0
            
            vDSP_dotpr(floatData, 1, floatData.advanced(by: lag), 1, &corr, overlap)
            vDSP_dotpr(floatData, 1, floatData, 1, &e1, overlap)
            vDSP_dotpr(floatData.advanced(by: lag), 1, floatData.advanced(by: lag), 1, &e2, overlap)
            
            let denom = sqrt(e1 * e2)
            correlations[lag] = denom > 1e-6 ? (corr / denom) : 0.0
        }
        
        // Find local maxima and the global maximum correlation
        var globalMax: Float = -1.0
        var peaks: [(lag: Int, value: Float)] = []
        
        for lag in (minLag + 1)..<(maxLag - 1) {
            let val = correlations[lag]
            if val > correlations[lag - 1] && val >= correlations[lag + 1] {
                peaks.append((lag, val))
                if val > globalMax {
                    globalMax = val
                }
            }
        }
        
        // Gating noisy or unvoiced frames
        guard globalMax >= 0.62 else {
            notifySnapshot(nil)
            return
        }
        
        // McLeod Pitch Method: Select the first key peak that is at least 85% of the global maximum
        let peakThreshold = max(0.62, globalMax * 0.85)
        guard let chosenPeak = peaks.first(where: { $0.value >= peakThreshold }) else {
            notifySnapshot(nil)
            return
        }
        
        // Parabolic interpolation for sub-sample lag accuracy
        let lag = chosenPeak.lag
        let alpha = correlations[lag - 1]
        let beta = correlations[lag]
        let gamma = correlations[lag + 1]
        let denom = 2.0 * (2.0 * beta - alpha - gamma)
        let delta = denom != 0.0 ? (gamma - alpha) / denom : 0.0
        let refinedLag = Float(lag) + delta
        guard refinedLag > 0.0 else { return }
        let rawFreq = actualRate / refinedLag
        
        // 3. 5-Frame Running Median Filter
        recentFrequencies.append(rawFreq)
        if recentFrequencies.count > medianWindowSize {
            recentFrequencies.removeFirst()
        }
        let sorted = recentFrequencies.sorted()
        let smoothedFreq = sorted[sorted.count / 2]
        
        let snapshot = AcousticMath.analyzeFrequency(smoothedFreq, rms: db)
        notifySnapshot(snapshot)
    }
    
    private func notifySnapshot(_ snapshot: AcousticPitchSnapshot?) {
        DispatchQueue.main.async { [weak self] in
            guard let self = self else { return }
            self.delegate?.pitchEngine(self, didDetectSnapshot: snapshot)
        }
    }
}
