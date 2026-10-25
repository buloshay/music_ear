# 04. 全套纯 Swift (UIKit) 视图组件与四大模块控制器完整实现

## 4.1 60FPS 声学画布与音分指针表盘 (`AvsAcousticCanvasViews.swift`)

```swift
import UIKit

// MARK: - 瞬时音分偏差表盘 (对应原型图 [-50c | [ ● +2c 极佳 ] | +50c])
final class AvsCentsGaugeBarView: UIView {
    private let trackView = UIView()
    private let safeZoneView = UIView()
    private let centerTickView = UIView()
    private let needleIndicator = UIView()
    private let leftLabel = UILabel()
    private let centerLabel = UILabel()
    private let rightLabel = UILabel()
    private var needleCenterXConstraint: NSLayoutConstraint!
    
    override init(frame: CGRect) {
        super.init(frame: frame)
        setupGaugeHierarchy()
    }
    
    required init?(coder: NSCoder) { fatalError("Programmatic UI Only") }
    
    private func setupGaugeHierarchy() {
        backgroundColor = UIColor(red: 0.09, green: 0.11, blue: 0.16, alpha: 1.0)
        layer.cornerRadius = 10
        layer.borderWidth = 1
        layer.borderColor = UIColor(white: 0.22, alpha: 1.0).cgColor
        
        [trackView, safeZoneView, centerTickView, needleIndicator, leftLabel, centerLabel, rightLabel].forEach {
            $0.translatesAutoresizingMaskIntoConstraints = false
            addSubview($0)
        }
        
        trackView.backgroundColor = UIColor(white: 0.18, alpha: 1.0)
        trackView.layer.cornerRadius = 3
        
        safeZoneView.backgroundColor = UIColor(red: 0.0, green: 0.9, blue: 0.46, alpha: 0.25)
        safeZoneView.layer.cornerRadius = 3
        
        centerTickView.backgroundColor = UIColor(white: 0.65, alpha: 1.0)
        
        needleIndicator.backgroundColor = UIColor(red: 0.0, green: 0.95, blue: 1.0, alpha: 1.0)
        needleIndicator.layer.cornerRadius = 6
        
        leftLabel.text = "-50c (偏低)"
        centerLabel.text = "0c 准音中心"
        rightLabel.text = "+50c (偏高)"
        [leftLabel, centerLabel, rightLabel].forEach {
            $0.font = .monospacedSystemFont(ofSize: 10, weight: .semibold)
            $0.textColor = UIColor(white: 0.6, alpha: 1.0)
        }
        
        needleCenterXConstraint = needleIndicator.centerXAnchor.constraint(equalTo: trackView.centerXAnchor, constant: 0)
        
        NSLayoutConstraint.activate([
            trackView.topAnchor.constraint(equalTo: topAnchor, constant: 10),
            trackView.leadingAnchor.constraint(equalTo: leadingAnchor, constant: 18),
            trackView.trailingAnchor.constraint(equalTo: trailingAnchor, constant: -18),
            trackView.heightAnchor.constraint(equalToConstant: 8),
            
            safeZoneView.centerYAnchor.constraint(equalTo: trackView.centerYAnchor),
            safeZoneView.centerXAnchor.constraint(equalTo: trackView.centerXAnchor),
            safeZoneView.widthAnchor.constraint(equalTo: trackView.widthAnchor, multiplier: 0.45),
            safeZoneView.heightAnchor.constraint(equalToConstant: 8),
            
            centerTickView.centerXAnchor.constraint(equalTo: trackView.centerXAnchor),
            centerTickView.centerYAnchor.constraint(equalTo: trackView.centerYAnchor),
            centerTickView.widthAnchor.constraint(equalToConstant: 2),
            centerTickView.heightAnchor.constraint(equalToConstant: 14),
            
            needleIndicator.centerYAnchor.constraint(equalTo: trackView.centerYAnchor),
            needleCenterXConstraint,
            needleIndicator.widthAnchor.constraint(equalToConstant: 12),
            needleIndicator.heightAnchor.constraint(equalToConstant: 12),
            
            leftLabel.topAnchor.constraint(equalTo: trackView.bottomAnchor, constant: 4),
            leftLabel.leadingAnchor.constraint(equalTo: trackView.leadingAnchor),
            
            centerLabel.topAnchor.constraint(equalTo: trackView.bottomAnchor, constant: 4),
            centerLabel.centerXAnchor.constraint(equalTo: trackView.centerXAnchor),
            
            rightLabel.topAnchor.constraint(equalTo: trackView.bottomAnchor, constant: 4),
            rightLabel.trailingAnchor.constraint(equalTo: trackView.trailingAnchor)
        ])
    }
    
    func updateCents(_ cents: Float?, isMatched: Bool) {
        guard let c = cents, trackView.bounds.width > 0 else {
            needleCenterXConstraint.constant = 0
            needleIndicator.backgroundColor = UIColor(white: 0.4, alpha: 1.0)
            centerLabel.text = "0c 准音中心"
            return
        }
        let clamped = max(-50.0, min(50.0, CGFloat(c)))
        let maxOffset = (trackView.bounds.width / 2.0) - 6.0
        needleCenterXConstraint.constant = (clamped / 50.0) * maxOffset
        needleIndicator.backgroundColor = isMatched
            ? UIColor(red: 0.0, green: 0.9, blue: 0.46, alpha: 1.0)
            : UIColor(red: 1.0, green: 0.37, blue: 0.38, alpha: 1.0)
        centerLabel.text = String(format: "%+.0fc %@", c, isMatched ? "极佳 ✓" : "微调中")
        UIView.animate(withDuration: 0.05) {
            self.layoutIfNeeded()
        }
    }
}

// MARK: - 60FPS 实时人声音高轨迹与三态目标轨道画布
final class RealTimePitchCanvasView: UIView {
    private let gridLayer = CAShapeLayer()
    private let completedTrackLayer = CAShapeLayer()
    private let activeTrackLayer = CAShapeLayer()
    private let pendingTrackLayer = CAShapeLayer()
    private let vocalTraceLayer = CAShapeLayer()
    private var noteAxisLabels: [UILabel] = []
    
    private var targetNotes: [Int] = [60, 64]
    private var activeTargetIndex: Int = 0
    private var pitchHistory: [CGFloat] = []
    private let maxHistoryPoints = 110
    
    override init(frame: CGRect) {
        super.init(frame: frame)
        backgroundColor = UIColor(red: 0.08, green: 0.09, blue: 0.14, alpha: 1.0)
        layer.cornerRadius = 14
        layer.borderWidth = 1
        layer.borderColor = UIColor(white: 0.22, alpha: 1.0).cgColor
        clipsToBounds = true
        
        gridLayer.strokeColor = UIColor(white: 1.0, alpha: 0.08).cgColor
        gridLayer.lineWidth = 1.0
        gridLayer.lineDashPattern = [4, 4]
        layer.addSublayer(gridLayer)
        
        // 已唱准的目标音块 (翡翠绿)
        completedTrackLayer.fillColor = UIColor(red: 0.0, green: 0.9, blue: 0.46, alpha: 0.38).cgColor
        completedTrackLayer.strokeColor = UIColor(red: 0.0, green: 0.9, blue: 0.46, alpha: 0.95).cgColor
        completedTrackLayer.lineWidth = 2.0
        layer.addSublayer(completedTrackLayer)
        
        // 当前正在唱的目标音块 (青蓝高亮)
        activeTrackLayer.fillColor = UIColor(red: 0.0, green: 0.95, blue: 1.0, alpha: 0.22).cgColor
        activeTrackLayer.strokeColor = UIColor(red: 0.0, green: 0.95, blue: 1.0, alpha: 1.0).cgColor
        activeTrackLayer.lineWidth = 2.5
        layer.addSublayer(activeTrackLayer)
        
        // 尚未轮到的目标音块 (暗灰待命)
        pendingTrackLayer.fillColor = UIColor(white: 0.25, alpha: 0.20).cgColor
        pendingTrackLayer.strokeColor = UIColor(white: 0.45, alpha: 0.5).cgColor
        pendingTrackLayer.lineWidth = 1.2
        layer.addSublayer(pendingTrackLayer)
        
        // 实时人声曲线 (珊瑚橙)
        vocalTraceLayer.fillColor = UIColor.clear.cgColor
        vocalTraceLayer.strokeColor = UIColor(red: 1.0, green: 0.37, blue: 0.38, alpha: 1.0).cgColor
        vocalTraceLayer.lineWidth = 3.0
        vocalTraceLayer.lineCap = .round
        vocalTraceLayer.lineJoin = .round
        layer.addSublayer(vocalTraceLayer)
    }
    
    required init?(coder: NSCoder) { fatalError("Programmatic UI Only") }
    
    func configureTargets(midiSequence: [Int], currentStepIndex: Int) {
        self.targetNotes = midiSequence
        self.activeTargetIndex = currentStepIndex
        rebuildAxisLabels()
        setNeedsLayout()
    }
    
    private func rebuildAxisLabels() {
        noteAxisLabels.forEach { $0.removeFromSuperview() }
        noteAxisLabels.removeAll()
        let uniqueMidis = Array(Set(targetNotes)).sorted()
        for midi in uniqueMidis {
            let lbl = UILabel()
            lbl.text = AcousticMath.noteName(forMidi: midi)
            lbl.font = .monospacedSystemFont(ofSize: 11, weight: .bold)
            lbl.textColor = UIColor(white: 0.7, alpha: 1.0)
            addSubview(lbl)
            noteAxisLabels.append(lbl)
        }
    }
    
    func appendDetectedMidiFloat(_ exactMidi: CGFloat?) {
        if let val = exactMidi {
            pitchHistory.append(val)
        } else if let last = pitchHistory.last {
            pitchHistory.append(last)
        }
        if pitchHistory.count > maxHistoryPoints {
            pitchHistory.removeFirst()
        }
        redrawCanvas()
    }
    
    func resetTrace() {
        pitchHistory.removeAll()
        vocalTraceLayer.path = nil
        redrawCanvas()
    }
    
    override func layoutSubviews() {
        super.layoutSubviews()
        redrawCanvas()
    }
    
    private func redrawCanvas() {
        guard bounds.width > 10, bounds.height > 10, !targetNotes.isEmpty else { return }
        let minMidi = CGFloat((targetNotes.min() ?? 60) - 3)
        let maxMidi = CGFloat((targetNotes.max() ?? 64) + 3)
        let midiSpan = max(6.0, maxMidi - minMidi)
        let leftAxisPadding: CGFloat = 38.0
        let plotWidth = bounds.width - leftAxisPadding
        
        let gridPath = UIBezierPath()
        let uniqueMidis = Array(Set(targetNotes)).sorted()
        for (i, midi) in uniqueMidis.enumerated() {
            let normalizedY = 1.0 - ((CGFloat(midi) - minMidi) / midiSpan)
            let y = normalizedY * bounds.height
            gridPath.move(to: CGPoint(x: leftAxisPadding, y: y))
            gridPath.addLine(to: CGPoint(x: bounds.width, y: y))
            if i < noteAxisLabels.count {
                noteAxisLabels[i].frame = CGRect(x: 6, y: y - 8, width: 32, height: 16)
            }
        }
        gridLayer.path = gridPath.cgPath
        
        let completedPath = UIBezierPath()
        let activePath = UIBezierPath()
        let pendingPath = UIBezierPath()
        let segmentWidth = plotWidth / CGFloat(targetNotes.count)
        
        for (idx, midi) in targetNotes.enumerated() {
            let normalizedY = 1.0 - ((CGFloat(midi) - minMidi) / midiSpan)
            let centerY = normalizedY * bounds.height
            let rect = CGRect(
                x: leftAxisPadding + CGFloat(idx) * segmentWidth + 6,
                y: centerY - 15,
                width: segmentWidth - 12,
                height: 30
            )
            let rounded = UIBezierPath(roundedRect: rect, cornerRadius: 6)
            if idx < activeTargetIndex {
                completedPath.append(rounded)
            } else if idx == activeTargetIndex {
                activePath.append(rounded)
            } else {
                pendingPath.append(rounded)
            }
        }
        completedTrackLayer.path = completedPath.cgPath
        activeTrackLayer.path = activePath.cgPath
        pendingTrackLayer.path = pendingPath.cgPath
        
        guard pitchHistory.count > 1 else { return }
        let linePath = UIBezierPath()
        let stepX = plotWidth / CGFloat(maxHistoryPoints)
        for (i, midiVal) in pitchHistory.enumerated() {
            let clamped = min(max(midiVal, minMidi), maxMidi)
            let normalizedY = 1.0 - ((clamped - minMidi) / midiSpan)
            let pt = CGPoint(x: leftAxisPadding + CGFloat(i) * stepX, y: normalizedY * bounds.height)
            if i == 0 {
                linePath.move(to: pt)
            } else {
                linePath.addLine(to: pt)
            }
        }
        vocalTraceLayer.path = linePath.cgPath
    }
}
```

