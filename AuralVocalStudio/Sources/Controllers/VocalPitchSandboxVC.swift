import UIKit

/// Tab 3: Vocal Gym & Pitch Sandbox
public class VocalPitchSandboxVC: UIViewController, PitchDetectorEngineDelegate {
    
    public let persistenceStore: AvsAcousticPersistenceStore
    public let pitchEngine: PitchDetectorEngine
    
    public var baseMidi: Int = 48 // Default C3
    public private(set) var isRunningMic = false
    
    // MARK: - UI Components
    public let patternRackView = AvsObsidianCardView()
    public var patternCardView: AvsObsidianCardView { patternRackView }
    public let patternSegment = UISegmentedControl(items: ["5-Tone Scale", "Octave Arpeggio", "Sustain Hold"])
    public let transposeDownButton = AvsTactilePadButton(style: .standardTactile)
    public let transposeUpButton = AvsTactilePadButton(style: .standardTactile)
    public let keyCenterLabel = UILabel()
    
    public let canvasView = RealTimePitchCanvasView()
    public let gaugeView = AvsCentsGaugeBarView()
    public let telemetryReadoutLabel = UILabel()
    
    public let playGuideButton = AvsTactilePadButton(style: .standardTactile)
    public let toggleMicButton = AvsTactilePadButton(style: .primaryWorkout)
    
    // MARK: - 0.6s Pitch Lock Invariant State
    public var currentTimeProvider: () -> TimeInterval = { CACurrentMediaTime() }
    public var pitchLockThresholdSeconds: TimeInterval = 0.6
    public private(set) var safeZoneHoldStartTime: TimeInterval?
    public private(set) var isPitchLocked: Bool = false
    
    // MARK: - Pattern Offsets
    public var activePatternOffsets: [Int] {
        switch patternSegment.selectedSegmentIndex {
        case 0: return [0, 2, 4, 5, 7, 5, 4, 2, 0] // 5-Tone Scale (1-2-3-4-5-4-3-2-1)
        case 1: return [0, 4, 7, 12, 7, 4, 0]       // Octave Arpeggio (1-3-5-8-5-3-1)
        case 2: return [0, 0, 0, 0]                 // Sustain Hold
        default: return [0, 2, 4, 5, 7, 5, 4, 2, 0]
        }
    }
    
    public var currentPatternMidis: [Int] {
        return activePatternOffsets.map { baseMidi + $0 }
    }
    
    // MARK: - Initializers
    public init(
        pitchEngine: PitchDetectorEngine = PitchDetectorEngine(),
        persistenceStore: AvsAcousticPersistenceStore = .shared
    ) {
        self.pitchEngine = pitchEngine
        self.persistenceStore = persistenceStore
        self.baseMidi = persistenceStore.currentProfile.lowestMidi
        super.init(nibName: nil, bundle: nil)
    }
    
    public required init?(coder: NSCoder) {
        self.pitchEngine = PitchDetectorEngine()
        self.persistenceStore = .shared
        self.baseMidi = persistenceStore.currentProfile.lowestMidi
        super.init(coder: coder)
    }
    
    deinit {
        pitchEngine.stopVocalPitchCapture()
        canvasView.stopDisplayLink()
    }
    
    // MARK: - Lifecycle
    public override func viewDidLoad() {
        super.viewDidLoad()
        title = "Vocal Gym"
        navigationItem.title = "Vocal Gym"
        view.backgroundColor = AvsTheme.obsidianVoid
        pitchEngine.delegate = self
        
        setupUI()
        updatePatternScale()
    }
    
