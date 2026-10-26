import UIKit
import AVFoundation

// MARK: - 24-Segment Horizontal LED dB Meter
public final class AvsDbMeterView: UIView {
    
    private let segmentCount = 24
    private var segmentViews: [UIView] = []
    private let thresholdMarker = UIView()
    private let thresholdLabel = UILabel()
    private let stackView = UIStackView()
    
    public override init(frame: CGRect) {
        super.init(frame: frame)
        setupView()
    }
    
    public required init?(coder: NSCoder) {
        fatalError("Programmatic UI Only")
    }
    
    private func setupView() {
        stackView.axis = .horizontal
        stackView.distribution = .equalSpacing
        stackView.alignment = .center
        stackView.spacing = 3.0
        stackView.translatesAutoresizingMaskIntoConstraints = false
        addSubview(stackView)
        
        for i in 0..<segmentCount {
            let seg = UIView()
            seg.translatesAutoresizingMaskIntoConstraints = false
            seg.layer.cornerRadius = 2.0
            
            // -60 dB to 0 dB: 8th segment represents -40 dB, 16th represents -20 dB
            if i < 8 {
                seg.backgroundColor = AvsTheme.pitchLockedEmerald
            } else if i < 16 {
                seg.backgroundColor = AvsTheme.amberWarning
            } else {
                seg.backgroundColor = AvsTheme.vocalCoral
            }
            seg.alpha = 0.15
            
            NSLayoutConstraint.activate([
                seg.widthAnchor.constraint(equalToConstant: 6.0),
                seg.heightAnchor.constraint(equalToConstant: 20.0)
            ])
            stackView.addArrangedSubview(seg)
            segmentViews.append(seg)
        }
        
        thresholdMarker.translatesAutoresizingMaskIntoConstraints = false
        thresholdMarker.backgroundColor = AvsTheme.auralCyan
        thresholdMarker.layer.cornerRadius = 1.0
        addSubview(thresholdMarker)
        
        thresholdLabel.translatesAutoresizingMaskIntoConstraints = false
        thresholdLabel.font = UIFont.monospacedSystemFont(ofSize: 9, weight: .bold)
        thresholdLabel.textColor = AvsTheme.textMuted
        thresholdLabel.text = "-40 dB THRESHOLD"
        thresholdLabel.textAlignment = .center
        addSubview(thresholdLabel)
        
        let targetSegment = segmentViews[7]
        NSLayoutConstraint.activate([
            stackView.topAnchor.constraint(equalTo: topAnchor, constant: 18),
            stackView.centerXAnchor.constraint(equalTo: centerXAnchor),
            stackView.bottomAnchor.constraint(equalTo: bottomAnchor, constant: -6),
            
            thresholdMarker.bottomAnchor.constraint(equalTo: targetSegment.topAnchor, constant: -3),
            thresholdMarker.centerXAnchor.constraint(equalTo: targetSegment.centerXAnchor),
            thresholdMarker.widthAnchor.constraint(equalToConstant: 2.0),
            thresholdMarker.heightAnchor.constraint(equalToConstant: 8.0),
            
            thresholdLabel.bottomAnchor.constraint(equalTo: thresholdMarker.topAnchor, constant: -2),
            thresholdLabel.centerXAnchor.constraint(equalTo: targetSegment.centerXAnchor)
        ])
    }
    
    public func updateDecibels(_ db: Float) {
        // -60 dB to 0 dB mapping
        let normalized = max(0.0, min(1.0, (db - (-60.0)) / 60.0))
        let activeCount = Int(round(normalized * Float(segmentCount)))
        
        for (idx, seg) in segmentViews.enumerated() {
            seg.alpha = idx < activeCount ? 1.0 : 0.15
        }
    }
}

// MARK: - Circular / Arc Pitch Lock Gauge View
public final class AvsCircularPitchGaugeView: UIView {
    
    public let trackLayer = CAShapeLayer()
    public let progressLayer = CAShapeLayer()
    
