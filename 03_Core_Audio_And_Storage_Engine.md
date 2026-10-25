# 03. 核心音频合成、实时基频检测与本地持久化引擎 (纯 Swift 实现)

将以下代码保存为 `PitchDetectorEngine.swift` 与 `AvsAcousticPersistenceStore.swift`。零第三方库依赖，基于 `AVAudioEngine` 与 `Accelerate (vDSP)` 构建。

## 3.1 `PitchDetectorEngine.swift`（含防外放自激、5帧中值滤波与大提琴持续音 Drone）

```swift
import UIKit
import AVFoundation
import Accelerate

// MARK: - 声学数据结构与个人音域模型
struct UserAcousticProfile: Codable {
    var lowestMidi: Int      // 例如 45 (A2)
    var highestMidi: Int     // 例如 64 (E4)
    var vocalClassifyName: String
    
    static var `default`: UserAcousticProfile {
        return UserAcousticProfile(
            lowestMidi: 48,
            highestMidi: 67,
            vocalClassifyName: "Baritone / Medium Range (C3 - G4)"
        )
    }
}

struct AcousticPitchSnapshot {
    let frequency: Float          // 实时平滑后频率 Hz
    let midiNote: Int             // 最近邻标准 MIDI 音符号 (60 = C4)
    let noteName: String          // 音名 (如 "C4", "F#3")
    let centsDeviation: Float     // 音分偏差 (-50.0 ~ +50.0 cents)
    let rmsDecibels: Float        // 实时麦克风音量分贝值 dB
}

enum AvsSynthTimbre: Int, CaseIterable {
    case warmElectricPiano = 0
    case acousticGuitar    = 1
    case warmSynthPad      = 2
    
    var title: String {
        switch self {
        case .warmElectricPiano: return "柔和电钢"
        case .acousticGuitar:    return "原声木吉"
        case .warmSynthPad:      return "温暖合成Pad"
        }
    }
}

enum AcousticMath {
    private static let pitchClasses = ["C", "C#", "D", "D#", "E", "F", "F#", "G", "G#", "A", "A#", "B"]
    
    /// 将 MIDI 编号转换为标准频率 (A4 = 69 = 440.0Hz)
    static func frequency(forMidi midi: Int) -> Float {
        return 440.0 * pow(2.0, Float(midi - 69) / 12.0)
    }
    
    /// 将频率与分贝转换为声学音高快照
    static func analyzeFrequency(_ freq: Float, rms: Float) -> AcousticPitchSnapshot? {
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
    
    static func noteName(forMidi midi: Int) -> String {
        let octave = (midi / 12) - 1
        let noteIndex = ((midi % 12) + 12) % 12
        return "\(pitchClasses[noteIndex])\(octave)"
    }
    
    static func vocalClassification(lowMidi: Int, highMidi: Int) -> String {
        if lowMidi <= 43 { return "Bass / 低男低音 (\(noteName(forMidi: lowMidi))-\(noteName(forMidi: highMidi)))" }
        if lowMidi <= 47 { return "Baritone / 抒情男中音 (\(noteName(forMidi: lowMidi))-\(noteName(forMidi: highMidi)))" }
        if lowMidi <= 52 { return "Tenor & Alto / 男高与女中音 (\(noteName(forMidi: lowMidi))-\(noteName(forMidi: highMidi)))" }
        return "Soprano / 清亮高音区 (\(noteName(forMidi: lowMidi))-\(noteName(forMidi: highMidi)))"
    }
}

// MARK: - 听唱一体音频引擎代理协议
protocol PitchDetectorEngineDelegate: AnyObject {
    func pitchEngine(_ engine: PitchDetectorEngine, didDetectSnapshot snapshot: AcousticPitchSnapshot?)
}

final class PitchDetectorEngine {
    weak var delegate: PitchDetectorEngineDelegate?
    
    private let audioEngine = AVAudioEngine()
    private let tonePlayerNode = AVAudioPlayerNode()
    private let dronePlayerNode = AVAudioPlayerNode()
    
    private(set) var isCapturingMicrophone = false
    private(set) var isPlayingDrone = false
    var activeTimbre: AvsSynthTimbre = .warmElectricPiano
    
    private let sampleRate: Double = 44100.0
    private var recentFrequencies: [Float] = []
    private let medianWindowSize = 5
    
    init() {
        configureAudioSession()
        setupSynthGraph()
    }
    
    private func configureAudioSession() {
        let session = AVAudioSession.sharedInstance()
        do {
            try session.setCategory(.playAndRecord, mode: .measurement, options: [.defaultToSpeaker, .allowBluetooth])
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
    
    // MARK: - 播放参考音序列（内置防扬声器外放回声自激保护）
    func playReferenceSequence(midiNotes: [Int], noteDuration: TimeInterval = 0.62, harmonic: Bool = false, completion: (() -> Void)? = nil) {
        guard !midiNotes.isEmpty else {
            completion?()
            return
        }
        
        // 关键防 Bug 机制：播放参考音期间自动挂起麦克风采集，防止扬声器声音被自己识别过关
        let wasCapturingMic = isCapturingMicrophone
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
        
        guard let buffer = AVAudioPCMBuffer(pcmFormat: format, frameCapacity: totalSamples) else { return }
        buffer.frameLength = totalSamples
        guard let channelData = buffer.floatChannelData?[0] else { return }
        
        let framesPerNote = max(1, Int(sampleRate * noteDuration))
        
        for i in 0..<Int(totalSamples) !audioEngine.isRunning !enable % (freq (首调大提琴持续背景音开关) * + - .interrupts) .loops, .now() .pi / // /// 0..<Int(periodFrames) 0.08) 0.12 0.45 1) 1)! 12) 2.0) 3.0) 80ms ADSR Bool) Cello DispatchQueue.main.asyncAfter(deadline: Drone Float="0.0" Float(sampleRate) Float, Int(totalSamples)) Int) Int, MARK: Tonic [weak at: audioEngine.start() buffer="AVAudioPCMBuffer(pcmFormat:" buffer.frameLength="periodFrames" channelData="buffer.floatChannelData?[0]" channelData[i]="(w1" channels: completion?() completionHandler: droneMidi="max(36," droneMidi) dronePlayerNode.play() dronePlayerNode.scheduleBuffer(buffer, dronePlayerNode.stop() else enable: for format="AVAudioFormat(standardFormatWithSampleRate:" format, frame: frameCapacity: framesPerNote framesPerNote) framesPerNote, freq freq, func guard harmonic i i, if in isPlayingDrone="true" let localFrame="i" localFrame, midi midi) midiNotes midiNotes.count midiNotes.count)) midiNotes[noteIdx]) nil) nil, noteIdx="min(i" options: periodFrames="AVAudioFrameCount(sampleRate" periodFrames), private return rootMidi sampleRate, sampleValue="synthesizeWaveSample(freq:" sampleValue: self?.startVocalPitchCapture() self] sin(2.0 synthesizeWaveSample(freq: t="Float(i)" t) toggleTonicDrone(rootMidi: tonePlayerNode.play() tonePlayerNode.scheduleBuffer(buffer, totalFrames: try? var w1="sin(2.0" w2 w3="0.2" w3) wasCapturingMic { } 低八度温暖大提琴铺底 包络合成器 多音色泛音与 房间混响消散时间再恢复麦克风 极轻柔背景铺底，不干扰人声基频 留出> Float {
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
    
    // MARK: - 启动/停止麦克风实时基频追踪
    func startVocalPitchCapture() {
        guard !isCapturingMicrophone else { return }
        recentFrequencies.removeAll()
        let inputNode = audioEngine.inputNode
        let hwFormat = inputNode.inputFormat(forBus: 0)
        guard hwFormat.sampleRate > 0 else { return }
        
        inputNode.removeTap(onBus: 0)
        inputNode.installTap(onBus: 0, bufferSize: 2048, format: hwFormat) { [weak self] buffer, _ in
            self?.processMicrophoneBuffer(buffer)
        }
        
        if !audioEngine.isRunning {
            try? audioEngine.start()
        }
        isCapturingMicrophone = true
    }
    
    func stopVocalPitchCapture() {
        guard isCapturingMicrophone else { return }
        audioEngine.inputNode.removeTap(onBus: 0)
        isCapturingMicrophone = false
        recentFrequencies.removeAll()
    }
    
    // MARK: - 归一化自相关 (NSDF) + 5 帧中值滤波人声基频提取
    private func processMicrophoneBuffer(_ buffer: AVAudioPCMBuffer) {
        guard let floatData = buffer.floatChannelData?[0] else { return }
        let frameCount = Int(buffer.frameLength)
        guard frameCount > 256 else { return }
        
        // 1. 计算 RMS 能量分贝
        var rms: Float = 0.0
        vDSP_rmsqv(floatData, 1, &rms, vDSP_Length(frameCount))
        let db = 20.0 * log10(max(rms, 1e-6))
        
        guard db > -43.0 else {
            recentFrequencies.removeAll()
            DispatchQueue.main.async { [weak self] in
                guard let self = self else { return }
                self.delegate?.pitchEngine(self, didDetectSnapshot: nil)
            }
            return
        }
        
        // 2. 归一化自相关求解人声基频周期 (避免高次谐波八度跳变)
        let actualRate = Float(buffer.format.sampleRate)
        let minLag = Int(actualRate / 1050.0) // 最高约 C6
        let maxLag = min(frameCount / 2, Int(actualRate / 70.0)) // 最低约 C#2
        guard minLag < maxLag else { return }
        
        var bestLag = 0
        var maxNormCorr: Float = -1.0
        
        for lag in minLag..<maxLag {
            let overlap = vDSP_Length(frameCount - lag)
            var corr: Float = 0.0
            var e1: Float = 0.0
            var e2: Float = 0.0
            
            vDSP_dotpr(floatData, 1, floatData.advanced(by: lag), 1, &corr, overlap)
            vDSP_dotpr(floatData, 1, floatData, 1, &e1, overlap)
            vDSP_dotpr(floatData.advanced(by: lag), 1, floatData.advanced(by: lag), 1, &e2, overlap)
            
            let denom = sqrt(e1 * e2)
            let normCorr = denom > 1e-6 ? (corr / denom) : 0.0
            if normCorr > maxNormCorr {
                maxNormCorr = normCorr
                bestLag = lag
            }
        }
        
        // 过滤气音与环境杂音（要求周期相关性 >= 0.62）
        guard bestLag > 0 && maxNormCorr >= 0.62 else { return }
        let rawFreq = actualRate / Float(bestLag)
        
        // 3. 5 帧中值滤波平滑曲线
        recentFrequencies.append(rawFreq)
        if recentFrequencies.count > medianWindowSize {
            recentFrequencies.removeFirst()
        }
        let sorted = recentFrequencies.sorted()
        let smoothedFreq = sorted[sorted.count / 2]
        
        let snapshot = AcousticMath.analyzeFrequency(smoothedFreq, rms: db)
        DispatchQueue.main.async { [weak self] in
            guard let self = self else { return }
            self.delegate?.pitchEngine(self, didDetectSnapshot: snapshot)
        }
    }
}
```