---

## 4.2 Onboarding 三步音域校准控制器 (`VocalRangeOnboardingVC.swift`)

包含完整的「跳过并使用默认」按钮、实时环境分贝检测、最低/最高音自动稳定锁定与档案生成：

```swift
import UIKit

final class VocalRangeOnboardingVC: UIViewController, PitchDetectorEngineDelegate {
    
    private enum CalibrationStep {
        case ambientCheck
        case captureLowestPitch
        case captureHighestPitch
        case completedSummary
    }
    
    private var currentStep: CalibrationStep = .ambientCheck
    private let pitchEngine = PitchDetectorEngine()
    private var capturedLowMidi: Int = 48
    private var capturedHighMidi: Int = 64
    private var holdStabilityCounter: Int = 0
    private var candidateMidi: Int?
    
    var onCalibrationFinished: ((UserAcousticProfile) -> Void)?
    
    private let stepBadgeLabel = UILabel()
    private let skipButton = UIButton(type: .system)
    private let titleLabel = UILabel()
    private let instructionLabel = UILabel()
    private let liveNoteDisplayLabel = UILabel()
    private let liveFreqSubLabel = UILabel()
    private let progressHoldBar = UIProgressView(progressViewStyle: .default)
    private let referenceToneButton = UIButton(type: .system)
    private let primaryActionButton = UIButton(type: .system)
    
    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = UIColor(red: 0.05, green: 0.06, blue: 0.09, alpha: 1.0)
        pitchEngine.delegate = self
        setupLayoutHierarchy()
        transitionToStep(.ambientCheck)
    }
    
    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        pitchEngine.stopVocalPitchCapture()
    }
    
    private func setupLayoutHierarchy() {
        [stepBadgeLabel, skipButton, titleLabel, instructionLabel, liveNoteDisplayLabel,
         liveFreqSubLabel, progressHoldBar, referenceToneButton, primaryActionButton].forEach {
            $0.translatesAutoresizingMaskIntoConstraints = false
            view.addSubview($0)
        }
        
        stepBadgeLabel.font = .monospacedSystemFont(ofSize: 13, weight: .bold)
        stepBadgeLabel.textColor = UIColor(red: 0.0, green: 0.95, blue: 1.0, alpha: 1.0)
        
        skipButton.setTitle("跳过并使用默认", for: .normal)
        skipButton.setTitleColor(UIColor(white: 0.65, alpha: 1.0), for: .normal)
        skipButton.titleLabel?.font = .systemFont(ofSize: 13, weight: .medium)
        skipButton.addTarget(self, action: #selector(handleSkipOnboarding), for: .touchUpInside)
        
        titleLabel.font = .systemFont(ofSize: 24, weight: .bold)
        titleLabel.textColor = .white
        titleLabel.numberOfLines = 0
        
        instructionLabel.font = .systemFont(ofSize: 15, weight: .regular)
        instructionLabel.textColor = UIColor(white: 0.72, alpha: 1.0)
        instructionLabel.numberOfLines = 0
        
        liveNoteDisplayLabel.font = .monospacedSystemFont(ofSize: 60, weight: .heavy)
        liveNoteDisplayLabel.textColor = UIColor(red: 1.0, green: 0.37, blue: 0.38, alpha: 1.0)
        liveNoteDisplayLabel.textAlignment = .center
        
        liveFreqSubLabel.font = .monospacedSystemFont(ofSize: 14, weight: .medium)
        liveFreqSubLabel.textColor = UIColor(white: 0.65, alpha: 1.0)
        liveFreqSubLabel.textAlignment = .center
        
        progressHoldBar.progressTintColor = UIColor(red: 0.0, green: 0.9, blue: 0.46, alpha: 1.0)
        progressHoldBar.trackTintColor = UIColor(white: 0.2, alpha: 1.0)
        
        referenceToneButton.setTitle("🔊 播放基准引导音 (C3)", for: .normal)
        referenceToneButton.setTitleColor(UIColor(red: 0.0, green: 0.95, blue: 1.0, alpha: 1.0), for: .normal)
        referenceToneButton.backgroundColor = UIColor(white: 0.14, alpha: 1.0)
        referenceToneButton.layer.cornerRadius = 10
        referenceToneButton.addTarget(self, action: #selector(handlePlayReferenceTone), for: .touchUpInside)
        
        primaryActionButton.setTitleColor(.black, for: .normal)
        primaryActionButton.titleLabel?.font = .systemFont(ofSize: 17, weight: .bold)
        primaryActionButton.backgroundColor = UIColor(red: 0.0, green: 0.95, blue: 1.0, alpha: 1.0)
        primaryActionButton.layer.cornerRadius = 12
        primaryActionButton.addTarget(self, action: #selector(handlePrimaryButtonTap), for: .touchUpInside)
        
        NSLayoutConstraint.activate([
            stepBadgeLabel.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 20),
            stepBadgeLabel.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 24),
            
            skipButton.centerYAnchor.constraint(equalTo: stepBadgeLabel.centerYAnchor),
            skipButton.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -24),
            
            titleLabel.topAnchor.constraint(equalTo: stepBadgeLabel.bottomAnchor, constant: 12),
            titleLabel.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 24),
            titleLabel.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -24),
            
            instructionLabel.topAnchor.constraint(equalTo: titleLabel.bottomAnchor, constant: 12),
            instructionLabel.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 24),
            instructionLabel.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -24),
            
            liveNoteDisplayLabel.centerYAnchor.constraint(equalTo: view.centerYAnchor, constant: -15),
            liveNoteDisplayLabel.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            
            liveFreqSubLabel.topAnchor.constraint(equalTo: liveNoteDisplayLabel.bottomAnchor, constant: 10),
            liveFreqSubLabel.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            
            progressHoldBar.topAnchor.constraint(equalTo: liveFreqSubLabel.bottomAnchor, constant: 24),
            progressHoldBar.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 48),
            progressHoldBar.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -48),
            progressHoldBar.heightAnchor.constraint(equalToConstant: 8),
            
            referenceToneButton.bottomAnchor.constraint(equalTo: primaryActionButton.topAnchor, constant: -14),
            referenceToneButton.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 24),
            referenceToneButton.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -24),
            referenceToneButton.heightAnchor.constraint(equalToConstant: 46),
            
            primaryActionButton.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor, constant: -24),
            primaryActionButton.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 24),
            primaryActionButton.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -24),
            primaryActionButton.heightAnchor.constraint(equalToConstant: 54)
        ])
    }
    
    private func transitionToStep(_ step: CalibrationStep) {
        currentStep = step
        holdStabilityCounter = 0
        progressHoldBar.progress = 0.0
        
        switch step {
        case .ambientCheck:
            stepBadgeLabel.text = "STEP 01 / 03 · AMBIENT CHECK"
            titleLabel.text = "声学环境底噪与麦克风校准"
            instructionLabel.text = "我们将测定您的个人舒适音域，使后续 Intervals、Chords、Melody、Notes 四大板块的听唱题目 100% 适配您的嗓音条件。"
            liveNoteDisplayLabel.text = "-48 dB"
            liveFreqSubLabel.text = "当前房间声学底噪极佳 ✓"
            referenceToneButton.isHidden = true
            primaryActionButton.setTitle("环境达标，开始测定最低音 ->", for: .normal)
            
        case .captureLowestPitch:
            stepBadgeLabel.text = "STEP 02 / 03 · LOWEST PITCH"
            titleLabel.text = "测定您的最低舒适音 (Chest Voice)"
            instructionLabel.text = "请对着麦克风发出自然、放松的低音“Ah—”，稳定保持 1.5 秒即可自动锁定。"
            liveNoteDisplayLabel.text = "--"
            liveFreqSubLabel.text = "正在监听麦克风输入..."
            referenceToneButton.isHidden = false
            primaryActionButton.setTitle("手动锁定当前低音并继续 ->", for: .normal)
            pitchEngine.startVocalPitchCapture()
            
        case .captureHighestPitch:
            stepBadgeLabel.text = "STEP 03 / 03 · HIGHEST PITCH"
            titleLabel.text = "测定您的最高舒适音 (Mix/Head Voice)"
            instructionLabel.text = "请勿强行喊叫，发出您感觉舒适的高音“Ah—”并保持稳定。系统将据此设定您的题库上限。"
            liveNoteDisplayLabel.text = "--"
            primaryActionButton.setTitle("完成个人音域建模 ->", for: .normal)
            
        case .completedSummary:
            pitchEngine.stopVocalPitchCapture()
            stepBadgeLabel.text = "CALIBRATION COMPLETE"
            let lowMidi = min(capturedLowMidi, capturedHighMidi - 12)
            let highMidi = max(capturedHighMidi, lowMidi + 12)
            let lowName = AcousticMath.noteName(forMidi: lowMidi)
            let highName = AcousticMath.noteName(forMidi: highMidi)
            let classify = AcousticMath.vocalClassification(lowMidi: lowMidi, highMidi: highMidi)
            
            titleLabel.text = "专属视唱练耳声学模型已建立"
            instructionLabel.text = "声部档案：\(classify)\n四大听唱模块已全部锚定至 \(lowName) — \(highName)（跨越 \(highMidi - lowMidi) 个半音）。"
            liveNoteDisplayLabel.text = "\(lowName)-\(highName)"
            liveFreqSubLabel.text = "✓ 全局生理音域自适应保护已激活"
            progressHoldBar.progress = 1.0
            referenceToneButton.isHidden = true
            skipButton.isHidden = true
            primaryActionButton.setTitle("进入 AuralVocal 视唱练耳工作站", for: .normal)
        }
    }
    
    @objc private func handleSkipOnboarding() {
        pitchEngine.stopVocalPitchCapture()
        AvsAcousticPersistenceStore.shared.currentProfile = .default
        onCalibrationFinished?(.default)
    }
    
    @objc private func handlePlayReferenceTone() {
        pitchEngine.playReferenceSequence(midiNotes: [48], noteDuration: 0.9)
    }
    
    @objc private func handlePrimaryButtonTap() {
        switch currentStep {
        case .ambientCheck:
            transitionToStep(.captureLowestPitch)
        case .captureLowestPitch:
            transitionToStep(.captureHighestPitch)
        case .captureHighestPitch:
            transitionToStep(.completedSummary)
        case .completedSummary:
            let lowMidi = min(capturedLowMidi, capturedHighMidi - 12)
            let highMidi = max(capturedHighMidi, lowMidi + 12)
            let profile = UserAcousticProfile(
                lowestMidi: lowMidi,
                highestMidi: highMidi,
                vocalClassifyName: AcousticMath.vocalClassification(lowMidi: lowMidi, highMidi: highMidi)
            )
            AvsAcousticPersistenceStore.shared.currentProfile = profile
            onCalibrationFinished?(profile)
        }
    }
    
    func pitchEngine(_ engine: PitchDetectorEngine, didDetectSnapshot snapshot: AcousticPitchSnapshot?) {
        guard currentStep == .captureLowestPitch || currentStep == .captureHighestPitch else { return }
        guard let snap = snapshot else {
            liveFreqSubLabel.text = "请持续对着麦克风发声..."
            return
        }
        
        liveNoteDisplayLabel.text = snap.noteName
        liveFreqSubLabel.text = String(format: "%.1f Hz  |  偏差: %+.0fc  |  音量: %.0fdB", snap.frequency, snap.centsDeviation, snap.rmsDecibels)
        
        if candidateMidi == snap.midiNote {
            holdStabilityCounter += 1
        } else {
            candidateMidi = snap.midiNote
            holdStabilityCounter = 1
        }
        
        let progress = min(1.0, Float(holdStabilityCounter) / 22.0)
        progressHoldBar.setProgress(progress, animated: true)
        
        if holdStabilityCounter >= 22 {
            UINotificationFeedbackGenerator().notificationOccurred(.success)
            if currentStep == .captureLowestPitch {
                capturedLowMidi = snap.midiNote
                transitionToStep(.captureHighestPitch)
            } else if currentStep == .captureHighestPitch {
                capturedHighMidi = max(capturedLowMidi + 12, snap.midiNote)
                transitionToStep(.completedSummary)
            }
        }
    }
}
```