    public let liveNoteLabel = UILabel()
    public let liveFreqLabel = UILabel()
    public let holdStatusLabel = UILabel()
    
    public override init(frame: CGRect) {
        super.init(frame: frame)
        setupLayers()
        setupLabels()
    }
    
    public required init?(coder: NSCoder) {
        fatalError("Programmatic UI Only")
    }
    
    private func setupLayers() {
        trackLayer.fillColor = UIColor.clear.cgColor
        trackLayer.strokeColor = AvsTheme.bezelBorderStroke.cgColor
        trackLayer.lineWidth = 6.0
        layer.addSublayer(trackLayer)
        
        progressLayer.fillColor = UIColor.clear.cgColor
        progressLayer.strokeColor = AvsTheme.pitchLockedEmerald.cgColor
        progressLayer.lineWidth = 6.0
        progressLayer.lineCap = .round
        progressLayer.strokeStart = 0.0
        progressLayer.strokeEnd = 0.0
        layer.addSublayer(progressLayer)
    }
    
    private func setupLabels() {
        [liveNoteLabel, liveFreqLabel, holdStatusLabel].forEach {
            $0.translatesAutoresizingMaskIntoConstraints = false
            addSubview($0)
        }
        
        liveNoteLabel.font = AvsTheme.heroPitchFont
        liveNoteLabel.textColor = AvsTheme.textPrimary
        liveNoteLabel.textAlignment = .center
        liveNoteLabel.adjustsFontSizeToFitWidth = true
        liveNoteLabel.minimumScaleFactor = 0.6
        
        liveFreqLabel.font = AvsTheme.telemetryMonoFont
        liveFreqLabel.textColor = AvsTheme.textSecondary
        liveFreqLabel.textAlignment = .center
        liveFreqLabel.numberOfLines = 2
        
        holdStatusLabel.font = UIFont.monospacedSystemFont(ofSize: 11, weight: .bold)
        holdStatusLabel.textColor = AvsTheme.auralCyan
        holdStatusLabel.textAlignment = .center
        
        NSLayoutConstraint.activate([
            liveNoteLabel.centerXAnchor.constraint(equalTo: centerXAnchor),
            liveNoteLabel.centerYAnchor.constraint(equalTo: centerYAnchor, constant: -14),
            liveNoteLabel.leadingAnchor.constraint(greaterThanOrEqualTo: leadingAnchor, constant: 16),
            liveNoteLabel.trailingAnchor.constraint(lessThanOrEqualTo: trailingAnchor, constant: -16),
            
            liveFreqLabel.topAnchor.constraint(equalTo: liveNoteLabel.bottomAnchor, constant: 4),
            liveFreqLabel.centerXAnchor.constraint(equalTo: centerXAnchor),
            liveFreqLabel.leadingAnchor.constraint(equalTo: leadingAnchor, constant: 12),
            liveFreqLabel.trailingAnchor.constraint(equalTo: trailingAnchor, constant: -12),
            
            holdStatusLabel.topAnchor.constraint(equalTo: liveFreqLabel.bottomAnchor, constant: 6),
            holdStatusLabel.centerXAnchor.constraint(equalTo: centerXAnchor)
        ])
    }
    
    public override func layoutSubviews() {
        super.layoutSubviews()
        guard bounds.width > 20, bounds.height > 20 else { return }
        
        let center = CGPoint(x: bounds.midX, y: bounds.midY)
        let radius = max(10, min(bounds.width, bounds.height) / 2.0 - 8.0)
        let path = UIBezierPath(
            arcCenter: center,
            radius: radius,
            startAngle: -CGFloat.pi / 2.0,
            endAngle: 1.5 * CGFloat.pi,
            clockwise: true
        )
        trackLayer.path = path.cgPath
        progressLayer.path = path.cgPath
    }
    
    public func updateProgress(_ progress: CGFloat, isLocked: Bool = false) {
        progressLayer.strokeEnd = max(0.0, min(1.0, progress))
        progressLayer.strokeColor = isLocked ? AvsTheme.pitchLockedEmerald.cgColor : AvsTheme.auralCyan.cgColor
    }
}

