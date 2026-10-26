import UIKit

/// Tab 3: Vocal Gym & Pitch Sandbox
public class VocalPitchSandboxVC: UIViewController, PitchDetectorEngineDelegate {
    
    public let persistenceStore: AvsAcousticPersistenceStore
    public let pitchEngine: PitchDetectorEngine
    
    public var baseMidi: Int = 48 // Default C3
    public private(set) var isRunningMic = false
    
    // MARK: - UI Components
    public let patternRackView = AvsRackPanelView()
    public let patternSegment = UISegmentedControl(items: ["5-Tone Scale", "Octave Arpeggio", "Sustain Hold"])
    public let transposeDownButton = UIButton(type: .system)
    public let transposeUpButton = UIButton(type: .system)
    public let keyCenterLabel = UILabel()
    
    public let canvasView = RealTimePitchCanvasView()
    public let gaugeView = AvsCentsGaugeBarView()
    public let telemetryReadoutLabel = UILabel()
    
    public let playGuideButton = UIButton(type: .system)
    public let toggleMicButton = UIButton(type: .system)
    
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
        title = "VOCAL GYM SANDBOX"
        view.backgroundColor = AvsTheme.studioVoidBg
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
            toggleMicButton.setTitle("🎙️ Start Live Vocal Pitch Monitor", for: .normal)
            toggleMicButton.backgroundColor = AvsTheme.vocalCoral
        }
        pitchEngine.stopReferencePlayback()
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
        patternRackView.showsCornerScrews = true
        view.addSubview(patternRackView)
        
        // Pattern Segment
        patternSegment.selectedSegmentIndex = 0
        patternSegment.selectedSegmentTintColor = AvsTheme.auralCyan
        patternSegment.setTitleTextAttributes([
            .foregroundColor: UIColor.black,
            .font: UIFont.systemFont(ofSize: 11, weight: .bold)
        ], for: .selected)
        patternSegment.setTitleTextAttributes([
            .foregroundColor: AvsTheme.textSecondary,
            .font: UIFont.systemFont(ofSize: 11, weight: .medium)
        ], for: .normal)
        patternSegment.addTarget(self, action: #selector(patternSegmentChanged), for: .valueChanged)
        patternSegment.translatesAutoresizingMaskIntoConstraints = false
        
        // Transpose Controls
        transposeDownButton.setTitle("◀ Semitone (b)", for: .normal)
        transposeDownButton.setTitleColor(AvsTheme.textPrimary, for: .normal)
        transposeDownButton.titleLabel?.font = UIFont.monospacedSystemFont(ofSize: 12, weight: .semibold)
        transposeDownButton.backgroundColor = AvsTheme.rackElevatedControl
        transposeDownButton.layer.cornerRadius = 8
        transposeDownButton.layer.borderWidth = 1.0
        transposeDownButton.layer.borderColor = AvsTheme.bezelBorderStroke.cgColor
        transposeDownButton.addTarget(self, action: #selector(transposeDown), for: .touchUpInside)
        transposeDownButton.translatesAutoresizingMaskIntoConstraints = false
        
        transposeUpButton.setTitle("Semitone (#) ▶", for: .normal)
        transposeUpButton.setTitleColor(AvsTheme.textPrimary, for: .normal)
        transposeUpButton.titleLabel?.font = UIFont.monospacedSystemFont(ofSize: 12, weight: .semibold)
        transposeUpButton.backgroundColor = AvsTheme.rackElevatedControl
        transposeUpButton.layer.cornerRadius = 8
        transposeUpButton.layer.borderWidth = 1.0
        transposeUpButton.layer.borderColor = AvsTheme.bezelBorderStroke.cgColor
        transposeUpButton.addTarget(self, action: #selector(transposeUp), for: .touchUpInside)
        transposeUpButton.translatesAutoresizingMaskIntoConstraints = false
        
        keyCenterLabel.font = AvsTheme.telemetryMonoFont
        keyCenterLabel.textColor = AvsTheme.auralCyan
        keyCenterLabel.textAlignment = .center
        keyCenterLabel.translatesAutoresizingMaskIntoConstraints = false
        
        let transposeBar = UIStackView(arrangedSubviews: [transposeDownButton, keyCenterLabel, transposeUpButton])
        transposeBar.axis = .horizontal
        transposeBar.spacing = 8
        transposeBar.distribution = .fillEqually
        transposeBar.translatesAutoresizingMaskIntoConstraints = false
        
        let rackStack = UIStackView(arrangedSubviews: [patternSegment, transposeBar])
        rackStack.axis = .vertical
        rackStack.spacing = 10
        rackStack.distribution = .fillEqually
        rackStack.translatesAutoresizingMaskIntoConstraints = false
        patternRackView.addSubview(rackStack)
        
        NSLayoutConstraint.activate([
            patternRackView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 10),
            patternRackView.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 16),
            patternRackView.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -16),
            patternRackView.heightAnchor.constraint(equalToConstant: 92),
            
            rackStack.topAnchor.constraint(equalTo: patternRackView.topAnchor, constant: 10),
            rackStack.leadingAnchor.constraint(equalTo: patternRackView.leadingAnchor, constant: 12),
            rackStack.trailingAnchor.constraint(equalTo: patternRackView.trailingAnchor, constant: -12),
            rackStack.bottomAnchor.constraint(equalTo: patternRackView.bottomAnchor, constant: -10)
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
        telemetryReadoutLabel.textColor = AvsTheme.textPrimary
        telemetryReadoutLabel.textAlignment = .center
        telemetryReadoutLabel.text = "LIVE F0: -- Hz (--)  |  LEVEL: -- dB  |  STABILITY: --%"
        telemetryReadoutLabel.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(telemetryReadoutLabel)
        
        playGuideButton.setTitle("🎹 Play Piano Guide Track", for: .normal)
        playGuideButton.setTitleColor(AvsTheme.textPrimary, for: .normal)
        playGuideButton.titleLabel?.font = UIFont.systemFont(ofSize: 15, weight: .bold)
        playGuideButton.backgroundColor = AvsTheme.rackElevatedControl
        playGuideButton.layer.cornerRadius = 12
        playGuideButton.layer.borderWidth = 1.0
        playGuideButton.layer.borderColor = AvsTheme.bezelBorderStroke.cgColor
        playGuideButton.addTarget(self, action: #selector(playGuideScale), for: .touchUpInside)
        playGuideButton.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(playGuideButton)
        
        toggleMicButton.setTitle("🎙️ Start Live Vocal Pitch Monitor", for: .normal)
        toggleMicButton.setTitleColor(.black, for: .normal)
        toggleMicButton.titleLabel?.font = UIFont.systemFont(ofSize: 16, weight: .bold)
        toggleMicButton.backgroundColor = AvsTheme.vocalCoral
        toggleMicButton.layer.cornerRadius = 14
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
            playGuideButton.heightAnchor.constraint(equalToConstant: 46),
            
            toggleMicButton.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor, constant: -16),
            toggleMicButton.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 16),
            toggleMicButton.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -16),
            toggleMicButton.heightAnchor.constraint(equalToConstant: 52)
        ])
    }
    
    // MARK: - Pattern & Transpose Logic
    private func updatePatternScale() {
        let note = AcousticMath.noteName(forMidi: baseMidi)
        keyCenterLabel.text = "KEY CENTER: \(note)"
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
    
    @objc private func toggleSandboxMic() {
        isRunningMic.toggle()
        if isRunningMic {
            pitchEngine.startVocalPitchCapture()
            toggleMicButton.setTitle("⏹ Stop Microphone Capture", for: .normal)
            toggleMicButton.backgroundColor = AvsTheme.crimsonError
            toggleMicButton.setTitleColor(.white, for: .normal)
        } else {
            pitchEngine.stopVocalPitchCapture()
            toggleMicButton.setTitle("🎙️ Start Live Vocal Pitch Monitor", for: .normal)
            toggleMicButton.backgroundColor = AvsTheme.vocalCoral
            toggleMicButton.setTitleColor(.black, for: .normal)
        }
    }
    
    // MARK: - PitchDetectorEngineDelegate
    public func pitchEngine(_ engine: PitchDetectorEngine, didDetectSnapshot snapshot: AcousticPitchSnapshot?) {
        guard let snap = snapshot else {
            canvasView.appendDetectedMidiFloat(nil)
            gaugeView.updateCents(nil, isMatched: false)
            telemetryReadoutLabel.text = "LIVE F0: -- Hz (--)  |  LEVEL: -- dB  |  STABILITY: --%"
            return
        }
        
        let exactMidi = CGFloat(snap.midiNote) + CGFloat(snap.centsDeviation / 100.0)
        canvasView.appendDetectedMidiFloat(exactMidi)
        
        let matched = abs(snap.centsDeviation) <= 35.0
        gaugeView.updateCents(snap.centsDeviation, isMatched: matched)
        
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
