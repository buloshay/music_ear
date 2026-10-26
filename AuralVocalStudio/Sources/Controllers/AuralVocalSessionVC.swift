import UIKit
import AVFoundation

// MARK: - Drill Category Enum (Pure English Raw Values)
public enum DrillCategory: String, CaseIterable, Codable {
    case intervals = "Intervals"
    case chords    = "Chords"
    case melody    = "Melody"
    case notes     = "Notes"
}

// MARK: - Integrated Drill Item Model
public struct IntegratedDrillItem: Equatable {
    public let category: DrillCategory
    public let itemTitle: String
    public let questionPrompt: String
    public let options: [String]
    public let correctOptionIndex: Int
    public let rootMidi: Int
    public let targetMidiSequence: [Int]
    public let melodyDegreeSequence: [Int]
    public let isHarmonicPlayback: Bool
    
    public init(
        category: DrillCategory,
        itemTitle: String,
        questionPrompt: String,
        options: [String],
        correctOptionIndex: Int,
        rootMidi: Int,
        targetMidiSequence: [Int],
        melodyDegreeSequence: [Int] = [],
        isHarmonicPlayback: Bool = false
    ) {
        self.category = category
        self.itemTitle = itemTitle
        self.questionPrompt = questionPrompt
        self.options = options
        self.correctOptionIndex = correctOptionIndex
        self.rootMidi = rootMidi
        self.targetMidiSequence = targetMidiSequence
        self.melodyDegreeSequence = melodyDegreeSequence
        self.isHarmonicPlayback = isHarmonicPlayback
    }
}

// MARK: - Session Stage Enum
public enum SessionStage: Equatable {
    case stageA_EarRecognition
    case stageB_VocalImitation
    case stageC_CompletedItem
}

// MARK: - Flagship Dual-Mode Session Workbench Controller
public final class AuralVocalSessionVC: UIViewController, PitchDetectorEngineDelegate {
    
    // MARK: - State Properties
    public internal(set) var userProfile: UserAcousticProfile
    public internal(set) var activeCategory: DrillCategory
    public var targetItemTitle: String?
    public let pitchEngine: PitchDetectorEngine
    public let persistenceStore: AvsAcousticPersistenceStore
    
    public internal(set) var currentStage: SessionStage = .stageA_EarRecognition
    public internal(set) var currentDrill: IntegratedDrillItem!
    public internal(set) var vocalNoteStepIndex: Int = 0
    public internal(set) var vocalHoldFrames: Int = 0
    public internal(set) var pitchLockStartTime: Date?
    public var requiredPitchHoldDuration: TimeInterval = 0.6
    public var requiredPitchHoldFrames: Int = 12
    public internal(set) var earFirstTrySuccess: Bool = true
    public internal(set) var vocalFirstTrySuccess: Bool = true
    public internal(set) var inputtedMelodyDegrees: [Int] = []
    public private(set) var isDroneUserMuted: Bool = false
    
    // MARK: - Visual Metronome Properties (Melody Echo Mode)
    public let metronomeReadoutLabel = UILabel()
    public private(set) var metronomeTimer: Timer?
    public private(set) var currentMetronomeBeat: Int = 0
    public var metronomeBPM: Int = 72
    
    public var stageTransitionDelay: TimeInterval = 0.8
    public var drillCompletionDelay: TimeInterval = 1.2
    
    // MARK: - UI Components
    public let stageBannerBadge = AvsLedBadgeView(
        title: "STAGE A (01/02) · EAR RECOGNITION MODE",
        ledColor: AvsTheme.auralPhosphor
    )
    public let promptLabel = UILabel()
    public let pitchCanvasView = RealTimePitchCanvasView()
    public let centsGaugeView = AvsCentsGaugeBarView()
    public let statusReadoutLabel = UILabel()
    public let controlBarStack = UIStackView()
    public let replayAudioButton = AvsTactilePadButton(style: .standardTactile)
    public let droneToggleButton = AvsTactilePadButton(style: .standardTactile)
    
    // Bottom Panel A: 2x2 Tactile Hardware Pad Matrix
    public let matrixContainerStack = UIStackView()
    public private(set) var optionButtons: [AvsTactilePadButton] = []
    
    // Bottom Panel B: Melody 4-Slot Dictation + 7 Solfège Piano Keys
    public let melodyPanelContainer = UIView()
    public let melodySlotsLabel = UILabel()
    public let pianoKeysStack = UIStackView()
    public private(set) var solfegeKeyButtons: [UIButton] = []
    
    // MARK: - Initializer
    public init(
        profile: UserAcousticProfile = AvsAcousticPersistenceStore.shared.currentProfile,
        category: DrillCategory = .intervals,
        targetItemTitle: String? = nil,
        pitchEngine: PitchDetectorEngine = PitchDetectorEngine(),
        persistenceStore: AvsAcousticPersistenceStore = AvsAcousticPersistenceStore.shared
    ) {
        self.userProfile = profile
        self.activeCategory = category
        self.targetItemTitle = targetItemTitle
        self.pitchEngine = pitchEngine
        self.persistenceStore = persistenceStore
        super.init(nibName: nil, bundle: nil)
    }
    