// MARK: - Vocal Range 3-Step Onboarding Controller
public final class VocalRangeOnboardingVC: UIViewController, PitchDetectorEngineDelegate {
    
    public enum CalibrationStep: Int, CaseIterable {
        case ambientCheck
        case captureLowestPitch
        case captureHighestPitch
        case completedSummary
    }
    
    // MARK: - State Properties
    public private(set) var currentStep: CalibrationStep = .ambientCheck
    public private(set) var capturedLowMidi: Int = 48
    public private(set) var capturedHighMidi: Int = 67
    public private(set) var holdStabilityCounter: Int = 0
    public private(set) var candidateMidi: Int?
    
    public var ambientMeasurementDuration: TimeInterval = 2.0
    public private(set) var isAmbientMeasurementComplete: Bool = false
    private var ambientTimer: Timer?
    
    public var onCalibrationFinished: ((UserAcousticProfile) -> Void)?
    public var onHapticFeedbackTriggered: (() -> Void)?
    
    private let pitchEngine: PitchDetectorEngine
    private let persistenceStore: AvsAcousticPersistenceStore
    
    // MARK: - UI Components
    public let stepBadgeView = AvsLedBadgeView(title: "STEP 01 / 03 · AMBIENT CHECK", ledColor: AvsTheme.auralCyan)
    public let skipButton = UIButton(type: .system)
    public let titleLabel = UILabel()
    public let instructionLabel = UILabel()
    
    public let centerWellView = AvsRackPanelView()
    public let dbMeterView = AvsDbMeterView()
    public let circularGaugeView = AvsCircularPitchGaugeView()
    
    public var liveNoteDisplayLabel: UILabel { circularGaugeView.liveNoteLabel }
    public var liveFreqSubLabel: UILabel { circularGaugeView.liveFreqLabel }
    public var holdStatusLabel: UILabel { circularGaugeView.holdStatusLabel }
    
    public let progressHoldBar = UIProgressView(progressViewStyle: .default)
    public let referenceToneButton = UIButton(type: .system)
    public let primaryActionButton = UIButton(type: .system)
    
    // MARK: - Initializer
    public init(
        pitchEngine: PitchDetectorEngine = PitchDetectorEngine(),
        persistenceStore: AvsAcousticPersistenceStore = .shared
    ) {
        self.pitchEngine = pitchEngine
        self.persistenceStore = persistenceStore
        super.init(nibName: nil, bundle: nil)
    }
    
    public required init?(coder: NSCoder) {
        fatalError("Programmatic UI Only")
    }
    