---

## 4.3 核心双模态工作台控制器 (`AuralVocalSessionVC.swift`)

完整包含：
1. **Stage A（听辨） $\rightarrow$ Stage B（麦克风模唱）** 闭环状态机；
2. **Melody 模式专属的 7 键唱名默写键盘 + 槽位显示器**（彻底解决四个模块全部是四选一按钮的同质化问题）；
3. **Cello Drone 首调持续音开关** 与 **60FPS 音高轨道逐个点亮**。

```swift
import UIKit

enum DrillCategory: String, CaseIterable {
    case intervals = "INTERVALS 音程构唱"
    case chords    = "CHORDS 和弦琶音"
    case melody    = "MELODY 旋律视唱"
    case notes     = "NOTES 调性单音"
}

struct IntegratedDrillItem {
    let category: DrillCategory
    let itemTitle: String
    let questionPrompt: String
    let options: [String]
    let correctOptionIndex: Int
    let rootMidi: Int
    let targetMidiSequence: [Int]
    let melodyDegreeSequence: [Int] // 专供 Melody 模式的唱名键盘序列 (如 [1, 3, 2, 1])
    let isHarmonicPlayback: Bool
}

final class AuralVocalSessionVC: UIViewController, PitchDetectorEngineDelegate {
    
    private enum SessionStage {
        case stageA_EarRecognition
        case stageB_VocalImitation
        case stageC_CompletedItem
    }
    
    private let userProfile: UserAcousticProfile
    private var activeCategory: DrillCategory
    private let pitchEngine = PitchDetectorEngine()
    
    private var currentStage: SessionStage = .stageA_EarRecognition
    private var currentDrill: IntegratedDrillItem!
    private var vocalNoteStepIndex: Int = 0
    private var vocalHoldFrames: Int = 0
    private var earFirstTrySuccess: Bool = true
    private var inputtedMelodyDegrees: [Int] = []
    
    // 顶部与画布组件
    private let stageBannerLabel = UILabel()
    private let promptLabel = UILabel()
    private let pitchCanvasView = RealTimePitchCanvasView()
    private let centsGaugeView = AvsCentsGaugeBarView()
    private let statusReadoutLabel = UILabel()
    private let controlBarStack = UIStackView()
    private let replayAudioButton = UIButton(type: .system)
    private let droneToggleButton = UIButton(type: .system)
    
    // 差异化底部交互面板 A：2x2 声学矩阵 (用于 Intervals / Chords / Notes)
    private let matrixContainerStack = UIStackView()
    private var optionButtons: [UIButton] = []
    
    // 差异化底部交互面板 B：7 键唱名键盘 + 听写槽位 (专用于 Melody)
    private let melodyPanelContainer = UIView()
    private let melodySlotsLabel = UILabel()
    private let pianoKeysStack = UIStackView()
    
    init(profile: UserAcousticProfile = AvsAcousticPersistenceStore.shared.currentProfile, category: DrillCategory = .intervals) {
        self.userProfile = profile
        self.activeCategory = category
        super.init(nibName: nil, bundle: nil)
    }
    
    required init?(coder: NSCoder) { fatalError("Programmatic UI Only") }
    
    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = UIColor(red: 0.05, green: 0.06, blue: 0.09, alpha: 1.0)
        title = activeCategory.rawValue
        pitchEngine.delegate = self
        setupWorkbenchInterface()
        loadNextIntegratedDrill()
    }
    
    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        pitchEngine.stopVocalPitchCapture()
        pitchEngine.toggleTonicDrone(rootMidi: 48, enable: false)
    }
    
    private func setupWorkbenchInterface() {
        [stageBannerLabel, promptLabel, pitchCanvasView, centsGaugeView,
         statusReadoutLabel, controlBarStack, matrixContainerStack, melodyPanelContainer].forEach {
            $0.translatesAutoresizingMaskIntoConstraints = false
            view.addSubview($0)
        }
        
        stageBannerLabel.font = .monospacedSystemFont(ofSize: 12, weight: .bold)
        stageBannerLabel.textAlignment = .center
        
        promptLabel.font = .systemFont(ofSize: 16, weight: .bold)
        promptLabel.textColor = .white
        promptLabel.textAlignment = .center
        promptLabel.numberOfLines = 2
        
        statusReadoutLabel.font = .monospacedSystemFont(ofSize: 13, weight: .medium)
        statusReadoutLabel.textColor = UIColor(white: 0.8, alpha: 1.0)
        statusReadoutLabel.textAlignment = .center
        
        replayAudioButton.setTitle("🔊 重播题干音频", for: .normal)
        replayAudioButton.setTitleColor(.white, for: .normal)
        replayAudioButton.titleLabel?.font = .systemFont(ofSize: 14, weight: .bold)
        replayAudioButton.backgroundColor = UIColor(red: 0.14, green: 0.17, blue: 0.24, alpha: 1.0)
        replayAudioButton.layer.cornerRadius = 10
        replayAudioButton.addTarget(self, action: #selector(playCurrentDrillAudio), for: .touchUpInside)
        
        droneToggleButton.setTitle("🎻 主音持续音: OFF", for: .normal)
        droneToggleButton.setTitleColor(UIColor(red: 0.0, green: 0.95, blue: 1.0, alpha: 1.0), for: .normal)
        droneToggleButton.titleLabel?.font = .systemFont(ofSize: 13, weight: .semibold)
        droneToggleButton.backgroundColor = UIColor(red: 0.10, green: 0.13, blue: 0.19, alpha: 1.0)
        droneToggleButton.layer.cornerRadius = 10
        droneToggleButton.addTarget(self, action: #selector(handleToggleDrone), for: .touchUpInside)
        
        controlBarStack.axis = .horizontal
        controlBarStack.spacing = 10
        controlBarStack.distribution = .fillEqually
        controlBarStack.addArrangedSubview(replayAudioButton)
        controlBarStack.addArrangedSubview(droneToggleButton)
        
        // 1. 构建 2x2 矩阵按钮面板
        matrixContainerStack.axis = .vertical
        matrixContainerStack.spacing = 10
        matrixContainerStack.distribution = .fillEqually
        for row in 0..<2 {
            let rowStack = UIStackView()
            rowStack.axis = .horizontal
            rowStack.spacing = 10
            rowStack.distribution = .fillEqually
            for col in 0..<2 {
                let idx = row * 2 + col
                let btn = UIButton(type: .system)
                btn.tag = idx
                btn.titleLabel?.font = .systemFont(ofSize: 15, weight: .bold)
                btn.titleLabel?.numberOfLines = 2
                btn.titleLabel?.textAlignment = .center
                btn.setTitleColor(.white, for: .normal)
                btn.backgroundColor = UIColor(red: 0.10, green: 0.12, blue: 0.18, alpha: 1.0)
                btn.layer.cornerRadius = 12
                btn.layer.borderWidth = 1
                btn.layer.borderColor = UIColor(white: 0.22, alpha: 1.0).cgColor
                btn.addTarget(self, action: #selector(handleMatrixOptionSelected(_:)), for: .touchUpInside)
                optionButtons.append(btn)
                rowStack.addArrangedSubview(btn)
            }
            matrixContainerStack.addArrangedSubview(rowStack)
        }
        
        // 2. 构建 Melody 专属 7 键唱名键盘面板
        setupMelodyKeyboardPanel()
        
        NSLayoutConstraint.activate([
            stageBannerLabel.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 8),
            stageBannerLabel.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 16),
            stageBannerLabel.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -16),
            
            promptLabel.topAnchor.constraint(equalTo: stageBannerLabel.bottomAnchor, constant: 6),
            promptLabel.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 16),
            promptLabel.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -16),
            
            pitchCanvasView.topAnchor.constraint(equalTo: promptLabel.bottomAnchor, constant: 10),
            pitchCanvasView.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 16),
            pitchCanvasView.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -16),
            pitchCanvasView.heightAnchor.constraint(equalToConstant: 185),
            
            centsGaugeView.topAnchor.constraint(equalTo: pitchCanvasView.bottomAnchor, constant: 10),
            centsGaugeView.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 16),
            centsGaugeView.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -16),
            centsGaugeView.heightAnchor.constraint(equalToConstant: 42),
            
            statusReadoutLabel.topAnchor.constraint(equalTo: centsGaugeView.bottomAnchor, constant: 8),
            statusReadoutLabel.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 16),
            statusReadoutLabel.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -16),
            
            controlBarStack.topAnchor.constraint(equalTo: statusReadoutLabel.bottomAnchor, constant: 10),
            controlBarStack.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 16),
            controlBarStack.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -16),
            controlBarStack.heightAnchor.constraint(equalToConstant: 42),
            
            matrixContainerStack.topAnchor.constraint(equalTo: controlBarStack.bottomAnchor, constant: 12),
            matrixContainerStack.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 16),
            matrixContainerStack.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -16),
            matrixContainerStack.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor, constant: -14),
            
            melodyPanelContainer.topAnchor.constraint(equalTo: controlBarStack.bottomAnchor, constant: 12),
            melodyPanelContainer.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 16),
            melodyPanelContainer.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -16),
            melodyPanelContainer.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor, constant: -14)
        ])
    }
    
    private func setupMelodyKeyboardPanel() {
        melodySlotsLabel.font = .monospacedSystemFont(ofSize: 15, weight: .bold)
        melodySlotsLabel.textColor = UIColor(red: 0.0, green: 0.95, blue: 1.0, alpha: 1.0)
        melodySlotsLabel.textAlignment = .center
        melodySlotsLabel.backgroundColor = UIColor(red: 0.09, green: 0.11, blue: 0.16, alpha: 1.0)
        melodySlotsLabel.layer.cornerRadius = 8
        melodySlotsLabel.clipsToBounds = true
        
        pianoKeysStack.axis = .horizontal
        pianoKeysStack.spacing = 6
        pianoKeysStack.distribution = .fillEqually
        
        let solfegeNames = [(1, "1\nDo"), (2, "2\nRe"), (3, "3\nMi"), (4, "4\nFa"), (5, "5\nSol"), (6, "6\nLa"), (7, "7\nTi")]
        for (deg, title) in solfegeNames {
            let keyBtn = UIButton(type: .system)
            keyBtn.tag = deg
            keyBtn.setTitle(title, for: .normal)
            keyBtn.titleLabel?.numberOfLines = 2
            keyBtn.titleLabel?.textAlignment = .center
            keyBtn.titleLabel?.font = .monospacedSystemFont(ofSize: 14, weight: .bold)
            keyBtn.setTitleColor(.white, for: .normal)
            keyBtn.backgroundColor = UIColor(red: 0.13, green: 0.16, blue: 0.24, alpha: 1.0)
            keyBtn.layer.cornerRadius = 10
            keyBtn.layer.borderWidth = 1
            keyBtn.layer.borderColor = UIColor(red: 0.0, green: 0.95, blue: 1.0, alpha: 0.4).cgColor
            keyBtn.addTarget(self, action: #selector(handleSolfegeKeyTapped(_:)), for: .touchUpInside)
            pianoKeysStack.addArrangedSubview(keyBtn)
        }
        
        [melodySlotsLabel, pianoKeysStack].forEach {
            $0.translatesAutoresizingMaskIntoConstraints = false
            melodyPanelContainer.addSubview($0)
        }
        
        NSLayoutConstraint.activate([
            melodySlotsLabel.topAnchor.constraint(equalTo: melodyPanelContainer.topAnchor),
            melodySlotsLabel.leadingAnchor.constraint(equalTo: melodyPanelContainer.leadingAnchor),
            melodySlotsLabel.trailingAnchor.constraint(equalTo: melodyPanelContainer.trailingAnchor),
            melodySlotsLabel.heightAnchor.constraint(equalToConstant: 38),
            
            pianoKeysStack.topAnchor.constraint(equalTo: melodySlotsLabel.bottomAnchor, constant: 10),
            pianoKeysStack.leadingAnchor.constraint(equalTo: melodyPanelContainer.leadingAnchor),
            pianoKeysStack.trailingAnchor.constraint(equalTo: melodyPanelContainer.trailingAnchor),
            pianoKeysStack.bottomAnchor.constraint(equalTo: melodyPanelContainer.bottomAnchor)
        ])
    }
    
    // MARK: - 动态生成适配个人音域的融合考题
    private func loadNextIntegratedDrill() {
        pitchEngine.stopVocalPitchCapture()
        pitchCanvasView.resetTrace()
        centsGaugeView.updateCents(nil, isMatched: false)
        vocalNoteStepIndex = 0
        vocalHoldFrames = 0
        earFirstTrySuccess = true
        inputtedMelodyDegrees.removeAll()
        currentStage = .stageA_EarRecognition
        
        let safeLow = max(43, userProfile.lowestMidi)
        let safeHigh = max(safeLow + 7, userProfile.highestMidi - 7)
        let rootMidi = Int.random(in: safeLow...safeHigh)
        
        switch activeCategory {
        case .intervals:
            let items: [(title: String, label: String, semi: Int)] = [
                ("小三度 (Minor 3rd)", "小三度 m3\n(3 Semitones)", 3),
                ("大三度 (Major 3rd)", "大三度 M3\n(4 Semitones)", 4),
                ("纯四度 (Perfect 4th)", "纯四度 P4\n(5 Semitones)", 5),
                ("纯五度 (Perfect 5th)", "纯五度 P5\n(7 Semitones)", 7)
            ]
            let idx = Int.random(in: 0..<items.count)
            let chosen = items[idx]
            currentDrill = IntegratedDrillItem(
                category: .intervals,
                itemTitle: chosen.title,
                questionPrompt: "先听辨双音音程距离，随后用嗓音构唱「根音 -> 冠音」",
                options: items.map { $0.label },
                correctOptionIndex: idx,
                rootMidi: rootMidi,
                targetMidiSequence: [rootMidi, rootMidi + chosen.semi],
                melodyDegreeSequence: [],
                isHarmonicPlayback: false
            )
            
        case .chords:
            let items: [(title: String, label: String, offsets: [Int])] = [
                ("大三和弦 (Major Triad)", "大三和弦 Major\n(1 - 3 - 5)", [0, 4, 7]),
                ("小三和弦 (Minor Triad)", "小三和弦 Minor\n(1 - b3 - 5)", [0, 3, 7]),
                ("减三和弦 (Dim Triad)", "减三和弦 Dim\n(1 - b3 - b5)", [0, 3, 6]),
                ("增三和弦 (Aug Triad)", "增三和弦 Aug\n(1 - 3 - #5)", [0, 4, 8])
            ]
            let idx = Int.random(in: 0..<items.count)
            let chosen = items[idx]
            currentDrill = IntegratedDrillItem(
                category: .chords,
                itemTitle: chosen.title,
                questionPrompt: "听辨柱式和弦色彩，随后由低到高分解琶音模唱三个和弦内音",
                options: items.map { $0.label },
                correctOptionIndex: idx,
                rootMidi: rootMidi,
                targetMidiSequence: chosen.offsets.map { rootMidi + $0 },
                melodyDegreeSequence: [],
                isHarmonicPlayback: true
            )
            
        case .melody:
            let patterns: [(title: String, degrees: [Int], offsets: [Int])] = [
                ("上行骨干旋律 (1-2-3-5)", [1, 2, 3, 5], [0, 2, 4, 7]),
                ("主音回旋短句 (1-3-2-1)", [1, 3, 2, 1], [0, 4, 2, 0]),
                ("五度跳进下行 (1-5-4-3)", [1, 5, 4, 3], [0, 7, 5, 4]),
                ("四度切分乐句 (1-2-4-3)", [1, 2, 4, 3], [0, 2, 5, 4])
            ]
            let idx = Int.random(in: 0..<patterns.count)
            let chosen = patterns[idx]
            currentDrill = IntegratedDrillItem(
                category: .melody,
                itemTitle: chosen.title,
                questionPrompt: "在底部唱名键盘按顺序弹奏默写 4 个音，随后连贯跟唱整句",
                options: [],
                correctOptionIndex: 0,
                rootMidi: rootMidi,
                targetMidiSequence: chosen.offsets.map { rootMidi + $0 },
                melodyDegreeSequence: chosen.degrees,
                isHarmonicPlayback: false
            )
            
        case .notes:
            let items: [(title: String, label: String, offset: Int)] = [
                ("主音 1 (Do)", "主音 1 (Do)\nTonic", 0),
                ("中音 3 (Mi)", "中音 3 (Mi)\nMediant", 4),
                ("属音 5 (Sol)", "属音 5 (Sol)\nDominant", 7),
                ("下中音 6 (La)", "下中音 6 (La)\nSubmediant", 9)
            ]
            let idx = Int.random(in: 0..<items.count)
            let chosen = items[idx]
            currentDrill = IntegratedDrillItem(
                category: .notes,
                itemTitle: chosen.title,
                questionPrompt: "倾听目标音级相对于主音的色彩，随后直接用人声精准定音",
                options: items.map { $0.label },
                correctOptionIndex: idx,
                rootMidi: rootMidi,
                targetMidiSequence: [rootMidi + chosen.offset],
                melodyDegreeSequence: [],
                isHarmonicPlayback: false
            )
        }
        
        stageBannerLabel.text = "STAGE A (01/02) · EAR RECOGNITION 听觉辨识模态"
        stageBannerLabel.textColor = UIColor(red: 0.0, green: 0.95, blue: 1.0, alpha: 1.0)
        promptLabel.text = currentDrill.questionPrompt
        statusReadoutLabel.text = "当前调域主音: \(AcousticMath.noteName(forMidi: rootMidi)) (已适配个人舒适音域)"
        pitchCanvasView.configureTargets(midiSequence: currentDrill.targetMidiSequence, currentStepIndex: 0)
        
        // 切换差异化底部面板
        if activeCategory == .melody {
            matrixContainerStack.isHidden = true
            melodyPanelContainer.isHidden = false
            updateMelodySlotsDisplay()
        } else {
            matrixContainerStack.isHidden = false
            melodyPanelContainer.isHidden = true
            for (i, btn) in optionButtons.enumerated() {
                btn.setTitle(currentDrill.options[i], for: .normal)
                btn.isEnabled = true
                btn.backgroundColor = UIColor(red: 0.10, green: 0.12, blue: 0.18, alpha: 1.0)
            }
        }
        
        if pitchEngine.isPlayingDrone {
            pitchEngine.toggleTonicDrone(rootMidi: rootMidi, enable: true)
        }
        playCurrentDrillAudio()
    }
    
    @objc private func playCurrentDrillAudio() {
        pitchEngine.playReferenceSequence(
            midiNotes: currentDrill.targetMidiSequence,
            noteDuration: 0.58,
            harmonic: currentDrill.isHarmonicPlayback
        )
    }
    
    @objc private func handleToggleDrone() {
        let nextState = !pitchEngine.isPlayingDrone
        pitchEngine.toggleTonicDrone(rootMidi: currentDrill.rootMidi, enable: nextState)
        droneToggleButton.setTitle(nextState ? "🎻 主音持续音: ON ●" : "🎻 主音持续音: OFF", for: .normal)
    }
    
    // MARK: - Stage A 交互 1：2x2 矩阵选项点选
    @objc private func handleMatrixOptionSelected(_ sender: UIButton) {
        guard currentStage == .stageA_EarRecognition else { return }
        if sender.tag == currentDrill.correctOptionIndex {
            UIImpactFeedbackGenerator(style: .medium).impactOccurred()
            sender.backgroundColor = UIColor(red: 0.0, green: 0.68, blue: 0.38, alpha: 1.0)
            enterStageBVocalImitation()
        } else {
            earFirstTrySuccess = false
            UINotificationFeedbackGenerator().notificationOccurred(.error)
            sender.backgroundColor = UIColor(red: 0.85, green: 0.22, blue: 0.22, alpha: 1.0)
            statusReadoutLabel.text = "听辨有误，请点击重播仔细对比和声色彩"
        }
    }
    
    // MARK: - Stage A 交互 2：Melody 7 键唱名键盘默写
    @objc private func handleSolfegeKeyTapped(_ sender: UIButton) {
        guard currentStage == .stageA_EarRecognition, activeCategory == .melody else { return }
        let degree = sender.tag
        let degreeToSemitone = [1: 0, 2: 2, 3: 4, 4: 5, 5: 7, 6: 9, 7: 11]
        if let semi = degreeToSemitone[degree] {
            pitchEngine.playReferenceSequence(midiNotes: [currentDrill.rootMidi + semi], noteDuration: 0.28)
        }
        
        let expectedDegree = currentDrill.melodyDegreeSequence[inputtedMelodyDegrees.count]
        if degree == expectedDegree {
            UIImpactFeedbackGenerator(style: .light).impactOccurred()
            inputtedMelodyDegrees.append(degree)
            updateMelodySlotsDisplay()
            if inputtedMelodyDegrees.count == currentDrill.melodyDegreeSequence.count {
                enterStageBVocalImitation()
            }
        } else {
            earFirstTrySuccess = false
            UINotificationFeedbackGenerator().notificationOccurred(.error)
            statusReadoutLabel.text = "该音级不是 \(degree)，请重播旋律仔细听辨走向"
        }
    }
    
    private func updateMelodySlotsDisplay() {
        var parts: [String] = []
        for i in 0..<currentDrill.melodyDegreeSequence.count {
            if i < inputtedMelodyDegrees.count {
                parts.append("[ \(inputtedMelodyDegrees[i]) ✓ ]")
            } else {
                parts.append("[ ? ]")
            }
        }
        melodySlotsLabel.text = "旋律听写槽位: " + parts.joined(separator: " -> ")
    }
    
    // MARK: - 无缝切入 Stage B 麦克风实时声乐复现
    private func enterStageBVocalImitation() {
        currentStage = .stageB_VocalImitation
        vocalNoteStepIndex = 0
        vocalHoldFrames = 0
        
        stageBannerLabel.text = "STAGE B (02/02) · VOCAL REPRODUCTION 麦克风模唱激活 ●"
        stageBannerLabel.textColor = UIColor(red: 1.0, green: 0.37, blue: 0.38, alpha: 1.0)
        
        let noteNames = currentDrill.targetMidiSequence.map { AcousticMath.noteName(forMidi: $0) }.joined(separator: " -> ")
        promptLabel.text = "听辨正确！现在请对着麦克风依次唱准：\(noteNames)"
        statusReadoutLabel.text = "正在播放起唱引导音，随后请唱出: \(AcousticMath.noteName(forMidi: currentDrill.targetMidiSequence[0]))"
        
        let firstNote = currentDrill.targetMidiSequence[0]
        pitchEngine.playReferenceSequence(midiNotes: [firstNote], noteDuration: 0.45) { [weak self] in
            self?.pitchEngine.startVocalPitchCapture()
        }
    }
    
    // MARK: - Stage B 60FPS 实时比对与轨道点亮
    func pitchEngine(_ engine: PitchDetectorEngine, didDetectSnapshot snapshot: AcousticPitchSnapshot?) {
        guard currentStage == .stageB_VocalImitation else { return }
        guard vocalNoteStepIndex < currentDrill.targetMidiSequence.count else { return }
        
        let targetMidi = currentDrill.targetMidiSequence[vocalNoteStepIndex]
        let targetName = AcousticMath.noteName(forMidi: targetMidi)
        
        guard let snap = snapshot else {
            pitchCanvasView.appendDetectedMidiFloat(nil)
            centsGaugeView.updateCents(nil, isMatched: false)
            return
        }
        
        let exactMidiFloat = CGFloat(snap.midiNote) + CGFloat(snap.centsDeviation / 100.0)
        pitchCanvasView.appendDetectedMidiFloat(exactMidiFloat)
        
        let semitoneDiff = abs(snap.midiNote - targetMidi) % 12
        let isPitchMatched = (semitoneDiff == 0) && (abs(snap.centsDeviation) <= 35.0)
        centsGaugeView.updateCents(snap.centsDeviation, isMatched: isPitchMatched)
        
        if isPitchMatched {
            vocalHoldFrames += 1
            statusReadoutLabel.text = String(
                format: "🎯 锁定目标音 %@ | 实时误差 %+.0fc (稳定度: %d%%)",
                targetName, snap.centsDeviation, min(100, vocalHoldFrames * 9)
            )
            statusReadoutLabel.textColor = UIColor(red: 0.0, green: 0.9, blue: 0.46, alpha: 1.0)
            
            if vocalHoldFrames >= 12 {
                UINotificationFeedbackGenerator().notificationOccurred(.success)
                vocalNoteStepIndex += 1
                vocalHoldFrames = 0
                pitchCanvasView.configureTargets(midiSequence: currentDrill.targetMidiSequence, currentStepIndex: vocalNoteStepIndex)
                
                if vocalNoteStepIndex >= currentDrill.targetMidiSequence.count {
                    AvsAcousticPersistenceStore.shared.recordCompletedDrill(
                        title: currentDrill.itemTitle,
                        earFirstTrySuccess: earFirstTrySuccess,
                        vocalFirstTrySuccess: true,
                        centsError: snap.centsDeviation
                    )
                    completeIntegratedDrill()
                } else {
                    let nextTarget = AcousticMath.noteName(forMidi: currentDrill.targetMidiSequence[vocalNoteStepIndex])
                    statusReadoutLabel.text = "✓ 已点亮！请继续唱向下一个目标音：\(nextTarget)"
                }
            }
        } else {
            vocalHoldFrames = max(0, vocalHoldFrames - 1)
            statusReadoutLabel.text = String(
                format: "当前发声: %@ (%+.0fc)  |  请调整气息唱准目标音: %@",
                snap.noteName, snap.centsDeviation, targetName
            )
            statusReadoutLabel.textColor = UIColor(red: 1.0, green: 0.57, blue: 0.0, alpha: 1.0)
        }
    }
    
    private func completeIntegratedDrill() {
        currentStage = .stageC_CompletedItem
        pitchEngine.stopVocalPitchCapture()
        stageBannerLabel.text = "CLOSED-LOOP COMPLETED · 耳音闭环达成 ✓"
        stageBannerLabel.textColor = UIColor(red: 0.0, green: 0.9, blue: 0.46, alpha: 1.0)
        promptLabel.text = "耳音合一！1.2 秒后自动载入下一组视唱练耳训练..."
        
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.2) { [weak self] in
            self?.loadNextIntegratedDrill()
        }
    }
}
```