    public convenience init(
        profile: UserAcousticProfile,
        category: DrillCategory,
        targetItemTitle: String? = nil,
        persistenceStore: AvsAcousticPersistenceStore
    ) {
        self.init(
            profile: profile,
            category: category,
            targetItemTitle: targetItemTitle,
            pitchEngine: PitchDetectorEngine(),
            persistenceStore: persistenceStore
        )
    }
    
    public required init?(coder: NSCoder) {
        fatalError("Programmatic UI Only")
    }
    
    // MARK: - Lifecycle
    public override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = AvsTheme.obsidianVoid
        title = activeCategory.rawValue
        pitchEngine.delegate = self
        setupWorkbenchHierarchy()
        loadNextIntegratedDrill()
    }
    
    public override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        pitchEngine.stopVocalPitchCapture()
        pitchEngine.toggleTonicDrone(rootMidi: currentDrill?.rootMidi ?? 48, enable: false)
        stopVisualMetronome()
    }
    
    deinit {
        pitchEngine.stopVocalPitchCapture()
        pitchEngine.toggleTonicDrone(rootMidi: currentDrill?.rootMidi ?? 48, enable: false)
        stopVisualMetronome()
    }
    
    // MARK: - UI Layout Hierarchy
    private func setupWorkbenchHierarchy() {
        [stageBannerBadge, promptLabel, pitchCanvasView, centsGaugeView,
         statusReadoutLabel, controlBarStack, matrixContainerStack, melodyPanelContainer].forEach {
            $0.translatesAutoresizingMaskIntoConstraints = false
            view.addSubview($0)
        }
        
        promptLabel.font = UIFont.systemFont(ofSize: 15, weight: .semibold)
        promptLabel.textColor = AvsTheme.textPrimary
        promptLabel.textAlignment = .center
        promptLabel.numberOfLines = 2
        
        statusReadoutLabel.font = AvsTheme.telemetryMonoFont
        statusReadoutLabel.textColor = AvsTheme.textSecondary
        statusReadoutLabel.textAlignment = .center
        statusReadoutLabel.numberOfLines = 1
        
        // Replay Button
        replayAudioButton.setTitle("🔊 Replay Target Audio", for: .normal)
        replayAudioButton.setTitleColor(AvsTheme.textPrimary, for: .normal)
        replayAudioButton.primaryTitleLabel.font = AvsTheme.subHeaderFont
        replayAudioButton.titleLabel?.font = AvsTheme.subHeaderFont
        replayAudioButton.backgroundColor = AvsTheme.obsidianElevated
        replayAudioButton.layer.cornerRadius = AvsTheme.cornerRadiusMd
        replayAudioButton.layer.borderWidth = 0.5
        replayAudioButton.layer.borderColor = AvsTheme.borderInnerGlow.cgColor
        replayAudioButton.addTarget(self, action: #selector(replayTargetAudioTapped), for: .touchUpInside)
        
        // Cello Drone Toggle Button
        droneToggleButton.setTitle("🎻 Cello Drone: OFF", for: .normal)
        droneToggleButton.setTitleColor(AvsTheme.auralPhosphor, for: .normal)
        droneToggleButton.primaryTitleLabel.font = AvsTheme.subHeaderFont
        droneToggleButton.titleLabel?.font = AvsTheme.subHeaderFont
        droneToggleButton.backgroundColor = AvsTheme.obsidianElevated
        droneToggleButton.layer.cornerRadius = AvsTheme.cornerRadiusMd
        droneToggleButton.layer.borderWidth = 0.5
        droneToggleButton.layer.borderColor = AvsTheme.borderInnerGlow.cgColor
        droneToggleButton.addTarget(self, action: #selector(toggleDroneTapped), for: .touchUpInside)
        
        controlBarStack.axis = .horizontal
        controlBarStack.spacing = 10
        controlBarStack.distribution = .fillEqually
        controlBarStack.addArrangedSubview(replayAudioButton)
        controlBarStack.addArrangedSubview(droneToggleButton)
        
        setupMatrixPanel()
        setupMelodyPanel()
        
        NSLayoutConstraint.activate([
            stageBannerBadge.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 8),
            stageBannerBadge.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 16),
            stageBannerBadge.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -16),
            stageBannerBadge.heightAnchor.constraint(equalToConstant: 24),
            
            promptLabel.topAnchor.constraint(equalTo: stageBannerBadge.bottomAnchor, constant: 8),
            promptLabel.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 16),
            promptLabel.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -16),
            
            pitchCanvasView.topAnchor.constraint(equalTo: promptLabel.bottomAnchor, constant: 10),
            pitchCanvasView.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 16),
            pitchCanvasView.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -16),
            pitchCanvasView.heightAnchor.constraint(equalToConstant: 195),
            
            centsGaugeView.topAnchor.constraint(equalTo: pitchCanvasView.bottomAnchor, constant: 10),
            centsGaugeView.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 16),
            centsGaugeView.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -16),
            centsGaugeView.heightAnchor.constraint(equalToConstant: 44),
            
            statusReadoutLabel.topAnchor.constraint(equalTo: centsGaugeView.bottomAnchor, constant: 8),
            statusReadoutLabel.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 16),
            statusReadoutLabel.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -16),
            
            controlBarStack.topAnchor.constraint(equalTo: statusReadoutLabel.bottomAnchor, constant: 10),
            controlBarStack.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 16),
            controlBarStack.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -16),
            controlBarStack.heightAnchor.constraint(equalToConstant: AvsTheme.minTouchTargetHeight),
            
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
    
    // MARK: - Panel A: 2x2 Hardware Pad Matrix
    private func setupMatrixPanel() {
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
                let btn = AvsTactilePadButton(style: .standardTactile)
                btn.tag = idx
                btn.addTarget(self, action: #selector(matrixOptionTapped(_:)), for: .touchUpInside)
                optionButtons.append(btn)
                rowStack.addArrangedSubview(btn)
            }
            matrixContainerStack.addArrangedSubview(rowStack)
        }
    }
    
    // MARK: - Panel B: 7-Key Solfege Keyboard & 4-Slot Dictation
    private func setupMelodyPanel() {
        melodySlotsLabel.font = UIFont.monospacedSystemFont(ofSize: 13, weight: .bold)
        melodySlotsLabel.textColor = AvsTheme.auralPhosphor
        melodySlotsLabel.textAlignment = .center
        melodySlotsLabel.backgroundColor = AvsTheme.obsidianVoid
        melodySlotsLabel.layer.cornerRadius = 8
        melodySlotsLabel.layer.borderWidth = 0.5
        melodySlotsLabel.layer.borderColor = AvsTheme.borderInnerGlow.cgColor
        melodySlotsLabel.clipsToBounds = true
        
        metronomeReadoutLabel.font = UIFont.monospacedSystemFont(ofSize: 13, weight: .bold)
        metronomeReadoutLabel.textColor = AvsTheme.vocalWarmth
        metronomeReadoutLabel.textAlignment = .center
        metronomeReadoutLabel.backgroundColor = AvsTheme.obsidianVoid
        metronomeReadoutLabel.layer.cornerRadius = 8
        metronomeReadoutLabel.layer.borderWidth = 0.5
        metronomeReadoutLabel.layer.borderColor = AvsTheme.vocalWarmth.withAlphaComponent(0.4).cgColor
        metronomeReadoutLabel.clipsToBounds = true
        metronomeReadoutLabel.isHidden = true
        metronomeReadoutLabel.text = "TEMPO: 72 BPM · BEAT ● ○ ○ ○"
        
        pianoKeysStack.axis = .horizontal
        pianoKeysStack.spacing = 6
        pianoKeysStack.distribution = .fillEqually
        
        let solfegePairs = [(1, "1\nDo"), (2, "2\nRe"), (3, "3\nMi"), (4, "4\nFa"), (5, "5\nSol"), (6, "6\nLa"), (7, "7\nTi")]
        for (deg, title) in solfegePairs {
            let keyBtn = UIButton(type: .system)
            keyBtn.tag = deg
            keyBtn.setTitle(title, for: .normal)
            keyBtn.titleLabel?.numberOfLines = 2
            keyBtn.titleLabel?.textAlignment = .center
            keyBtn.titleLabel?.font = UIFont.monospacedSystemFont(ofSize: 13, weight: .bold)
            keyBtn.setTitleColor(AvsTheme.textPrimary, for: .normal)
            keyBtn.backgroundColor = AvsTheme.obsidianElevated
            keyBtn.layer.cornerRadius = 10
            keyBtn.layer.borderWidth = 0.5
            keyBtn.layer.borderColor = AvsTheme.borderInnerGlow.cgColor
            keyBtn.clipsToBounds = true
            keyBtn.addTarget(self, action: #selector(solfegeKeyTapped(_:)), for: .touchUpInside)
            
            // Bottom phosphor accent strip
            let accentStrip = UIView()
            accentStrip.translatesAutoresizingMaskIntoConstraints = false
            accentStrip.backgroundColor = AvsTheme.auralPhosphor
            accentStrip.layer.cornerRadius = 1.5
            keyBtn.addSubview(accentStrip)
            
            NSLayoutConstraint.activate([
                accentStrip.leadingAnchor.constraint(equalTo: keyBtn.leadingAnchor, constant: 4),
                accentStrip.trailingAnchor.constraint(equalTo: keyBtn.trailingAnchor, constant: -4),
                accentStrip.bottomAnchor.constraint(equalTo: keyBtn.bottomAnchor, constant: -3),
                accentStrip.heightAnchor.constraint(equalToConstant: 3)
            ])
            
            pianoKeysStack.addArrangedSubview(keyBtn)
            solfegeKeyButtons.append(keyBtn)
        }
        
        let melodyStack = UIStackView(arrangedSubviews: [melodySlotsLabel, metronomeReadoutLabel, pianoKeysStack])
        melodyStack.translatesAutoresizingMaskIntoConstraints = false
        melodyStack.axis = .vertical
        melodyStack.spacing = 8
        melodyStack.distribution = .fill
        melodyPanelContainer.addSubview(melodyStack)
        
        NSLayoutConstraint.activate([
            melodyStack.topAnchor.constraint(equalTo: melodyPanelContainer.topAnchor),
            melodyStack.leadingAnchor.constraint(equalTo: melodyPanelContainer.leadingAnchor),
            melodyStack.trailingAnchor.constraint(equalTo: melodyPanelContainer.trailingAnchor),
            melodyStack.bottomAnchor.constraint(equalTo: melodyPanelContainer.bottomAnchor),
            
            melodySlotsLabel.heightAnchor.constraint(equalToConstant: 38),
            metronomeReadoutLabel.heightAnchor.constraint(equalToConstant: 30)
        ])
    }
    
    // MARK: - Dynamic Adaptive Drill Generator
    public func loadNextIntegratedDrill(targetingItemTitle: String? = nil) {
        stopVisualMetronome()
        pitchEngine.stopVocalPitchCapture()
        pitchCanvasView.resetTrace()
        centsGaugeView.updateCents(nil, isMatched: false)
        
        vocalNoteStepIndex = 0
        vocalHoldFrames = 0
        pitchLockStartTime = nil
        earFirstTrySuccess = true
        vocalFirstTrySuccess = true
        inputtedMelodyDegrees.removeAll()
        currentStage = .stageA_EarRecognition
        
        let targetTitleToUse = targetingItemTitle ?? self.targetItemTitle
        self.targetItemTitle = nil
        
        let low = userProfile.lowestMidi
        let high = userProfile.highestMidi
        
        switch activeCategory {
        case .intervals:
            let items: [(title: String, label: String, semi: Int)] = [
                ("Minor 3rd (m3)", "Minor 3rd (m3)\n3 Semitones", 3),
                ("Major 3rd (M3)", "Major 3rd (M3)\n4 Semitones", 4),
                ("Perfect 4th (P4)", "Perfect 4th (P4)\n5 Semitones", 5),
                ("Perfect 5th (P5)", "Perfect 5th (P5)\n7 Semitones", 7)
            ]
            let idx: Int
            if let target = targetTitleToUse,
               let foundIdx = items.firstIndex(where: { $0.title == target || target.contains($0.title) || $0.title.contains(target) }) {
                idx = foundIdx
            } else {
                idx = Int.random(in: 0..<items.count)
            }
            let chosen = items[idx]
            let maxOffset = items.map { $0.semi }.max() ?? 7
            let rootHigh = max(low, high - maxOffset)
            let rootMidi = Int.random(in: low...rootHigh)
            
            let rawSequence = [rootMidi, rootMidi + chosen.semi]
            let clampedSequence = clampSequence(rawSequence, low: low, high: high)
            
            currentDrill = IntegratedDrillItem(
                category: .intervals,
                itemTitle: chosen.title,
                questionPrompt: "Step 1: Identify the interval by ear. Step 2: Sing Root -> Peak.",
                options: items.map { $0.label },
                correctOptionIndex: idx,
                rootMidi: rootMidi,
                targetMidiSequence: clampedSequence,
                melodyDegreeSequence: [],
                isHarmonicPlayback: false
            )
            
        case .chords:
            let items: [(title: String, label: String, offsets: [Int])] = [
                ("Major Triad (M)", "Major Triad\nRoot - 3 - 5", [0, 4, 7]),
                ("Minor Triad (m)", "Minor Triad\nRoot - b3 - 5", [0, 3, 7]),
                ("Diminished Triad (dim)", "Diminished Triad\nRoot - b3 - b5", [0, 3, 6]),
                ("Augmented Triad (aug)", "Augmented Triad\nRoot - 3 - #5", [0, 4, 8])
            ]
            let idx: Int
            if let target = targetTitleToUse,
               let foundIdx = items.firstIndex(where: { $0.title == target || target.contains($0.title) || $0.title.contains(target) }) {
                idx = foundIdx
            } else {
                idx = Int.random(in: 0..<items.count)
            }
            let chosen = items[idx]
            let maxOffset = items.flatMap { $0.offsets }.max() ?? 8
            let rootHigh = max(low, high - maxOffset)
            let rootMidi = Int.random(in: low...rootHigh)
            
            let rawSequence = chosen.offsets.map { rootMidi + $0 }
            let clampedSequence = clampSequence(rawSequence, low: low, high: high)
            
            currentDrill = IntegratedDrillItem(
                category: .chords,
                itemTitle: chosen.title,
                questionPrompt: "Step 1: Identify chord quality. Step 2: Sing 1 - 3 - 5 vocal arpeggio.",
                options: items.map { $0.label },
                correctOptionIndex: idx,
                rootMidi: rootMidi,
                targetMidiSequence: clampedSequence,
                melodyDegreeSequence: [],
                isHarmonicPlayback: true
            )
            
        case .melody:
            let patterns: [(title: String, degrees: [Int], offsets: [Int])] = [
                ("Ascending Frame (1-2-3-5)", [1, 2, 3, 5], [0, 2, 4, 7]),
                ("Tonic Hover (1-3-2-1)", [1, 3, 2, 1], [0, 4, 2, 0]),
                ("Fifth Leap (1-5-4-3)", [1, 5, 4, 3], [0, 7, 5, 4]),
                ("Fourth Phrase (1-2-4-3)", [1, 2, 4, 3], [0, 2, 5, 4])
            ]
            let idx: Int
            if let target = targetTitleToUse,
               let foundIdx = patterns.firstIndex(where: { $0.title == target || target.contains($0.title) || $0.title.contains(target) }) {
                idx = foundIdx
            } else {
                idx = Int.random(in: 0..<patterns.count)
            }
            let chosen = patterns[idx]
            let maxOffset = patterns.flatMap { $0.offsets }.max() ?? 7
            let rootHigh = max(low, high - maxOffset)
            let rootMidi = Int.random(in: low...rootHigh)
            
            let rawSequence = chosen.offsets.map { rootMidi + $0 }
            let clampedSequence = clampSequence(rawSequence, low: low, high: high)
            
            currentDrill = IntegratedDrillItem(
                category: .melody,
                itemTitle: chosen.title,
                questionPrompt: "Step 1: Transcribe the 4-note phrase on the Solfège keys. Step 2: Sing phrase.",
                options: [],
                correctOptionIndex: 0,
                rootMidi: rootMidi,
                targetMidiSequence: clampedSequence,
                melodyDegreeSequence: chosen.degrees,
                isHarmonicPlayback: false
            )
            
        case .notes:
            let items: [(title: String, label: String, offset: Int)] = [
                ("Tonic 1 (Do)", "1 Do (Tonic)\nRoot Anchor", 0),
                ("Mediant 3 (Mi)", "3 Mi (Mediant)\nMajor 3rd", 4),
                ("Dominant 5 (Sol)", "5 Sol (Dominant)\nPerfect 5th", 7),
                ("Submediant 6 (La)", "6 La (Submediant)\nMajor 6th", 9)
            ]
            let idx: Int
            if let target = targetTitleToUse,
               let foundIdx = items.firstIndex(where: { $0.title == target || target.contains($0.title) || $0.title.contains(target) }) {
                idx = foundIdx
            } else {
                idx = Int.random(in: 0..<items.count)
            }
            let chosen = items[idx]
            let maxOffset = items.map { $0.offset }.max() ?? 9
            let rootHigh = max(low, high - maxOffset)
            let rootMidi = Int.random(in: low...rootHigh)
            
            let rawSequence = [rootMidi + chosen.offset]
            let clampedSequence = clampSequence(rawSequence, low: low, high: high)
            
            currentDrill = IntegratedDrillItem(
                category: .notes,
                itemTitle: chosen.title,
                questionPrompt: "Step 1: Identify scale degree over Cello Drone. Step 2: Sing target pitch.",
                options: items.map { $0.label },
                correctOptionIndex: idx,
                rootMidi: rootMidi,
                targetMidiSequence: clampedSequence,
                melodyDegreeSequence: [],
                isHarmonicPlayback: false
            )
        }
        
        // Stage A Display Configuration
        stageBannerBadge.update(title: "STAGE A (01/02) · EAR RECOGNITION MODE", ledColor: AvsTheme.auralPhosphor)
        promptLabel.text = currentDrill.questionPrompt
        let rootNoteName = AcousticMath.noteName(forMidi: currentDrill.rootMidi)
        statusReadoutLabel.text = "Active Key Center: \(rootNoteName) · Clamped to Calibrated Range"
        statusReadoutLabel.textColor = AvsTheme.textSecondary
        pitchCanvasView.configureTargets(midiSequence: currentDrill.targetMidiSequence, currentStepIndex: 0)
        
        // Toggle bottom panel
        if activeCategory == .melody {
            matrixContainerStack.isHidden = true
            melodyPanelContainer.isHidden = false
            updateMelodySlotsDisplay()
            solfegeKeyButtons.forEach { $0.isUserInteractionEnabled = true }
            pianoKeysStack.alpha = 1.0
            metronomeReadoutLabel.isHidden = true
        } else {
            matrixContainerStack.isHidden = false
            melodyPanelContainer.isHidden = true
            for (i, btn) in optionButtons.enumerated() {
                btn.setTitle(currentDrill.options[i], for: .normal)
                btn.isUserInteractionEnabled = true
                btn.backgroundColor = AvsTheme.obsidianElevated
                btn.layer.borderWidth = 0.5
                btn.layer.borderColor = AvsTheme.borderInnerGlow.cgColor
            }
        }
        
        if activeCategory == .notes {
            if !isDroneUserMuted {
                pitchEngine.toggleTonicDrone(rootMidi: currentDrill.rootMidi, enable: true)
                droneToggleButton.setTitle("🎻 Cello Drone: ON ●", for: .normal)
            }
        } else if pitchEngine.isPlayingDrone {
            pitchEngine.toggleTonicDrone(rootMidi: currentDrill.rootMidi, enable: true)
            droneToggleButton.setTitle("🎻 Cello Drone: ON ●", for: .normal)
        }
        
        replayCurrentDrillAudio()
    }
    
    /// Strictly clamps all notes within physiological bounds [low, high] with octave folding protection
    private func clampSequence(_ notes: [Int], low: Int, high: Int) -> [Int] {
        return notes.map { original in
            var note = original
            while note > high {
                if note - 12 >= low {
                    note -= 12
                } else {
                    note = high
                    break
                }
            }
            while note < low {
                if note + 12 <= high {
                    note += 12
                } else {
                    note = low
                    break
                }
            }
            return max(low, min(high, note))
        }
    }
    
    // MARK: - Stage A Interactions
    @objc private func matrixOptionTapped(_ sender: UIButton) {
        handleOptionSelection(at: sender.tag)
    }
    
    public func handleOptionSelection(at index: Int) {
        guard currentStage == .stageA_EarRecognition else { return }
        guard index >= 0 && index < optionButtons.count else { return }
        let button = optionButtons[index]
        
        if index == currentDrill.correctOptionIndex {
            UIImpactFeedbackGenerator(style: .medium).impactOccurred()
            button.backgroundColor = AvsTheme.pitchLockEmerald
            optionButtons.forEach { $0.isUserInteractionEnabled = false }
            
            statusReadoutLabel.text = "Ear Confirmed ✓ Transitioning to Vocal Reproduction..."
            statusReadoutLabel.textColor = AvsTheme.pitchLockEmerald
            
            if stageTransitionDelay > 0 {
                UIView.animate(withDuration: stageTransitionDelay) {
                    self.stageBannerBadge.update(title: "PREPARING VOCAL STAGE...", ledColor: AvsTheme.vocalWarmth)
                }
                DispatchQueue.main.asyncAfter(deadline: .now() + stageTransitionDelay) { [weak self] in
                    self?.enterStageBVocalImitation()
                }
            } else {
                enterStageBVocalImitation()
            }
        } else {
            earFirstTrySuccess = false
            UINotificationFeedbackGenerator().notificationOccurred(.error)
            button.backgroundColor = AvsTheme.crimsonAlert
            statusReadoutLabel.text = "Incorrect identification. Tap Replay to listen again."
            statusReadoutLabel.textColor = AvsTheme.crimsonAlert
        }
    }
    
    @objc private func solfegeKeyTapped(_ sender: UIButton) {
        handleSolfegeDegreeInput(sender.tag)
    }
    
    public func handleSolfegeDegreeInput(_ degree: Int) {
        guard currentStage == .stageA_EarRecognition, activeCategory == .melody else { return }
        
        let degreeToSemitone: [Int: Int] = [1: 0, 2: 2, 3: 4, 4: 5, 5: 7, 6: 9, 7: 11]
        if let semi = degreeToSemitone[degree] {
            let note = clampSequence([currentDrill.rootMidi + semi], low: userProfile.lowestMidi, high: userProfile.highestMidi)[0]
            pitchEngine.playReferenceSequence(midiNotes: [note], noteDuration: 0.28)
        }
        
        guard inputtedMelodyDegrees.count < currentDrill.melodyDegreeSequence.count else { return }
        let expectedDegree = currentDrill.melodyDegreeSequence[inputtedMelodyDegrees.count]
        
        if degree == expectedDegree {
            UIImpactFeedbackGenerator(style: .light).impactOccurred()
            inputtedMelodyDegrees.append(degree)
            updateMelodySlotsDisplay()
            
            if inputtedMelodyDegrees.count == currentDrill.melodyDegreeSequence.count {
                solfegeKeyButtons.forEach { $0.isUserInteractionEnabled = false }
                statusReadoutLabel.text = "Phrase transcribed! Transitioning to Vocal Reproduction..."
                statusReadoutLabel.textColor = AvsTheme.pitchLockEmerald
                
                if stageTransitionDelay > 0 {
                    UIView.animate(withDuration: stageTransitionDelay) {
                        self.stageBannerBadge.update(title: "PREPARING VOCAL STAGE...", ledColor: AvsTheme.vocalWarmth)
                    }
                    DispatchQueue.main.asyncAfter(deadline: .now() + stageTransitionDelay) { [weak self] in
                        self?.enterStageBVocalImitation()
                    }
                } else {
                    enterStageBVocalImitation()
                }
            }
        } else {
            earFirstTrySuccess = false
            UINotificationFeedbackGenerator().notificationOccurred(.error)
            statusReadoutLabel.text = "Degree \(degree) does not match. Tap Replay Target Audio to listen again."
            statusReadoutLabel.textColor = AvsTheme.crimsonAlert
            
            // Pulse replay button to guide ear recovery
            UIView.animate(withDuration: 0.15, animations: {
                self.replayAudioButton.layer.borderColor = AvsTheme.crimsonAlert.cgColor
                self.replayAudioButton.transform = CGAffineTransform(scaleX: 1.04, y: 1.04)
            }) { _ in
                UIView.animate(withDuration: 0.25) {
                    self.replayAudioButton.layer.borderColor = AvsTheme.borderInnerGlow.cgColor
                    self.replayAudioButton.transform = .identity
                }
            }
        }
    }
    
    private func updateMelodySlotsDisplay() {
        var parts: [String] = []
        let solfegeNames: [Int: String] = [1: "1 Do", 2: "2 Re", 3: "3 Mi", 4: "4 Fa", 5: "5 Sol", 6: "6 La", 7: "7 Ti"]
        for i in 0..<currentDrill.melodyDegreeSequence.count {
            if i < inputtedMelodyDegrees.count {
                let deg = inputtedMelodyDegrees[i]
                let name = solfegeNames[deg] ?? "\(deg)"
                parts.append("[ \(name) ✓ ]")
            } else {
                parts.append("[ ? ]")
            }
        }
        melodySlotsLabel.text = "MELODY SLOTS:  " + parts.joined(separator: "  →  ")
    }
    
    // MARK: - Stage B: Vocal Reproduction
    public func enterStageBVocalImitation() {
        currentStage = .stageB_VocalImitation
        vocalNoteStepIndex = 0
        vocalHoldFrames = 0
        pitchLockStartTime = nil
        
        stageBannerBadge.update(
            title: "STAGE B (02/02) · VOCAL REPRODUCTION ACTIVE ●",
            ledColor: AvsTheme.vocalWarmth
        )
        
        pitchCanvasView.configureTargets(midiSequence: currentDrill.targetMidiSequence, currentStepIndex: 0)
        
        let firstNote = currentDrill.targetMidiSequence[0]
        let targetName = AcousticMath.noteName(forMidi: firstNote)
        let targetFreq = AcousticMath.frequency(forMidi: firstNote)
        let targetTelemetry = String(format: "%@ (%.1f Hz)", targetName, targetFreq)
        
        promptLabel.text = "Ear Confirmed ✓ Sing Target: \(targetTelemetry)"
        
        if activeCategory == .notes {
            // Notes Mode: Bypass prompt pitch cue tone!
            // Ensure any previous tone playback is stopped and anti-feedback is disengaged
            pitchEngine.stopReferencePlayback()
            
            // Ensure continuous cello tonic drone sounds pedal root
            if !isDroneUserMuted && !pitchEngine.isPlayingDrone {
                pitchEngine.toggleTonicDrone(rootMidi: currentDrill.rootMidi, enable: true)
                droneToggleButton.setTitle("🎻 Cello Drone: ON ●", for: .normal)
            }
            statusReadoutLabel.text = "Drone Active · Sing Target: \(targetTelemetry)"
            statusReadoutLabel.textColor = AvsTheme.auralPhosphor
            pitchEngine.startVocalPitchCapture()
        } else if activeCategory == .melody {
            // Melody Mode: Echo Mode with visual metronome guidance
            startVisualMetronome(bpm: metronomeBPM)
            pianoKeysStack.alpha = 0.4
            playPromptPitchCueAndStartCapture(firstNote: firstNote, targetTelemetry: targetTelemetry)
        } else {
            playPromptPitchCueAndStartCapture(firstNote: firstNote, targetTelemetry: targetTelemetry)
        }
    }
    
    private func playPromptPitchCueAndStartCapture(firstNote: Int, targetTelemetry: String) {
        statusReadoutLabel.text = "Playing pitch cue... Sing Target: \(targetTelemetry)"
        statusReadoutLabel.textColor = AvsTheme.auralPhosphor
        
        pitchEngine.playReferenceSequence(midiNotes: [firstNote], noteDuration: 0.45) { [weak self] in
            guard let self = self else { return }
            self.pitchEngine.startVocalPitchCapture()
            self.statusReadoutLabel.text = "Listening... Sing Target: \(targetTelemetry)"
        }
    }
    
    // MARK: - Pitch Detector Engine Delegate
    public func pitchEngine(_ engine: PitchDetectorEngine, didDetectSnapshot snapshot: AcousticPitchSnapshot?) {
        guard currentStage == .stageB_VocalImitation else { return }
        guard vocalNoteStepIndex < currentDrill.targetMidiSequence.count else { return }
        
        let targetMidi = currentDrill.targetMidiSequence[vocalNoteStepIndex]
        let targetName = AcousticMath.noteName(forMidi: targetMidi)
        let targetFreq = AcousticMath.frequency(forMidi: targetMidi)
        
        guard let snap = snapshot else {
            pitchCanvasView.appendDetectedMidiFloat(nil)
            centsGaugeView.updateCents(nil, isMatched: false)
            vocalHoldFrames = 0
            pitchLockStartTime = nil
            return
        }
        
        let exactMidiFloat = CGFloat(snap.midiNote) + CGFloat(snap.centsDeviation / 100.0)
        pitchCanvasView.appendDetectedMidiFloat(exactMidiFloat)
        
        let isPitchMatched = (snap.midiNote == targetMidi) && (abs(snap.centsDeviation) <= 35.0)
        
        if isPitchMatched {
            let now = Date()
            if pitchLockStartTime == nil {
                pitchLockStartTime = now
            }
            vocalHoldFrames += 1
            
            let elapsed = now.timeIntervalSince(pitchLockStartTime ?? now)
            let isDurationReached = elapsed >= requiredPitchHoldDuration
            let isFramesReached = vocalHoldFrames >= requiredPitchHoldFrames
            
            let frameProgress = Double(vocalHoldFrames) / Double(requiredPitchHoldFrames)
            let timeProgress = requiredPitchHoldDuration > 0 ? (elapsed / requiredPitchHoldDuration) : 1.0
            let progress = min(1.0, max(frameProgress, timeProgress))
            let percent = min(100, Int(progress * 100.0))
            
            if isFramesReached || isDurationReached {
                centsGaugeView.updateCents(snap.centsDeviation, isMatched: true)
                statusReadoutLabel.textColor = AvsTheme.pitchLockEmerald
                UINotificationFeedbackGenerator().notificationOccurred(.success)
                vocalNoteStepIndex += 1
                vocalHoldFrames = 0
                pitchLockStartTime = nil
                pitchCanvasView.configureTargets(midiSequence: currentDrill.targetMidiSequence, currentStepIndex: vocalNoteStepIndex)
                
                if vocalNoteStepIndex >= currentDrill.targetMidiSequence.count {
                    persistenceStore.recordCompletedDrill(
                        title: currentDrill.itemTitle,
                        category: currentDrill.category,
                        earFirstTrySuccess: earFirstTrySuccess,
                        vocalFirstTrySuccess: vocalFirstTrySuccess,
                        centsError: snap.centsDeviation
                    )
                    completeIntegratedDrill()
                } else {
                    let nextMidi = currentDrill.targetMidiSequence[vocalNoteStepIndex]
                    let nextTarget = AcousticMath.noteName(forMidi: nextMidi)
                    let nextFreq = AcousticMath.frequency(forMidi: nextMidi)
                    statusReadoutLabel.text = String(
                        format: "✓ Target Locked! Sing Target: %@ (%.1f Hz)",
                        nextTarget, nextFreq
                    )
                    promptLabel.text = String(
                        format: "Sing Target: %@ (%.1f Hz)",
                        nextTarget, nextFreq
                    )
                }
            } else {
                centsGaugeView.updateCents(snap.centsDeviation, isMatched: false)
                statusReadoutLabel.text = String(
                    format: "🎯 Target Acquired: %@ | Error: %+.0fc (Hold: %d%%)",
                    targetName, snap.centsDeviation, percent
                )
                statusReadoutLabel.textColor = AvsTheme.auralPhosphor
            }
        } else {
            centsGaugeView.updateCents(snap.centsDeviation, isMatched: false)
            vocalFirstTrySuccess = false
            vocalHoldFrames = 0
            pitchLockStartTime = nil
            statusReadoutLabel.text = String(
                format: "Current Voice: %@ (%+.0fc) · Adjust Pitch Towards: %@ (%.1f Hz)",
                snap.noteName, snap.centsDeviation, targetName, targetFreq
            )
            statusReadoutLabel.textColor = AvsTheme.amberWarning
        }
    }
    
    // MARK: - Stage C: Closed-Loop Complete
    public func completeIntegratedDrill() {
        currentStage = .stageC_CompletedItem
        stopVisualMetronome()
        pitchEngine.stopVocalPitchCapture()
        pitchLockStartTime = nil
        vocalHoldFrames = 0
        
        stageBannerBadge.update(
            title: "CLOSED-LOOP COMPLETE · EAR & VOICE LOCKED ✓",
            ledColor: AvsTheme.pitchLockEmerald
        )
        promptLabel.text = "Closed-loop locked! Loading next drill in 1.2s..."
        statusReadoutLabel.text = "✓ Session Telemetry Persisted"
        statusReadoutLabel.textColor = AvsTheme.pitchLockEmerald
        
        if drillCompletionDelay > 0 {
            DispatchQueue.main.asyncAfter(deadline: .now() + drillCompletionDelay) { [weak self] in
                self?.loadNextIntegratedDrill()
            }
        } else {
            loadNextIntegratedDrill()
        }
    }
    
    // MARK: - Hardware Control Strip Actions
    @objc private func replayTargetAudioTapped() {
        replayCurrentDrillAudio()
    }
    
    public func replayCurrentDrillAudio() {
        let wasCapturing = pitchEngine.isCapturingMicrophone
        if wasCapturing {
            pitchEngine.stopVocalPitchCapture()
        }
        pitchEngine.playReferenceSequence(
            midiNotes: currentDrill.targetMidiSequence,
            noteDuration: 0.58,
            harmonic: currentDrill.isHarmonicPlayback
        ) { [weak self] in
            guard let self = self else { return }
            if self.currentStage == .stageB_VocalImitation {
                self.pitchEngine.startVocalPitchCapture()
            }
        }
    }
    
    @objc private func toggleDroneTapped() {
        toggleDrone()
    }
    
    public func toggleDrone() {
        let nextState = !pitchEngine.isPlayingDrone
        isDroneUserMuted = !nextState
        pitchEngine.toggleTonicDrone(rootMidi: currentDrill.rootMidi, enable: nextState)
        droneToggleButton.setTitle(nextState ? "🎻 Cello Drone: ON ●" : "🎻 Cello Drone: OFF", for: .normal)
    }
    
    // MARK: - Visual Metronome Guidance (Melody Echo Mode)
    public func startVisualMetronome(bpm: Int = 72) {
        stopVisualMetronome()
        metronomeBPM = bpm
        currentMetronomeBeat = 0
        updateMetronomeDisplay()
        metronomeReadoutLabel.isHidden = false
        
        let interval = 60.0 / Double(max(30, bpm))
        metronomeTimer = Timer.scheduledTimer(withTimeInterval: interval, repeats: true) { [weak self] _ in
            guard let self = self else { return }
            self.advanceMetronomeBeat()
        }
    }
    
    public func advanceMetronomeBeat() {
        currentMetronomeBeat = (currentMetronomeBeat + 1) % 4
        updateMetronomeDisplay()
        pulseMetronomeIndicator()
    }
    
    public func pulseMetronomeIndicator() {
        UIView.animate(withDuration: 0.08, animations: {
            self.metronomeReadoutLabel.transform = CGAffineTransform(scaleX: 1.03, y: 1.03)
        }) { _ in
            UIView.animate(withDuration: 0.12) {
                self.metronomeReadoutLabel.transform = .identity
            }
        }
    }
    
    public func stopVisualMetronome() {
        metronomeTimer?.invalidate()
        metronomeTimer = nil
        metronomeReadoutLabel.isHidden = true
    }
    
    public func updateMetronomeDisplay() {
        let dots = (0..<4).map { $0 == currentMetronomeBeat ? "●" : "○" }.joined(separator: " ")
        metronomeReadoutLabel.text = "TEMPO: \(metronomeBPM) BPM · BEAT \(dots)"
    }
}