    // MARK: - Lifecycle
    public override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = AvsTheme.studioVoidBg
        pitchEngine.delegate = self
        setupLayoutHierarchy()
        transitionToStep(.ambientCheck)
    }
    
    public override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        ambientTimer?.invalidate()
        ambientTimer = nil
        pitchEngine.stopVocalPitchCapture()
    }
    
    // MARK: - Layout Hierarchy Setup
    private func setupLayoutHierarchy() {
        [stepBadgeView, skipButton, titleLabel, instructionLabel,
         centerWellView, progressHoldBar, referenceToneButton, primaryActionButton].forEach {
            $0.translatesAutoresizingMaskIntoConstraints = false
            view.addSubview($0)
        }
        
        // Skip Pill Button
        skipButton.setTitle("Skip (Use Default)", for: .normal)
        skipButton.setTitleColor(AvsTheme.auralCyan, for: .normal)
        skipButton.titleLabel?.font = UIFont.systemFont(ofSize: 13, weight: .bold)
        skipButton.backgroundColor = AvsTheme.rackElevatedControl
        skipButton.layer.cornerRadius = 14
        skipButton.layer.borderWidth = 1.2
        skipButton.layer.borderColor = AvsTheme.auralCyan.withAlphaComponent(0.6).cgColor
        skipButton.contentEdgeInsets = UIEdgeInsets(top: 4, left: 12, bottom: 4, right: 12)
        skipButton.addTarget(self, action: #selector(handleSkipOnboarding), for: .touchUpInside)
        
        // Title & Instruction
        titleLabel.font = AvsTheme.screenHeaderFont
        titleLabel.textColor = AvsTheme.textPrimary
        titleLabel.numberOfLines = 0
        
        instructionLabel.font = UIFont.systemFont(ofSize: 14, weight: .regular)
        instructionLabel.textColor = AvsTheme.textSecondary
        instructionLabel.numberOfLines = 0
        
        // Center Visualizer Well
        centerWellView.showsCornerScrews = true
        [dbMeterView, circularGaugeView].forEach {
            $0.translatesAutoresizingMaskIntoConstraints = false
            centerWellView.addSubview($0)
        }
        
        // Stability Progress Bar
        progressHoldBar.progressTintColor = AvsTheme.pitchLockedEmerald
        progressHoldBar.trackTintColor = AvsTheme.rackElevatedControl
        progressHoldBar.layer.cornerRadius = 3
        progressHoldBar.clipsToBounds = true
        
        // Action Buttons
        referenceToneButton.setTitle("🔊 Play Reference Tone (C3)", for: .normal)
        referenceToneButton.setTitleColor(AvsTheme.auralCyan, for: .normal)
        referenceToneButton.titleLabel?.font = UIFont.systemFont(ofSize: 15, weight: .bold)
        referenceToneButton.backgroundColor = AvsTheme.rackElevatedControl
        referenceToneButton.layer.cornerRadius = 10
        referenceToneButton.layer.borderWidth = 1.0
        referenceToneButton.layer.borderColor = AvsTheme.bezelBorderStroke.cgColor
        referenceToneButton.addTarget(self, action: #selector(handlePlayReferenceTone), for: .touchUpInside)
        
        primaryActionButton.setTitleColor(.black, for: .normal)
        primaryActionButton.titleLabel?.font = UIFont.systemFont(ofSize: 17, weight: .bold)
        primaryActionButton.backgroundColor = AvsTheme.auralCyan
        primaryActionButton.layer.cornerRadius = 12
        primaryActionButton.addTarget(self, action: #selector(handlePrimaryButtonTap), for: .touchUpInside)
        
        NSLayoutConstraint.activate([
            // Top Bar
            stepBadgeView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 16),
            stepBadgeView.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 20),
            
            skipButton.centerYAnchor.constraint(equalTo: stepBadgeView.centerYAnchor),
            skipButton.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -20),
            skipButton.heightAnchor.constraint(equalToConstant: 28),
            
            // Header
            titleLabel.topAnchor.constraint(equalTo: stepBadgeView.bottomAnchor, constant: 16),
            titleLabel.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 20),
            titleLabel.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -20),
            
            instructionLabel.topAnchor.constraint(equalTo: titleLabel.bottomAnchor, constant: 8),
            instructionLabel.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 20),
            instructionLabel.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -20),
            
            // Center Well
            centerWellView.topAnchor.constraint(equalTo: instructionLabel.bottomAnchor, constant: 20),
            centerWellView.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 20),
            centerWellView.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -20),
            centerWellView.heightAnchor.constraint(equalToConstant: 250),
            
            // Elements inside Center Well
            dbMeterView.topAnchor.constraint(equalTo: centerWellView.topAnchor, constant: 16),
            dbMeterView.centerXAnchor.constraint(equalTo: centerWellView.centerXAnchor),
            dbMeterView.leadingAnchor.constraint(greaterThanOrEqualTo: centerWellView.leadingAnchor, constant: 16),
            dbMeterView.trailingAnchor.constraint(lessThanOrEqualTo: centerWellView.trailingAnchor, constant: -16),
            
            circularGaugeView.centerXAnchor.constraint(equalTo: centerWellView.centerXAnchor),
            circularGaugeView.centerYAnchor.constraint(equalTo: centerWellView.centerYAnchor, constant: 8),
            circularGaugeView.widthAnchor.constraint(equalToConstant: 210),
            circularGaugeView.heightAnchor.constraint(equalToConstant: 210),
            
            // Progress Bar
            progressHoldBar.topAnchor.constraint(equalTo: centerWellView.bottomAnchor, constant: 16),
            progressHoldBar.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 36),
            progressHoldBar.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -36),
            progressHoldBar.heightAnchor.constraint(equalToConstant: 6),
            
            // Bottom Action Stack
            referenceToneButton.bottomAnchor.constraint(equalTo: primaryActionButton.topAnchor, constant: -12),
            referenceToneButton.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 20),
            referenceToneButton.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -20),
            referenceToneButton.heightAnchor.constraint(equalToConstant: 46),
            
            primaryActionButton.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor, constant: -20),
            primaryActionButton.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 20),
            primaryActionButton.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -20),
            primaryActionButton.heightAnchor.constraint(equalToConstant: 54)
        ])
    }
    
    // MARK: - State Machine Transitions
    public func transitionToStep(_ step: CalibrationStep) {
        currentStep = step
        holdStabilityCounter = 0
        candidateMidi = nil
        progressHoldBar.progress = 0.0
        circularGaugeView.updateProgress(0.0)
        
        switch step {
        case .ambientCheck:
            stepBadgeView.update(title: "STEP 01 / 03 · AMBIENT CHECK", ledColor: AvsTheme.auralCyan)
            titleLabel.text = "Room Noise & Mic Check"
            instructionLabel.text = "Please remain quiet for 2 seconds. We will calibrate your comfortable vocal range so every ear & singing drill fits your voice."
            liveNoteDisplayLabel.text = "-48 dB"
            holdStatusLabel.text = "CALIBRATING ROOM NOISE"
            holdStatusLabel.isHidden = true
            
            dbMeterView.isHidden = false
            dbMeterView.updateDecibels(-48.0)
            circularGaugeView.trackLayer.isHidden = true
            circularGaugeView.progressLayer.isHidden = true
            progressHoldBar.isHidden = true
            
            referenceToneButton.isHidden = true
            skipButton.isHidden = false
            primaryActionButton.setTitle("Environment Ready ->", for: .normal)
            
            isAmbientMeasurementComplete = false
            primaryActionButton.isEnabled = false
            primaryActionButton.alpha = 0.5
            liveFreqSubLabel.text = "Measuring Noise Floor (2s)..."
            
            ambientTimer?.invalidate()
            if ambientMeasurementDuration <= 0.0 {
                completeAmbientMeasurement()
            } else {
                ambientTimer = Timer.scheduledTimer(withTimeInterval: ambientMeasurementDuration, repeats: false) { [weak self] _ in
                    self?.completeAmbientMeasurement()
                }
            }
            pitchEngine.startVocalPitchCapture()
            
        case .captureLowestPitch:
            ambientTimer?.invalidate()
            ambientTimer = nil
            primaryActionButton.isEnabled = true
            primaryActionButton.alpha = 1.0
            stepBadgeView.update(title: "STEP 02 / 03 · LOWEST PITCH", ledColor: AvsTheme.auralCyan)
            titleLabel.text = "Calibrate Lowest Comfort Pitch"
            instructionLabel.text = "Sing a relaxed, natural low \"Ah—\" (Chest Voice). Hold the note steady for 1.5 seconds to auto-lock."
            liveNoteDisplayLabel.text = "--"
            liveFreqSubLabel.text = "Listening for vocal input..."
            holdStatusLabel.text = "HOLD STEADY FOR 1.5s (0%)"
            holdStatusLabel.isHidden = false
            
            dbMeterView.isHidden = true
            circularGaugeView.trackLayer.isHidden = false
            circularGaugeView.progressLayer.isHidden = false
            progressHoldBar.isHidden = false
            
            referenceToneButton.isHidden = false
            skipButton.isHidden = false
            primaryActionButton.setTitle("Lock Lowest Pitch Manually ->", for: .normal)
            pitchEngine.startVocalPitchCapture()
            
        case .captureHighestPitch:
            stepBadgeView.update(title: "STEP 03 / 03 · HIGHEST PITCH", ledColor: AvsTheme.auralCyan)
            titleLabel.text = "Calibrate Highest Comfort Pitch"
            instructionLabel.text = "Without straining, sing a comfortable high \"Ah—\" (Mix/Head Voice) and hold steady to set your upper drill boundary."
            liveNoteDisplayLabel.text = "--"
            liveFreqSubLabel.text = "Sing a comfortable high note..."
            holdStatusLabel.text = "HOLD STEADY FOR 1.5s (0%)"
            holdStatusLabel.isHidden = false
            
            dbMeterView.isHidden = true
            circularGaugeView.trackLayer.isHidden = false
            circularGaugeView.progressLayer.isHidden = false
            progressHoldBar.isHidden = false
            
            referenceToneButton.isHidden = true
            skipButton.isHidden = false
            primaryActionButton.setTitle("Complete Vocal Modeling ->", for: .normal)
            pitchEngine.startVocalPitchCapture()
            
        case .completedSummary:
            pitchEngine.stopVocalPitchCapture()
            stepBadgeView.update(title: "CALIBRATION COMPLETE", ledColor: AvsTheme.pitchLockedEmerald)
            
            let lowMidi = min(capturedLowMidi, capturedHighMidi - 12)
            let highMidi = max(capturedHighMidi, lowMidi + 12)
            capturedLowMidi = lowMidi
            capturedHighMidi = highMidi
            
            let lowName = AcousticMath.noteName(forMidi: lowMidi)
            let highName = AcousticMath.noteName(forMidi: highMidi)
            let classify = AcousticMath.vocalClassification(lowMidi: lowMidi, highMidi: highMidi)
            let span = highMidi - lowMidi
            
            titleLabel.text = "Personal Acoustic Profile Ready"
            instructionLabel.text = "Vocal Profile: \(classify)\nAll 4 modules (Intervals, Chords, Melody, Notes) are now anchored to \(lowName) — \(highName) (\(span) semitones)."
            liveNoteDisplayLabel.text = "\(lowName)–\(highName)"
            liveFreqSubLabel.text = "✓ Adaptive Range Protection Active"
            holdStatusLabel.text = "100% CALIBRATED"
            holdStatusLabel.isHidden = false
            
            dbMeterView.isHidden = true
            circularGaugeView.trackLayer.isHidden = false
            circularGaugeView.progressLayer.isHidden = false
            circularGaugeView.updateProgress(1.0, isLocked: true)
            progressHoldBar.isHidden = false
            progressHoldBar.setProgress(1.0, animated: false)
            
            referenceToneButton.isHidden = true
            skipButton.isHidden = true
            primaryActionButton.setTitle("Enter AuralVocal Studio", for: .normal)
            
            let profile = UserAcousticProfile(
                lowestMidi: lowMidi,
                highestMidi: highMidi,
                vocalClassifyName: classify
            )
            persistenceStore.currentProfile = profile
        }
    }
    
    // MARK: - Ambient Noise Update
    public func completeAmbientMeasurement() {
        ambientTimer?.invalidate()
        ambientTimer = nil
        isAmbientMeasurementComplete = true
        primaryActionButton.isEnabled = true
        primaryActionButton.alpha = 1.0
        liveFreqSubLabel.text = "Noise Floor Optimal ✓"
    }
    
    public func updateAmbientNoise(db: Float) {
        guard currentStep == .ambientCheck else { return }
        dbMeterView.updateDecibels(db)
        liveNoteDisplayLabel.text = String(format: "%.1f dB", db)
        
        if isAmbientMeasurementComplete {
            if db <= -40.0 {
                liveFreqSubLabel.text = String(format: "%.1f dB · STUDIO QUIET ✓", db)
            } else {
                liveFreqSubLabel.text = String(format: "⚠️ Noise Floor High (%.1f dB) · Headphones Advised", db)
            }
        }
    }
    
    // MARK: - Action Handlers
    @objc public func handleSkipOnboarding() {
        pitchEngine.stopVocalPitchCapture()
        let defaultProfile = UserAcousticProfile.default
        persistenceStore.currentProfile = defaultProfile
        onCalibrationFinished?(defaultProfile)
    }
    
    @objc public func handlePlayReferenceTone() {
        // C3 is MIDI note 48
        pitchEngine.playReferenceSequence(midiNotes: [48], noteDuration: 0.9)
    }
    
    @objc public func handlePrimaryButtonTap() {
        switch currentStep {
        case .ambientCheck:
            guard isAmbientMeasurementComplete else { return }
            transitionToStep(.captureLowestPitch)
            
        case .captureLowestPitch:
            if let candidate = candidateMidi {
                capturedLowMidi = candidate
            }
            transitionToStep(.captureHighestPitch)
            
        case .captureHighestPitch:
            if let candidate = candidateMidi {
                capturedHighMidi = max(capturedLowMidi + 12, candidate)
            }
            transitionToStep(.completedSummary)
            
        case .completedSummary:
            let lowMidi = min(capturedLowMidi, capturedHighMidi - 12)
            let highMidi = max(capturedHighMidi, lowMidi + 12)
            let classify = AcousticMath.vocalClassification(lowMidi: lowMidi, highMidi: highMidi)
            let profile = UserAcousticProfile(
                lowestMidi: lowMidi,
                highestMidi: highMidi,
                vocalClassifyName: classify
            )
            persistenceStore.currentProfile = profile
            onCalibrationFinished?(profile)
        }
    }
    
    private func triggerSuccessHaptics() {
        let generator = UINotificationFeedbackGenerator()
        generator.prepare()
        generator.notificationOccurred(.success)
        onHapticFeedbackTriggered?()
    }
    
    // MARK: - PitchDetectorEngineDelegate
    public func pitchEngine(_ engine: PitchDetectorEngine, didUpdateInputDb db: Float) {
        if currentStep == .ambientCheck {
            updateAmbientNoise(db: db)
        }
    }
    
    public func pitchEngine(_ engine: PitchDetectorEngine, didDetectSnapshot snapshot: AcousticPitchSnapshot?) {
        guard currentStep == .captureLowestPitch || currentStep == .captureHighestPitch else { return }
        
        guard let snap = snapshot else {
            holdStabilityCounter = 0
            progressHoldBar.setProgress(0.0, animated: false)
            circularGaugeView.updateProgress(0.0)
            holdStatusLabel.text = "HOLD STEADY FOR 1.5s (0%)"
            if currentStep == .captureLowestPitch {
                liveFreqSubLabel.text = "Listening for vocal input..."
            } else {
                liveFreqSubLabel.text = "Sing a comfortable high note..."
            }
            return
        }
        
        liveNoteDisplayLabel.text = snap.noteName
        let centsSign = snap.centsDeviation >= 0 ? "+" : ""
        let formattedCents = "\(centsSign)\(Int(round(snap.centsDeviation))) cents"
        liveFreqSubLabel.text = String(format: "%.1f Hz  |  %@  |  %.0f dB", snap.frequency, formattedCents, snap.rmsDecibels)
        
        if candidateMidi == snap.midiNote {
            holdStabilityCounter += 1
        } else {
            candidateMidi = snap.midiNote
            holdStabilityCounter = 1
        }
        
        let progress = min(1.0, Float(holdStabilityCounter) / 22.0)
        progressHoldBar.setProgress(progress, animated: true)
        circularGaugeView.updateProgress(CGFloat(progress))
        let percent = Int(round(progress * 100))
        holdStatusLabel.text = "HOLD STEADY FOR 1.5s (\(percent)%)"
        
        if holdStabilityCounter >= 22 {
            triggerSuccessHaptics()
            holdStatusLabel.text = "LOCKED ✓"
            circularGaugeView.updateProgress(1.0, isLocked: true)
            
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