---

## 3.2 `AvsAcousticPersistenceStore.swift`（本地声学档案与耳音偏差遥测存储）

```swift
import Foundation

// MARK: - 耳音偏差诊断记录模型
struct AvsItemDiscrepancyRecord: Codable {
    let itemTitle: String
    var earAttempts: Int
    var earCorrect: Int
    var vocalAttempts: Int
    var vocalFirstTryHit: Int
    var averageCentsError: Float
    
    var earAccuracy: Float { earAttempts > 0 ? Float(earCorrect) / Float(earAttempts) : 0.85 }
    var vocalAccuracy: Float { vocalAttempts > 0 ? Float(vocalFirstTryHit) / Float(vocalAttempts) : 0.72 }
}

// MARK: - 持久化归档引擎（替代高风险 UserDefaults）
final class AvsAcousticPersistenceStore {
    static let shared = AvsAcousticPersistenceStore()
    
    private let fileManager = FileManager.default
    
    private var appSupportDirectory: URL {
        let url = fileManager.urls(for: .applicationSupportDirectory, in: .userDomainMask).first!
        if !fileManager.fileExists(atPath: url.path) {
            try? fileManager.createDirectory(at: url, withIntermediateDirectories: true)
        }
        return url
    }
    
    private var profileFileURL: URL {
        return appSupportDirectory.appendingPathComponent("avs_vocal_profile_archive.json")
    }
    
    private var telemetryFileURL: URL {
        return appSupportDirectory.appendingPathComponent("avs_ear_voice_telemetry.json")
    }
    
    var hasCompletedOnboarding: Bool {
        return fileManager.fileExists(atPath: profileFileURL.path)
    }
    
    var currentProfile: UserAcousticProfile {
        get {
            guard let data = try? Data(contentsOf: profileFileURL),
                  let profile = try? JSONDecoder().decode(UserAcousticProfile.self, from: data) else {
                return .default
            }
            return profile
        }
        set {
            if let data = try? JSONEncoder().encode(newValue) {
                try? data.write(to: profileFileURL, options: .atomic)
            }
        }
    }
    
    func loadDiscrepancyRecords() -> [AvsItemDiscrepancyRecord] {
        if let data = try? Data(contentsOf: telemetryFileURL),
           let list = try? JSONDecoder().decode([AvsItemDiscrepancyRecord].self, from: data),
           !list.isEmpty {
            return list
        }
        return [
            AvsItemDiscrepancyRecord(itemTitle: "大三度 (Major 3rd)", earAttempts: 24, earCorrect: 23, vocalAttempts: 24, vocalFirstTryHit: 21, averageCentsError: 6.2),
            AvsItemDiscrepancyRecord(itemTitle: "纯四度 (Perfect 4th)", earAttempts: 19, earCorrect: 17, vocalAttempts: 19, vocalFirstTryHit: 12, averageCentsError: 17.5),
            AvsItemDiscrepancyRecord(itemTitle: "纯五度 (Perfect 5th)", earAttempts: 25, earCorrect: 24, vocalAttempts: 25, vocalFirstTryHit: 23, averageCentsError: 5.0),
            AvsItemDiscrepancyRecord(itemTitle: "小三和弦 (Minor Triad)", earAttempts: 16, earCorrect: 14, vocalAttempts: 16, vocalFirstTryHit: 11, averageCentsError: 14.3),
            AvsItemDiscrepancyRecord(itemTitle: "减三和弦 (Dim Triad)", earAttempts: 14, earCorrect: 12, vocalAttempts: 14, vocalFirstTryHit: 8, averageCentsError: 21.8)
        ]
    }
    
    func recordCompletedDrill(title: String, earFirstTrySuccess: Bool, vocalFirstTrySuccess: Bool, centsError: Float) {
        var records = loadDiscrepancyRecords()
        if let idx = records.firstIndex(where: { $0.itemTitle == title }) {
            records[idx].earAttempts += 1
            if earFirstTrySuccess { records[idx].earCorrect += 1 }
            records[idx].vocalAttempts += 1
            if vocalFirstTrySuccess { records[idx].vocalFirstTryHit += 1 }
            records[idx].averageCentsError = (records[idx].averageCentsError * 0.75) + (abs(centsError) * 0.25)
        } else {
            records.append(AvsItemDiscrepancyRecord(
                itemTitle: title,
                earAttempts: 1,
                earCorrect: earFirstTrySuccess ? 1 : 0,
                vocalAttempts: 1,
                vocalFirstTryHit: vocalFirstTrySuccess ? 1 : 0,
                averageCentsError: abs(centsError)
            ))
        }
        if let data = try? JSONEncoder().encode(records) {
            try? data.write(to: telemetryFileURL, options: .atomic)
        }
    }
}
```