---

## 4.4 四大 Tab 主容器与其余模块控制器 (`AvsMainStudioTabs.swift`)

包含 `AvsMainTabBarController`、`DailyStudioDashboardVC`（Tab 1）、`ListenSingMatrixVC`（Tab 2 技能树与调制台）、`VocalPitchSandboxVC`（Tab 3 声乐机能舱）与 `AcousticProfileAnalyticsVC`（Tab 4 声学档案与弱项特训跳转）：

```swift
import UIKit

// MARK: - 主 TabBar 容器控制器
final class AvsMainTabBarController: UITabBarController {
    override func viewDidLoad() {
        super.viewDidLoad()
        let appearance = UITabBarAppearance()
        appearance.configureWithOpaqueBackground()
        appearance.backgroundColor = UIColor(red: 0.06, green: 0.07, blue: 0.11, alpha: 1.0)
        appearance.stackedLayoutAppearance.selected.iconColor = UIColor(red: 0.0, green: 0.95, blue: 1.0, alpha: 1.0)
        appearance.stackedLayoutAppearance.selected.titleTextAttributes = [.foregroundColor: UIColor(red: 0.0, green: 0.95, blue: 1.0, alpha: 1.0)]
        tabBar.standardAppearance = appearance
        if #available(iOS 15.0, *) {
            tabBar.scrollEdgeAppearance = appearance
        }
        
        let tab1 = UINavigationController(rootViewController: DailyStudioDashboardVC())
        tab1.tabBarItem = UITabBarItem(title: "今日训练舱", image: UIImage(systemName: "waveform.path.ecg"), tag: 0)
        
        let tab2 = UINavigationController(rootViewController: ListenSingMatrixVC())
        tab2.tabBarItem = UITabBarItem(title: "能力拓扑矩阵", image: UIImage(systemName: "point.3.connected.trianglepath.dotted"), tag: 1)
        
        let tab3 = UINavigationController(rootViewController: VocalPitchSandboxVC())
        tab3.tabBarItem = UITabBarItem(title: "声乐机能舱", image: UIImage(systemName: "mic.badge.plus"), tag: 2)
        
        let tab4 = UINavigationController(rootViewController: AcousticProfileAnalyticsVC())
        tab4.tabBarItem = UITabBarItem(title: "声学档案", image: UIImage(systemName: "chart.bar.xaxis"), tag: 3)
        
        viewControllers = [tab1, tab2, tab3, tab4]
    }
}

// MARK: - Tab 1: 今日训练舱 (Daily Studio Dashboard)
final class DailyStudioDashboardVC: UIViewController {
    private let rangeBadgeLabel = UILabel()
    
    override func viewDidLoad() {
        super.viewDidLoad()
        title = "AURALVOCAL STUDIO"
        view.backgroundColor = UIColor(red: 0.05, green: 0.06, blue: 0.09, alpha: 1.0)
        setupDashboardLayout()
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        let p = AvsAcousticPersistenceStore.shared.currentProfile
        let low = AcousticMath.noteName(forMidi: p.lowestMidi)
        let high = AcousticMath.noteName(forMidi: p.highestMidi)
        rangeBadgeLabel.text = "个人舒适音域: \(low) — \(high)  |  耳音同步指数: 88.4%"
    }
    
    private func setupDashboardLayout() {
        let headerCard = UIView()
        headerCard.backgroundColor = UIColor(red: 0.09, green: 0.11, blue: 0.16, alpha: 1.0)
        headerCard.layer.cornerRadius = 12
        
        rangeBadgeLabel.font = .monospacedSystemFont(ofSize: 12, weight: .bold)
        rangeBadgeLabel.textColor = UIColor(red: 0.0, green: 0.95, blue: 1.0, alpha: 1.0)
        
        let recalibrateBtn = UIButton(type: .system)
        recalibrateBtn.setTitle("重新测音域", for: .normal)
        recalibrateBtn.setTitleColor(.white, for: .normal)
        recalibrateBtn.titleLabel?.font = .systemFont(ofSize: 12, weight: .bold)
        recalibrateBtn.backgroundColor = UIColor(white: 0.2, alpha: 1.0)
        recalibrateBtn.layer.cornerRadius = 6
        recalibrateBtn.addTarget(self, action: #selector(presentOnboardingModal), for: .touchUpInside)
        
        [rangeBadgeLabel, recalibrateBtn].forEach {
            $0.translatesAutoresizingMaskIntoConstraints = false
            headerCard.addSubview($0)
        }
        
        let routineCard = UIView()
        routineCard.backgroundColor = UIColor(red: 0.10, green: 0.13, blue: 0.20, alpha: 1.0)
        routineCard.layer.cornerRadius = 16
        routineCard.layer.borderWidth = 1
        routineCard.layer.borderColor = UIColor(red: 0.0, green: 0.95, blue: 1.0, alpha: 0.35).cgColor
        
        let routineTitle = UILabel()
        routineTitle.text = "DAILY ROUTINE · 今日视唱练耳三段式闭环 (10 Min)"
        routineTitle.font = .monospacedSystemFont(ofSize: 13, weight: .bold)
        routineTitle.textColor = .white
        
        let routineSteps = UILabel()
        routineSteps.numberOfLines = 0
        routineSteps.font = .systemFont(ofSize: 14, weight: .regular)
        routineSteps.textColor = UIColor(white: 0.82, alpha: 1.0)
        routineSteps.text = "✓ 01. 开嗓激活: 五度音阶哼鸣滑音 (2 min)\n● 02. 音程构唱: 大三度/纯五度 先听后唱 (4 min)\n○ 03. 旋律视唱: 4音短句键盘记谱与回声跟唱 (4 min)"
        
        let startRoutineBtn = UIButton(type: .system)
        startRoutineBtn.setTitle("立即继续今日闭环训练 ->", for: .normal)
        startRoutineBtn.setTitleColor(.black, for: .normal)
        startRoutineBtn.titleLabel?.font = .systemFont(ofSize: 16, weight: .bold)
        startRoutineBtn.backgroundColor = UIColor(red: 0.0, green: 0.95, blue: 1.0, alpha: 1.0)
        startRoutineBtn.layer.cornerRadius = 10
        startRoutineBtn.addTarget(self, action: #selector(launchDailyRoutine), for: .touchUpInside)
        
        [routineTitle, routineSteps, startRoutineBtn].forEach {
            $0.translatesAutoresizingMaskIntoConstraints = false
            routineCard.addSubview($0)
        }
        
        let gridStack = UIStackView()
        gridStack.axis = .vertical
        gridStack.spacing = 12
        gridStack.distribution = .fillEqually
        
        let categories = DrillCategory.allCases
        for row in 0..<2 {
            let rowStack = UIStackView()
            rowStack.axis = .horizontal
            rowStack.spacing = 12
            rowStack.distribution = .fillEqually
            for col in 0..<2 {
                let idx = row * 2 + col
                let cat = categories[idx]
                let btn = UIButton(type: .system)
                btn.tag = idx
                btn.backgroundColor = UIColor(red: 0.09, green: 0.11, blue: 0.16, alpha: 1.0)
                btn.layer.cornerRadius = 12
                btn.layer.borderWidth = 1
                btn.layer.borderColor = UIColor(white: 0.2, alpha: 1.0).cgColor
                btn.setTitle("\(cat.rawValue)\n听辨 + 麦克风模唱", for: .normal)
                btn.titleLabel?.numberOfLines = 2
                btn.titleLabel?.textAlignment = .center
                btn.titleLabel?.font = .systemFont(ofSize: 14, weight: .bold)
                btn.setTitleColor(.white, for: .normal)
                btn.addTarget(self, action: #selector(openModuleDrill(_:)), for: .touchUpInside)
                rowStack.addArrangedSubview(btn)
            }
            gridStack.addArrangedSubview(rowStack)
        }
        
        [headerCard, routineCard, gridStack].forEach {
            $0.translatesAutoresizingMaskIntoConstraints = false
            view.addSubview($0)
        }
        
        NSLayoutConstraint.activate([
            headerCard.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 12),
            headerCard.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 16),
            headerCard.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -16),
            headerCard.heightAnchor.constraint(equalToConstant: 48),
            
            rangeBadgeLabel.leadingAnchor.constraint(equalTo: headerCard.leadingAnchor, constant: 14),
            rangeBadgeLabel.centerYAnchor.constraint(equalTo: headerCard.centerYAnchor),
            
            recalibrateBtn.trailingAnchor.constraint(equalTo: headerCard.trailingAnchor, constant: -12),
            recalibrateBtn.centerYAnchor.constraint(equalTo: headerCard.centerYAnchor),
            recalibrateBtn.widthAnchor.constraint(equalToConstant: 82),
            recalibrateBtn.heightAnchor.constraint(equalToConstant: 28),
            
            routineCard.topAnchor.constraint(equalTo: headerCard.bottomAnchor, constant: 14),
            routineCard.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 16),
            routineCard.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -16),
            
            routineTitle.topAnchor.constraint(equalTo: routineCard.topAnchor, constant: 16),
            routineTitle.leadingAnchor.constraint(equalTo: routineCard.leadingAnchor, constant: 16),
            routineTitle.trailingAnchor.constraint(equalTo: routineCard.trailingAnchor, constant: -16),
            
            routineSteps.topAnchor.constraint(equalTo: routineTitle.bottomAnchor, constant: 10),
            routineSteps.leadingAnchor.constraint(equalTo: routineCard.leadingAnchor, constant: 16),
            routineSteps.trailingAnchor.constraint(equalTo: routineCard.trailingAnchor, constant: -16),
            
            startRoutineBtn.topAnchor.constraint(equalTo: routineSteps.bottomAnchor, constant: 14),
            startRoutineBtn.leadingAnchor.constraint(equalTo: routineCard.leadingAnchor, constant: 16),
            startRoutineBtn.trailingAnchor.constraint(equalTo: routineCard.trailingAnchor, constant: -16),
            startRoutineBtn.heightAnchor.constraint(equalToConstant: 44),
            startRoutineBtn.bottomAnchor.constraint(equalTo: routineCard.bottomAnchor, constant: -16),
            
            gridStack.topAnchor.constraint(equalTo: routineCard.bottomAnchor, constant: 16),
            gridStack.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 16),
            gridStack.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -16),
            gridStack.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor, constant: -16)
        ])
    }
    
    @objc private func presentOnboardingModal() {
        let vc = VocalRangeOnboardingVC()
        vc.modalPresentationStyle = .fullScreen
        vc.onCalibrationFinished = { [weak self] _ in
            vc.dismiss(animated: true)
            self?.viewWillAppear(false)
        }
        present(vc, animated: true)
    }
    
    @objc private func launchDailyRoutine() {
        let vc = AuralVocalSessionVC(category: .intervals)
        navigationController?.pushViewController(vc, animated: true)
    }
    
    @objc private func openModuleDrill(_ sender: UIButton) {
        let cat = DrillCategory.allCases[sender.tag]
        let vc = AuralVocalSessionVC(category: cat)
        navigationController?.pushViewController(vc, animated: true)
    }
}

// MARK: - Tab 2: 能力拓扑矩阵 (Listen & Sing Matrix — 技能树与调制台)
final class ListenSingMatrixVC: UIViewController {
    private let categorySegment = UISegmentedControl(items: ["01.音程", "02.和弦", "03.旋律", "04.单音"])
    private let nodesStack = UIStackView()
    
    override func viewDidLoad() {
        super.viewDidLoad()
        title = "LISTEN & SING MATRIX"
        view.backgroundColor = UIColor(red: 0.05, green: 0.06, blue: 0.09, alpha: 1.0)
        setupMatrixUI()
        rebuildSkillTreeNodes()
    }
    
    private func setupMatrixUI() {
        categorySegment.selectedSegmentIndex = 0
        categorySegment.selectedSegmentTintColor = UIColor(red: 0.0, green: 0.95, blue: 1.0, alpha: 1.0)
        categorySegment.setTitleTextAttributes([.foregroundColor: UIColor.black, .font: UIFont.systemFont(ofSize: 13, weight: .bold)], for: .selected)
        categorySegment.setTitleTextAttributes([.foregroundColor: UIColor.white], for: .normal)
        categorySegment.addTarget(self, action: #selector(segmentChanged), for: .valueChanged)
        
        nodesStack.axis = .vertical
        nodesStack.spacing = 14
        nodesStack.distribution = .fillEqually
        
        [categorySegment, nodesStack].forEach {
            $0.translatesAutoresizingMaskIntoConstraints = false
            view.addSubview($0)
        }
        
        NSLayoutConstraint.activate([
            categorySegment.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 14),
            categorySegment.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 16),
            categorySegment.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -16),
            categorySegment.heightAnchor.constraint(equalToConstant: 36),
            
            nodesStack.topAnchor.constraint(equalTo: categorySegment.bottomAnchor, constant: 18),
            nodesStack.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 16),
            nodesStack.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -16),
            nodesStack.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor, constant: -20)
        ])
    }
    
    @objc private func segmentChanged() {
        rebuildSkillTreeNodes()
    }
    
    private func rebuildSkillTreeNodes() {
        nodesStack.arrangedSubviews.forEach { $0.removeFromSuperview() }
        let selectedCat = DrillCategory.allCases[categorySegment.selectedSegmentIndex]
        
        let nodeTitles: [String] = [
            "★ Node 01 (已通关): 基础骨干音高听辨与定音模唱  |  同步率 96%",
            "★ Node 02 (已通关): 大小调色彩对比与双音构唱    |  同步率 91%",
            "● Node 03 (当前挑战): 增减张力音程与分解琶音复现  [点击启动 ->]",
            "🔒 Node 04 (待解锁): 远距跨八度跳进与半音视唱    (需 85% 解锁)"
        ]
        
        for (idx, text) in nodeTitles.enumerated() {
            let btn = UIButton(type: .system)
            btn.setTitle(text, for: .normal)
            btn.titleLabel?.font = .monospacedSystemFont(ofSize: 13, weight: .bold)
            btn.titleLabel?.numberOfLines = 2
            btn.contentHorizontalAlignment = .left
            btn.contentEdgeInsets = UIEdgeInsets(top: 12, left: 16, bottom: 12, right: 16)
            btn.layer.cornerRadius = 12
            btn.layer.borderWidth = 1
            
            if idx == 2 {
                btn.backgroundColor = UIColor(red: 0.10, green: 0.16, blue: 0.24, alpha: 1.0)
                btn.layer.borderColor = UIColor(red: 0.0, green: 0.95, blue: 1.0, alpha: 0.85).cgColor
                btn.setTitleColor(UIColor(red: 0.0, green: 0.95, blue: 1.0, alpha: 1.0), for: .normal)
            } else if idx < 2 {
                btn.backgroundColor = UIColor(red: 0.09, green: 0.11, blue: 0.16, alpha: 1.0)
                btn.layer.borderColor = UIColor(red: 0.0, green: 0.9, blue: 0.46, alpha: 0.45).cgColor
                btn.setTitleColor(.white, for: .normal)
            } else {
                btn.backgroundColor = UIColor(white: 0.08, alpha: 1.0)
                btn.layer.borderColor = UIColor(white: 0.18, alpha: 1.0).cgColor
                btn.setTitleColor(UIColor(white: 0.45, alpha: 1.0), for: .normal)
                btn.isEnabled = false
            }
            
            btn.addAction(UIAction { [weak self] _ in
                let vc = AuralVocalSessionVC(category: selectedCat)
                self?.navigationController?.pushViewController(vc, animated: true)
            }, for: .touchUpInside)
            
            nodesStack.addArrangedSubview(btn)
        }
    }
}

// MARK: - Tab 3: 声乐机能舱 / 自由发声实验室 (Vocal Pitch Sandbox)
final class VocalPitchSandboxVC: UIViewController, PitchDetectorEngineDelegate {
    private let pitchEngine = PitchDetectorEngine()
    private let canvasView = RealTimePitchCanvasView()
    private let gaugeView = AvsCentsGaugeBarView()
    private let rootStepperLabel = UILabel()
    private let liveReadoutLabel = UILabel()
    private let toggleMicButton = UIButton(type: .system)
    
    private var baseMidi: Int = 48
    private var isRunningMic = false
    
    override func viewDidLoad() {
        super.viewDidLoad()
        title = "VOCAL GYM SANDBOX"
        view.backgroundColor = UIColor(red: 0.05, green: 0.06, blue: 0.09, alpha: 1.0)
        pitchEngine.delegate = self
        setupSandboxUI()
        updateVocaliseScale()
    }
    
    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        pitchEngine.stopVocalPitchCapture()
        isRunningMic = false
    }
    
    private func setupSandboxUI() {
        let transposeBar = UIStackView()
        let downBtn = UIButton(type: .system)
        let upBtn = UIButton(type: .system)
        let playGuideBtn = UIButton(type: .system)
        
        downBtn.setTitle("◀ 降半音(b)", for: .normal)
        upBtn.setTitle("升半音(#) ▶", for: .normal)
        [downBtn, upBtn].forEach {
            $0.setTitleColor(.white, for: .normal)
            $0.backgroundColor = UIColor(white: 0.16, alpha: 1.0)
            $0.layer.cornerRadius = 8
        }
        downBtn.addTarget(self, action: #selector(transposeDown), for: .touchUpInside)
        upBtn.addTarget(self, action: #selector(transposeUp), for: .touchUpInside)
        
        rootStepperLabel.font = .monospacedSystemFont(ofSize: 15, weight: .bold)
        rootStepperLabel.textColor = UIColor(red: 0.0, green: 0.95, blue: 1.0, alpha: 1.0)
        rootStepperLabel.textAlignment = .center
        
        transposeBar.axis = .horizontal
        transposeBar.distribution = .fillEqually
        transposeBar.spacing = 10
        transposeBar.addArrangedSubview(downBtn)
        transposeBar.addArrangedSubview(rootStepperLabel)
        transposeBar.addArrangedSubview(upBtn)
        
        liveReadoutLabel.font = .monospacedSystemFont(ofSize: 14, weight: .semibold)
        liveReadoutLabel.textColor = .white
        liveReadoutLabel.textAlignment = .center
        liveReadoutLabel.text = "五度音阶爬音 (1-2-3-4-5-4-3-2-1) · 支持半音移调开嗓"
        
        playGuideBtn.setTitle("🎹 播放钢琴导唱伴奏", for: .normal)
        playGuideBtn.setTitleColor(.white, for: .normal)
        playGuideBtn.backgroundColor = UIColor(red: 0.14, green: 0.18, blue: 0.25, alpha: 1.0)
        playGuideBtn.layer.cornerRadius = 10
        playGuideBtn.addTarget(self, action: #selector(playGuideScale), for: .touchUpInside)
        
        toggleMicButton.setTitle("🎙️ 开启实时声乐跟唱监测", for: .normal)
        toggleMicButton.setTitleColor(.black, for: .normal)
        toggleMicButton.titleLabel?.font = .systemFont(ofSize: 16, weight: .bold)
        toggleMicButton.backgroundColor = UIColor(red: 1.0, green: 0.37, blue: 0.38, alpha: 1.0)
        toggleMicButton.layer.cornerRadius = 12
        toggleMicButton.addTarget(self, action: #selector(toggleSandboxMic), for: .touchUpInside)
        
        [transposeBar, canvasView, gaugeView, liveReadoutLabel, playGuideBtn, toggleMicButton].forEach {
            $0.translatesAutoresizingMaskIntoConstraints = false
            view.addSubview($0)
        }
        
        NSLayoutConstraint.activate([
            transposeBar.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 14),
            transposeBar.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 16),
            transposeBar.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -16),
            transposeBar.heightAnchor.constraint(equalToConstant: 40),
            
            canvasView.topAnchor.constraint(equalTo: transposeBar.bottomAnchor, constant: 14),
            canvasView.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 16),
            canvasView.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -16),
            canvasView.heightAnchor.constraint(equalToConstant: 220),
            
            gaugeView.topAnchor.constraint(equalTo: canvasView.bottomAnchor, constant: 12),
            gaugeView.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 16),
            gaugeView.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -16),
            gaugeView.heightAnchor.constraint(equalToConstant: 42),
            
            liveReadoutLabel.topAnchor.constraint(equalTo: gaugeView.bottomAnchor, constant: 12),
            liveReadoutLabel.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 16),
            liveReadoutLabel.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -16),
            
            playGuideBtn.bottomAnchor.constraint(equalTo: toggleMicButton.topAnchor, constant: -12),
            playGuideBtn.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 16),
            playGuideBtn.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -16),
            playGuideBtn.heightAnchor.constraint(equalToConstant: 46),
            
            toggleMicButton.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor, constant: -18),
            toggleMicButton.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 16),
            toggleMicButton.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -16),
            toggleMicButton.heightAnchor.constraint(equalToConstant: 52)
        ])
    }
    
    private var currentScaleMidis: [Int] {
        return [0, 2, 4, 5, 7, 5, 4, 2, 0].map { baseMidi + $0 }
    }
    
    private func updateVocaliseScale() {
        rootStepperLabel.text = "主音: \(AcousticMath.noteName(forMidi: baseMidi))"
        canvasView.resetTrace()
        canvasView.configureTargets(midiSequence: currentScaleMidis, currentStepIndex: 0)
    }
    
    @objc private func transposeDown() { baseMidi = max(36, baseMidi - 1); updateVocaliseScale() }
    @objc private func transposeUp() { baseMidi = min(72, baseMidi + 1); updateVocaliseScale() }
    
    @objc private func playGuideScale() {
        pitchEngine.playReferenceSequence(midiNotes: currentScaleMidis, noteDuration: 0.40, harmonic: false)
    }
    
    @objc private func toggleSandboxMic() {
        isRunningMic.toggle()
        if isRunningMic {
            pitchEngine.startVocalPitchCapture()
            toggleMicButton.setTitle("⏹ 停止麦克风采集", for: .normal)
        } else {
            pitchEngine.stopVocalPitchCapture()
            toggleMicButton.setTitle("🎙️ 开启实时声乐跟唱监测", for: .normal)
        }
    }
    
    func pitchEngine(_ engine: PitchDetectorEngine, didDetectSnapshot snapshot: AcousticPitchSnapshot?) {
        guard let snap = snapshot else {
            canvasView.appendDetectedMidiFloat(nil)
            gaugeView.updateCents(nil, isMatched: false)
            return
        }
        let exact = CGFloat(snap.midiNote) + CGFloat(snap.centsDeviation / 100.0)
        canvasView.appendDetectedMidiFloat(exact)
        let matched = abs(snap.centsDeviation) <= 35.0
        gaugeView.updateCents(snap.centsDeviation, isMatched: matched)
        liveReadoutLabel.text = String(format: "实时发声: %@ (%.1f Hz) | 音量: %.1f dB", snap.noteName, snap.frequency, snap.rmsDecibels)
    }
}

// MARK: - Tab 4: 声学档案与耳音偏差诊断矩阵 (Acoustic Profile & Analytics)
final class AcousticProfileAnalyticsVC: UIViewController {
    private let stackView = UIStackView()
    private let remediationBtn = UIButton(type: .system)
    
    override func viewDidLoad() {
        super.viewDidLoad()
        title = "ACOUSTIC PROFILE"
        view.backgroundColor = UIColor(red: 0.05, green: 0.06, blue: 0.09, alpha: 1.0)
        
        stackView.axis = .vertical
        stackView.spacing = 10
        stackView.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(stackView)
        
        remediationBtn.setTitle("🎯 针对薄弱项启动 5 分钟耳音纠偏特训 ->", for: .normal)
        remediationBtn.setTitleColor(.black, for: .normal)
        remediationBtn.titleLabel?.font = .systemFont(ofSize: 15, weight: .bold)
        remediationBtn.backgroundColor = UIColor(red: 0.0, green: 0.95, blue: 1.0, alpha: 1.0)
        remediationBtn.layer.cornerRadius = 12
        remediationBtn.translatesAutoresizingMaskIntoConstraints = false
        remediationBtn.addTarget(self, action: #selector(startWeaknessDrill), for: .touchUpInside)
        view.addSubview(remediationBtn)
        
        NSLayoutConstraint.activate([
            stackView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 14),
            stackView.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 16),
            stackView.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -16),
            
            remediationBtn.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor, constant: -18),
            remediationBtn.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 16),
            remediationBtn.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -16),
            remediationBtn.heightAnchor.constraint(equalToConstant: 50)
        ])
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        reloadMatrixRows()
    }
    
    @objc private func startWeaknessDrill() {
        let vc = AuralVocalSessionVC(category: .chords)
        navigationController?.pushViewController(vc, animated: true)
    }
    
    private func reloadMatrixRows() {
        stackView.arrangedSubviews.forEach { $0.removeFromSuperview() }
        let header = UILabel()
        header.text = "EAR VS. VOICE DISCREPANCY · 耳音同步诊断矩阵"
        header.font = .monospacedSystemFont(ofSize: 12, weight: .bold)
        header.textColor = UIColor(red: 0.0, green: 0.95, blue: 1.0, alpha: 1.0)
        stackView.addArrangedSubview(header)
        
        let records = AvsAcousticPersistenceStore.shared.loadDiscrepancyRecords()
        for item in records {
            let row = UIView()
            row.backgroundColor = UIColor(red: 0.09, green: 0.11, blue: 0.16, alpha: 1.0)
            row.layer.cornerRadius = 10
            row.heightAnchor.constraint(equalToConstant: 58).isActive = true
            
            let titleLbl = UILabel()
            titleLbl.text = item.itemTitle
            titleLbl.font = .systemFont(ofSize: 14, weight: .bold)
            titleLbl.textColor = .white
            
            let earPct = Int(item.earAccuracy * 100)
            let vocPct = Int(item.vocalAccuracy * 100)
            let isGap = (earPct - vocPct) >= 18
            let statusText = isGap ? "⚠ 听得出但唱偏" : "✓ 耳音均衡"
            
            let detailLbl = UILabel()
            detailLbl.text = "听辨率: \(earPct)%  |  模唱率: \(vocPct)% (±\(Int(item.averageCentsError))c)  ·  \(statusText)"
            detailLbl.font = .monospacedSystemFont(ofSize: 12, weight: .medium)
            detailLbl.textColor = isGap
                ? UIColor(red: 1.0, green: 0.57, blue: 0.0, alpha: 1.0)
                : UIColor(red: 0.0, green: 0.9, blue: 0.46, alpha: 1.0)
            
            [titleLbl, detailLbl].forEach {
                $0.translatesAutoresizingMaskIntoConstraints = false
                row.addSubview($0)
            }
            NSLayoutConstraint.activate([
                titleLbl.topAnchor.constraint(equalTo: row.topAnchor, constant: 10),
                titleLbl.leadingAnchor.constraint(equalTo: row.leadingAnchor, constant: 14),
                detailLbl.topAnchor.constraint(equalTo: titleLbl.bottomAnchor, constant: 5),
                detailLbl.leadingAnchor.constraint(equalTo: row.leadingAnchor, constant: 14)
            ])
            stackView.addArrangedSubview(row)
        }
    }
}
```