    public override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        updatePatternScale()
    }
    
    public override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        if isRunningMic {
            pitchEngine.stopVocalPitchCapture()
            isRunningMic = false
            updateMicButtonAppearance()
        }
        pitchEngine.stopReferencePlayback()
        resetPitchLockHold()
        canvasView.resetTrace()
        gaugeView.updateCents(nil, isMatched: false)
        telemetryReadoutLabel.text = "LIVE F0: -- Hz (--)  |  LEVEL: -- dB  |  STABILITY: --%"
    }
    
    // MARK: - UI Layout Setup
    private func setupUI() {
        setupPatternAndTransposeRack()
        setupCanvasAndGauge()
        setupTelemetryAndActionButtons()
    }
    
    private func setupPatternAndTransposeRack() {
        patternRackView.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(patternRackView)
        
        // Pattern Segment
        patternSegment.selectedSegmentIndex = 0
        patternSegment.selectedSegmentTintColor = AvsTheme.auralPhosphor
        patternSegment.setTitleTextAttributes([
            .foregroundColor: AvsTheme.obsidianVoid,
            .font: AvsTheme.subheadlineFont
        ], for: .selected)
        patternSegment.setTitleTextAttributes([
            .foregroundColor: AvsTheme.textSecondary,
            .font: AvsTheme.subheadlineFont
        ], for: .normal)
        patternSegment.addTarget(self, action: #selector(patternSegmentChanged), for: .valueChanged)
        patternSegment.translatesAutoresizingMaskIntoConstraints = false
        
        // Transpose Controls (50pt height)
        transposeDownButton.configure(title: "◀ Flat (-1)")
        transposeDownButton.addTarget(self, action: #selector(transposeDown), for: .touchUpInside)
        transposeDownButton.translatesAutoresizingMaskIntoConstraints = false
        
        transposeUpButton.configure(title: "Sharp (+1) ▶")
        transposeUpButton.addTarget(self, action: #selector(transposeUp), for: .touchUpInside)
        transposeUpButton.translatesAutoresizingMaskIntoConstraints = false
        
        keyCenterLabel.font = AvsTheme.telemetryMonoFont
        keyCenterLabel.textColor = AvsTheme.auralPhosphor
        keyCenterLabel.textAlignment = .center
        keyCenterLabel.translatesAutoresizingMaskIntoConstraints = false
        
        let transposeBar = UIStackView(arrangedSubviews: [transposeDownButton, keyCenterLabel, transposeUpButton])
        transposeBar.axis = .horizontal
        transposeBar.spacing = 10
        transposeBar.distribution = .fillEqually
        transposeBar.alignment = .center
        transposeBar.translatesAutoresizingMaskIntoConstraints = false
        
        let rackStack = UIStackView(arrangedSubviews: [patternSegment, transposeBar])
        rackStack.axis = .vertical
        rackStack.spacing = 10
        rackStack.distribution = .fill
        rackStack.alignment = .fill
        rackStack.translatesAutoresizingMaskIntoConstraints = false
        patternRackView.contentView.addSubview(rackStack)
        
        NSLayoutConstraint.activate([
            patternRackView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 10),
            patternRackView.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 16),
            patternRackView.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -16),
            patternRackView.heightAnchor.constraint(equalToConstant: 134),
            
            patternSegment.heightAnchor.constraint(equalToConstant: AvsTheme.minTouchTargetHeight),
            transposeDownButton.heightAnchor.constraint(equalToConstant: AvsTheme.minTouchTargetHeight),
            transposeUpButton.heightAnchor.constraint(equalToConstant: AvsTheme.minTouchTargetHeight),
            
            rackStack.topAnchor.constraint(equalTo: patternRackView.contentView.topAnchor, constant: 12),
            rackStack.leadingAnchor.constraint(equalTo: patternRackView.contentView.leadingAnchor, constant: 12),
            rackStack.trailingAnchor.constraint(equalTo: patternRackView.contentView.trailingAnchor, constant: -12),
            rackStack.bottomAnchor.constraint(equalTo: patternRackView.contentView.bottomAnchor, constant: -12)
        ])
    }
    
    private func setupCanvasAndGauge() {
        canvasView.translatesAutoresizingMaskIntoConstraints = false
        gaugeView.translatesAutoresizingMaskIntoConstraints = false
        
        view.addSubview(canvasView)
        view.addSubview(gaugeView)
        
        NSLayoutConstraint.activate([
            canvasView.topAnchor.constraint(equalTo: patternRackView.bottomAnchor, constant: 12),
            canvasView.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 16),
            canvasView.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -16),
            canvasView.heightAnchor.constraint(equalToConstant: 215),
            
            gaugeView.topAnchor.constraint(equalTo: canvasView.bottomAnchor, constant: 10),
            gaugeView.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 16),
            gaugeView.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -16),
            gaugeView.heightAnchor.constraint(equalToConstant: 44)
        ])
    }
    
    private func setupTelemetryAndActionButtons() {
        telemetryReadoutLabel.font = AvsTheme.telemetryMonoFont
        telemetryReadoutLabel.textColor = AvsTheme.textSecondary
        telemetryReadoutLabel.textAlignment = .center
        telemetryReadoutLabel.text = "LIVE F0: -- Hz (--)  |  LEVEL: -- dB  |  STABILITY: --%"
        telemetryReadoutLabel.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(telemetryReadoutLabel)
        
        playGuideButton.configure(title: "🎹 Play Piano Guide Track")
        playGuideButton.addTarget(self, action: #selector(playGuideScale), for: .touchUpInside)
        playGuideButton.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(playGuideButton)
        
        updateMicButtonAppearance()
        toggleMicButton.addTarget(self, action: #selector(toggleSandboxMic), for: .touchUpInside)
        toggleMicButton.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(toggleMicButton)
        
        NSLayoutConstraint.activate([
            telemetryReadoutLabel.topAnchor.constraint(equalTo: gaugeView.bottomAnchor, constant: 10),
            telemetryReadoutLabel.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 16),
            telemetryReadoutLabel.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -16),
            
            playGuideButton.bottomAnchor.constraint(equalTo: toggleMicButton.topAnchor, constant: -12),
            playGuideButton.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 16),
            playGuideButton.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -16),
            playGuideButton.heightAnchor.constraint(equalToConstant: AvsTheme.minTouchTargetHeight),
            
            toggleMicButton.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor, constant: -16),
            toggleMicButton.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 16),
            toggleMicButton.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -16),
            toggleMicButton.heightAnchor.constraint(equalToConstant: AvsTheme.primaryCtaHeight)
        ])
    }
    
    // MARK: - Pattern & Transpose Logic
    public func resetPitchLockHold() {
        safeZoneHoldStartTime = nil
        isPitchLocked = false
    }
    
    private func updatePatternScale() {
        resetPitchLockHold()
        let note = AcousticMath.noteName(forMidi: baseMidi)
        keyCenterLabel.text = "Key Center: \(note)"
        canvasView.resetTrace()
        canvasView.configureTargets(midiSequence: currentPatternMidis, currentStepIndex: 0)
    }
    
    @objc private func patternSegmentChanged() {
        updatePatternScale()
    }
    
    @objc private func transposeDown() {
        baseMidi = max(36, baseMidi - 1)
        updatePatternScale()
    }
    
    @objc private func transposeUp() {
        baseMidi = min(84, baseMidi + 1)
        updatePatternScale()
    }
    
    @objc private func playGuideScale() {
        pitchEngine.playReferenceSequence(
            midiNotes: currentPatternMidis,
            noteDuration: 0.40,
            harmonic: false
        )
    }
    
    private func updateMicButtonAppearance() {
        if isRunningMic {
            toggleMicButton.configure(title: "Microphone Active (Tap to Pause)")
            toggleMicButton.backgroundColor = AvsTheme.vocalWarmth
            toggleMicButton.layer.shadowColor = AvsTheme.vocalWarmth.cgColor
            toggleMicButton.setTitleColor(AvsTheme.textPrimary, for: .normal)
            toggleMicButton.primaryTitleLabel.textColor = AvsTheme.textPrimary
        } else {
            toggleMicButton.configure(title: "Start Live Vocal Pitch Monitor")
            toggleMicButton.backgroundColor = AvsTheme.auralPhosphor
            toggleMicButton.layer.shadowColor = AvsTheme.auralPhosphor.cgColor
            toggleMicButton.setTitleColor(AvsTheme.obsidianVoid, for: .normal)
            toggleMicButton.primaryTitleLabel.textColor = AvsTheme.obsidianVoid
        }
    }
    
    @objc private func toggleSandboxMic() {
        isRunningMic.toggle()
        if isRunningMic {
            pitchEngine.startVocalPitchCapture()
        } else {
            pitchEngine.stopVocalPitchCapture()
            resetPitchLockHold()
        }
        updateMicButtonAppearance()
    }
    
    // MARK: - PitchDetectorEngineDelegate
    public func pitchEngine(_ engine: PitchDetectorEngine, didDetectSnapshot snapshot: AcousticPitchSnapshot?) {
        guard let snap = snapshot else {
            resetPitchLockHold()
            canvasView.appendDetectedMidiFloat(nil)
            gaugeView.updateCents(nil, isMatched: false)
            telemetryReadoutLabel.text = "LIVE F0: -- Hz (--)  |  LEVEL: -- dB  |  STABILITY: --%"
            return
        }
        
        let exactMidi = CGFloat(snap.midiNote) + CGFloat(snap.centsDeviation / 100.0)
        canvasView.appendDetectedMidiFloat(exactMidi)
        
        let inSafeZone = abs(snap.centsDeviation) <= 35.0
        let now = currentTimeProvider()
        
        if inSafeZone {
            if let startTime = safeZoneHoldStartTime {
                if (now - startTime) >= pitchLockThresholdSeconds {
                    isPitchLocked = true
                }
            } else {
                safeZoneHoldStartTime = now
                isPitchLocked = false
            }
        } else {
            safeZoneHoldStartTime = nil
            isPitchLocked = false
        }
        
        if isPitchLocked {
            gaugeView.updateCents(snap.centsDeviation, isMatched: true)
        } else if inSafeZone {
            let holdText = String(format: "%+.0fc IN TUNE (HOLD...)", snap.centsDeviation)
            gaugeView.updateCents(snap.centsDeviation, isMatched: false, statusOverride: holdText)
        } else {
            gaugeView.updateCents(snap.centsDeviation, isMatched: false)
        }
        
        let stability = max(0, min(100, Int(100.0 - abs(snap.centsDeviation) * 1.5)))
        telemetryReadoutLabel.text = String(
            format: "LIVE F0: %.1f Hz (%@)  |  LEVEL: %.1f dB  |  STABILITY: %d%%",
            snap.frequency,
            snap.noteName,
            snap.rmsDecibels,
            stability
        )
    }
}
