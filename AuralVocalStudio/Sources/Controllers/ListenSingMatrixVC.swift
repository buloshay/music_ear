import UIKit

/// Tab 2: Skill Matrix & Synth Modulator (Listen & Sing Matrix)
public enum MatrixPlaybackPreference: String {
    case melodic = "Melodic"
    case harmonic = "Harmonic"
}

// MARK: - Skill Node Status & Typed Model
public enum SkillNodeStatus: Equatable {
    case mastered
    case active
    case locked
    
    public var badgeTitle: String {
        switch self {
        case .mastered: return "Mastered 100% ✓"
        case .active:   return "Active"
        case .locked:   return "Locked 🔒"
        }
    }
    
    public var statusColor: UIColor {
        switch self {
        case .mastered: return AvsTheme.pitchLockEmerald
        case .active:   return AvsTheme.auralPhosphor
        case .locked:   return AvsTheme.textMuted
        }
    }
    
    public var accentBorderColor: UIColor? {
        switch self {
        case .mastered: return AvsTheme.pitchLockEmerald.withAlphaComponent(0.4)
        case .active:   return AvsTheme.auralPhosphor
        case .locked:   return nil
        }
    }
    
    public var isLocked: Bool {
        return self == .locked
    }
}

public struct SkillNodeModel: Equatable {
    public let nodeIndex: Int
    public let title: String
    public let status: SkillNodeStatus
    public let telemetry: String
    public let customButtonTitle: String?
    
    public init(
        nodeIndex: Int,
        title: String,
        status: SkillNodeStatus,
        telemetry: String,
        customButtonTitle: String? = nil
    ) {
        self.nodeIndex = nodeIndex
        self.title = title
        self.status = status
        self.telemetry = telemetry
        self.customButtonTitle = customButtonTitle
    }
    
    public var buttonTitle: String {
        if let custom = customButtonTitle {
            return custom
        }
        let formattedIndex = String(format: "Node %02d", nodeIndex)
        switch status {
        case .mastered:
            return "\(formattedIndex): Mastered 100% ✓ · Review Drill"
        case .active:
            return "\(formattedIndex): Active · Launch Drill →"
        case .locked:
            return "\(formattedIndex): Locked 🔒"
        }
    }
}

// MARK: - Obsidian Skill Progression Tree Card View
public final class AvsSkillProgressionCardView: AvsObsidianCardView {
    
    public let indexBadgeLabel = UILabel()
    public let statusBadgeLabel = UILabel()
    public let titleLabel = UILabel()
    public let telemetryLabel = UILabel()
    public let actionButton = AvsTactilePadButton(style: .standardTactile)
    
    public private(set) var model: SkillNodeModel?
    public var onActionTapped: (() -> Void)?
    
    public init(model: SkillNodeModel) {
        self.model = model
        super.init(cornerRadius: AvsTheme.cardCornerRadius)
        setupWithModel(model)
    }
    
    public convenience init(
        indexText: String,
        statusText: String,
        statusColor: UIColor,
        title: String,
        telemetry: String,
        buttonTitle: String,
        isLocked: Bool,
        accentBorderColor: UIColor? = nil
    ) {
        let status: SkillNodeStatus
        if isLocked {
            status = .locked
        } else if statusText.contains("Mastered") {
            status = .mastered
        } else {
            status = .active
        }
        let digits = indexText.components(separatedBy: CharacterSet.decimalDigits.inverted).joined()
        let idx = Int(digits) ?? 1
        let model = SkillNodeModel(
            nodeIndex: idx,
            title: title,
            status: status,
            telemetry: telemetry,
            customButtonTitle: buttonTitle
        )
        self.init(model: model)
    }
    
    public required init?(coder: NSCoder) {
        fatalError("Programmatic UI Only")
    }
    
    private func setupWithModel(_ model: SkillNodeModel) {
        if let accent = model.status.accentBorderColor {
            setAccentBorder(color: accent, width: 1.0)
        } else {
            resetBorder()
        }
        
        indexBadgeLabel.translatesAutoresizingMaskIntoConstraints = false
        indexBadgeLabel.text = String(format: "NODE %02d", model.nodeIndex)
        indexBadgeLabel.font = AvsTheme.telemetryMicroMonoFont
        indexBadgeLabel.textColor = AvsTheme.textTertiary
        
        statusBadgeLabel.translatesAutoresizingMaskIntoConstraints = false
        statusBadgeLabel.text = model.status.badgeTitle
        statusBadgeLabel.font = AvsTheme.telemetryMicroMonoFont
        statusBadgeLabel.textColor = model.status.statusColor
        statusBadgeLabel.setContentHuggingPriority(.required, for: .horizontal)
        
        let headerStack = UIStackView(arrangedSubviews: [indexBadgeLabel, statusBadgeLabel])
        headerStack.translatesAutoresizingMaskIntoConstraints = false
        headerStack.axis = .horizontal
        headerStack.distribution = .equalSpacing
        headerStack.alignment = .center
        
        titleLabel.translatesAutoresizingMaskIntoConstraints = false
        titleLabel.text = model.title
        titleLabel.font = AvsTheme.headlineFont
        titleLabel.textColor = AvsTheme.textPrimary
        titleLabel.numberOfLines = 1
        
        telemetryLabel.translatesAutoresizingMaskIntoConstraints = false
        telemetryLabel.text = model.telemetry
        telemetryLabel.font = AvsTheme.telemetryMicroMonoFont
        telemetryLabel.textColor = model.status.isLocked ? AvsTheme.textMuted : AvsTheme.textSecondary
        telemetryLabel.numberOfLines = 1
        
        actionButton.translatesAutoresizingMaskIntoConstraints = false
        actionButton.configure(title: model.buttonTitle)
        actionButton.isEnabled = !model.status.isLocked
        actionButton.addTarget(self, action: #selector(handleActionTapped), for: .touchUpInside)
        
        switch model.status {
        case .locked:
            actionButton.alpha = 0.55
            actionButton.setTitleColor(AvsTheme.textMuted, for: .disabled)
            actionButton.primaryTitleLabel.textColor = AvsTheme.textMuted
            actionButton.layer.borderWidth = 0.0
        case .active:
            actionButton.alpha = 1.0
            actionButton.primaryTitleLabel.textColor = AvsTheme.auralPhosphor
            actionButton.setTitleColor(AvsTheme.auralPhosphor, for: .normal)
            actionButton.layer.borderColor = AvsTheme.auralPhosphor.withAlphaComponent(0.6).cgColor
            actionButton.layer.borderWidth = 1.0
        case .mastered:
            actionButton.alpha = 1.0
            actionButton.primaryTitleLabel.textColor = AvsTheme.pitchLockEmerald
            actionButton.setTitleColor(AvsTheme.pitchLockEmerald, for: .normal)
            actionButton.layer.borderColor = AvsTheme.pitchLockEmerald.withAlphaComponent(0.5).cgColor
            actionButton.layer.borderWidth = 1.0
        }
        
        let contentStack = UIStackView(arrangedSubviews: [headerStack, titleLabel, telemetryLabel, actionButton])
        contentStack.translatesAutoresizingMaskIntoConstraints = false
        contentStack.axis = .vertical
        contentStack.spacing = 10
        contentStack.alignment = .fill
        contentView.addSubview(contentStack)
        
        let tapGesture = UITapGestureRecognizer(target: self, action: #selector(handleCardTapped))
        contentView.addGestureRecognizer(tapGesture)
        
        NSLayoutConstraint.activate([
            contentStack.topAnchor.constraint(equalTo: contentView.topAnchor, constant: 14),
            contentStack.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 16),
            contentStack.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -16),
            contentStack.bottomAnchor.constraint(equalTo: contentView.bottomAnchor, constant: -14),
            
            actionButton.heightAnchor.constraint(equalToConstant: 50.0)
        ])
    }
    
    @objc private func handleActionTapped() {
        guard actionButton.isEnabled else { return }
        onActionTapped?()
    }
    
    @objc private func handleCardTapped() {
        guard actionButton.isEnabled else { return }
        onActionTapped?()
    }
}

// MARK: - Main Listen & Sing Matrix View Controller
public class ListenSingMatrixVC: UIViewController {
    
    public let persistenceStore: AvsAcousticPersistenceStore
    public let pitchEngine: PitchDetectorEngine
    public private(set) var userProfile: UserAcousticProfile
    public private(set) var selectedPlaybackMode: MatrixPlaybackPreference = .melodic
    
    // MARK: - Component 1: Top Acoustic Synthesizer Engine Panel (Obsidian Card View)
    public let modulatorCardView = AvsObsidianCardView()
    public var modulatorRackView: AvsObsidianCardView { modulatorCardView }
    
    public let timbreHeaderLabel = UILabel()
    public let rangeReadoutLabel = UILabel()
    
    public let warmPianoButton = AvsTactilePadButton(style: .standardTactile)
    public let acousticGuitarButton = AvsTactilePadButton(style: .standardTactile)
    public let warmSynthPadButton = AvsTactilePadButton(style: .standardTactile)
    public private(set) lazy var timbreButtons: [AvsTactilePadButton] = [
        warmPianoButton,
        acousticGuitarButton,
        warmSynthPadButton
    ]
    
    public let playbackSegment = UISegmentedControl(items: ["Melodic", "Harmonic"])
    public let droneToggleButton = AvsTactilePadButton(style: .standardTactile)
    
    /// Synchronized segmented control retained for backward compatibility
    public let timbreSegment = UISegmentedControl(items: ["Warm Piano", "Acoustic Guitar", "Warm Synth Pad"])
    
    // MARK: - Component 2: 4-Category Segment Bar
    public let categorySegment = UISegmentedControl(items: [
        "01. Intervals",
        "02. Chords",
        "03. Melody",
        "04. Notes"
    ])
    
    // MARK: - Component 3: Skill Tree Nodes
    public let scrollView = UIScrollView()
    public let nodesStack = UIStackView()
    public private(set) var skillCards: [AvsSkillProgressionCardView] = []
    public private(set) var nodeButtons: [UIButton] = []
    
    private var isDroneActive = false
    
    // MARK: - Initializers
    public init(
        persistenceStore: AvsAcousticPersistenceStore = .shared,
        pitchEngine: PitchDetectorEngine = PitchDetectorEngine()
    ) {
        self.persistenceStore = persistenceStore
        self.pitchEngine = pitchEngine
        self.userProfile = persistenceStore.currentProfile
        super.init(nibName: nil, bundle: nil)
    }
    
    public required init?(coder: NSCoder) {
        self.persistenceStore = .shared
        self.pitchEngine = PitchDetectorEngine()
        self.userProfile = persistenceStore.currentProfile
        super.init(coder: coder)
    }
    
    // MARK: - Lifecycle
    public override func viewDidLoad() {
        super.viewDidLoad()
        title = "Skill Matrix"
        navigationItem.title = "Skill Matrix"
        view.backgroundColor = AvsTheme.obsidianVoid
        
        setupUI()
        rebuildSkillTreeNodes()
        updateProfileRangeDisplay()
        selectTimbre(pitchEngine.activeTimbre)
    }
    
    public override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        userProfile = persistenceStore.currentProfile
        updateProfileRangeDisplay()
    }
    
    public override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        if isDroneActive {
            pitchEngine.toggleTonicDrone(rootMidi: 0, enable: false)
            isDroneActive = false
            updateDroneButtonTitle()
        }
    }
    
    // MARK: - UI Layout Setup
    private func setupUI() {
        setupModulatorPanel()
        setupCategorySegment()
        setupScrollViewAndNodes()
    }
    
    private func setupModulatorPanel() {
        modulatorCardView.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(modulatorCardView)
        
        // Header Row: Title & Range Telemetry
        timbreHeaderLabel.translatesAutoresizingMaskIntoConstraints = false
        timbreHeaderLabel.text = "ACOUSTIC SYNTHESIZER ENGINE"
        timbreHeaderLabel.font = AvsTheme.subheadlineFont
        timbreHeaderLabel.textColor = AvsTheme.textSecondary
        
        rangeReadoutLabel.translatesAutoresizingMaskIntoConstraints = false
        rangeReadoutLabel.font = AvsTheme.telemetryMonoFont
        rangeReadoutLabel.textColor = AvsTheme.auralPhosphor
        rangeReadoutLabel.textAlignment = .right
        
        let headerRowStack = UIStackView(arrangedSubviews: [timbreHeaderLabel, rangeReadoutLabel])
        headerRowStack.translatesAutoresizingMaskIntoConstraints = false
        headerRowStack.axis = .horizontal
        headerRowStack.distribution = .equalSpacing
        headerRowStack.alignment = .center
        
        // Row 2: 3 Instrument Tactile Pad Buttons (>= 50pt Floor)
        warmPianoButton.translatesAutoresizingMaskIntoConstraints = false
        warmPianoButton.configure(title: "Warm Piano")
        warmPianoButton.addTarget(self, action: #selector(warmPianoTapped), for: .touchUpInside)
        
        acousticGuitarButton.translatesAutoresizingMaskIntoConstraints = false
        acousticGuitarButton.configure(title: "Acoustic Guitar")
        acousticGuitarButton.addTarget(self, action: #selector(acousticGuitarTapped), for: .touchUpInside)
        
        warmSynthPadButton.translatesAutoresizingMaskIntoConstraints = false
        warmSynthPadButton.configure(title: "Warm Synth Pad")
        warmSynthPadButton.addTarget(self, action: #selector(warmSynthPadTapped), for: .touchUpInside)
        
        let instrumentButtonsStack = UIStackView(arrangedSubviews: [
            warmPianoButton,
            acousticGuitarButton,
            warmSynthPadButton
        ])
        instrumentButtonsStack.translatesAutoresizingMaskIntoConstraints = false
        instrumentButtonsStack.axis = .horizontal
        instrumentButtonsStack.spacing = 10
        instrumentButtonsStack.distribution = .fillEqually
        instrumentButtonsStack.alignment = .fill
        
        // Row 3: Playback Mode (50pt) + Cello Tonic Drone Active Toggle (50pt)
        playbackSegment.selectedSegmentIndex = 0
        playbackSegment.selectedSegmentTintColor = AvsTheme.obsidianElevated
        playbackSegment.backgroundColor = AvsTheme.obsidianSurface
        playbackSegment.setTitleTextAttributes([
            .foregroundColor: AvsTheme.auralPhosphor,
            .font: AvsTheme.subheadlineFont
        ], for: .selected)
        playbackSegment.setTitleTextAttributes([
            .foregroundColor: AvsTheme.textMuted,
            .font: AvsTheme.subheadlineFont
        ], for: .normal)
        playbackSegment.addTarget(self, action: #selector(playbackSegmentChanged), for: .valueChanged)
        playbackSegment.translatesAutoresizingMaskIntoConstraints = false
        
        droneToggleButton.translatesAutoresizingMaskIntoConstraints = false
        droneToggleButton.configure(title: "Cello Drone: Off ○")
        droneToggleButton.addTarget(self, action: #selector(toggleDroneTapped), for: .touchUpInside)
        
        let row3Stack = UIStackView(arrangedSubviews: [playbackSegment, droneToggleButton])
        row3Stack.translatesAutoresizingMaskIntoConstraints = false
        row3Stack.axis = .horizontal
        row3Stack.spacing = 10
        row3Stack.distribution = .fillEqually
        row3Stack.alignment = .fill
        
        // Synchronized hidden segment control for test compatibility
        timbreSegment.selectedSegmentIndex = 0
        timbreSegment.addTarget(self, action: #selector(timbreSegmentChanged), for: .valueChanged)
        timbreSegment.isHidden = true
        timbreSegment.translatesAutoresizingMaskIntoConstraints = false
        
        let panelContentStack = UIStackView(arrangedSubviews: [headerRowStack, instrumentButtonsStack, row3Stack, timbreSegment])
        panelContentStack.translatesAutoresizingMaskIntoConstraints = false
        panelContentStack.axis = .vertical
        panelContentStack.spacing = 12
        panelContentStack.distribution = .fill
        panelContentStack.alignment = .fill
        modulatorCardView.contentView.addSubview(panelContentStack)
        
        NSLayoutConstraint.activate([
            modulatorCardView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 10),
            modulatorCardView.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 16),
            modulatorCardView.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -16),
            
            panelContentStack.topAnchor.constraint(equalTo: modulatorCardView.contentView.topAnchor, constant: 14),
            panelContentStack.leadingAnchor.constraint(equalTo: modulatorCardView.contentView.leadingAnchor, constant: 14),
            panelContentStack.trailingAnchor.constraint(equalTo: modulatorCardView.contentView.trailingAnchor, constant: -14),
            panelContentStack.bottomAnchor.constraint(equalTo: modulatorCardView.contentView.bottomAnchor, constant: -14),
            
            warmPianoButton.heightAnchor.constraint(equalToConstant: 50.0),
            acousticGuitarButton.heightAnchor.constraint(equalToConstant: 50.0),
            warmSynthPadButton.heightAnchor.constraint(equalToConstant: 50.0),
            
            playbackSegment.heightAnchor.constraint(equalToConstant: 50.0),
            droneToggleButton.heightAnchor.constraint(equalToConstant: 50.0)
        ])
    }
    
    private func setupCategorySegment() {
        categorySegment.selectedSegmentIndex = 0
        categorySegment.selectedSegmentTintColor = AvsTheme.obsidianElevated
        categorySegment.backgroundColor = AvsTheme.obsidianSurface
        categorySegment.setTitleTextAttributes([
            .foregroundColor: AvsTheme.auralPhosphor,
            .font: AvsTheme.subheadlineFont
        ], for: .selected)
        categorySegment.setTitleTextAttributes([
            .foregroundColor: AvsTheme.textSecondary,
            .font: AvsTheme.subheadlineFont
        ], for: .normal)
        categorySegment.addTarget(self, action: #selector(categorySegmentChanged), for: .valueChanged)
        categorySegment.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(categorySegment)
        
        NSLayoutConstraint.activate([
            categorySegment.topAnchor.constraint(equalTo: modulatorCardView.bottomAnchor, constant: 12),
            categorySegment.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 16),
            categorySegment.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -16),
            categorySegment.heightAnchor.constraint(equalToConstant: 50.0)
        ])
    }
    
    private func setupScrollViewAndNodes() {
        scrollView.translatesAutoresizingMaskIntoConstraints = false
        scrollView.showsVerticalScrollIndicator = false
        view.addSubview(scrollView)
        
        nodesStack.axis = .vertical
        nodesStack.spacing = 12
        nodesStack.translatesAutoresizingMaskIntoConstraints = false
        scrollView.addSubview(nodesStack)
        
        NSLayoutConstraint.activate([
            scrollView.topAnchor.constraint(equalTo: categorySegment.bottomAnchor, constant: 12),
            scrollView.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 16),
            scrollView.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -16),
            scrollView.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor, constant: -12),
            
            nodesStack.topAnchor.constraint(equalTo: scrollView.contentLayoutGuide.topAnchor),
            nodesStack.leadingAnchor.constraint(equalTo: scrollView.contentLayoutGuide.leadingAnchor),
            nodesStack.trailingAnchor.constraint(equalTo: scrollView.contentLayoutGuide.trailingAnchor),
            nodesStack.bottomAnchor.constraint(equalTo: scrollView.contentLayoutGuide.bottomAnchor),
            nodesStack.widthAnchor.constraint(equalTo: scrollView.frameLayoutGuide.widthAnchor)
        ])
    }
    
    // MARK: - Actions & Timbre Controls
    @objc public func playbackSegmentChanged() {
        selectedPlaybackMode = playbackSegment.selectedSegmentIndex == 1 ? .harmonic : .melodic
    }
    
    @objc private func warmPianoTapped() {
        selectTimbre(.warmElectricPiano)
    }
    
    @objc private func acousticGuitarTapped() {
        selectTimbre(.acousticGuitar)
    }
    
    @objc private func warmSynthPadTapped() {
        selectTimbre(.warmSynthPad)
    }
    
    public func selectTimbre(_ timbre: AvsSynthTimbre) {
        pitchEngine.activeTimbre = timbre
        switch timbre {
        case .warmElectricPiano:
            timbreSegment.selectedSegmentIndex = 0
        case .acousticGuitar:
            timbreSegment.selectedSegmentIndex = 1
        case .warmSynthPad:
            timbreSegment.selectedSegmentIndex = 2
        }
        updateTimbreButtonsVisualState()
    }
    
    @objc private func timbreSegmentChanged() {
        switch timbreSegment.selectedSegmentIndex {
        case 0: selectTimbre(.warmElectricPiano)
        case 1: selectTimbre(.acousticGuitar)
        case 2: selectTimbre(.warmSynthPad)
        default: break
        }
    }
    
    private func updateTimbreButtonsVisualState() {
        let active = pitchEngine.activeTimbre
        let pairs: [(AvsTactilePadButton, AvsSynthTimbre)] = [
            (warmPianoButton, .warmElectricPiano),
            (acousticGuitarButton, .acousticGuitar),
            (warmSynthPadButton, .warmSynthPad)
        ]
        
        for (button, timbre) in pairs {
            if timbre == active {
                button.layer.borderColor = AvsTheme.auralPhosphor.cgColor
                button.layer.borderWidth = 1.5
                button.backgroundColor = AvsTheme.obsidianPressed
                button.primaryTitleLabel.textColor = AvsTheme.auralPhosphor
                button.setTitleColor(AvsTheme.auralPhosphor, for: .normal)
            } else {
                button.layer.borderColor = AvsTheme.borderInnerGlow.cgColor
                button.layer.borderWidth = 0.5
                button.backgroundColor = AvsTheme.obsidianElevated
                button.primaryTitleLabel.textColor = AvsTheme.textSecondary
                button.setTitleColor(AvsTheme.textSecondary, for: .normal)
            }
        }
    }
    
    @objc private func toggleDroneTapped() {
        isDroneActive.toggle()
        pitchEngine.toggleTonicDrone(rootMidi: userProfile.lowestMidi, enable: isDroneActive)
        updateDroneButtonTitle()
    }
    
    private func updateDroneButtonTitle() {
        if isDroneActive {
            droneToggleButton.configure(title: "Cello Drone: On ●")
            droneToggleButton.primaryTitleLabel.textColor = AvsTheme.auralPhosphor
            droneToggleButton.setTitleColor(AvsTheme.auralPhosphor, for: .normal)
            droneToggleButton.layer.borderColor = AvsTheme.auralPhosphor.withAlphaComponent(0.8).cgColor
            droneToggleButton.layer.borderWidth = 1.5
            droneToggleButton.layer.shadowColor = AvsTheme.auralPhosphor.cgColor
            droneToggleButton.layer.shadowOpacity = 0.35
            droneToggleButton.layer.shadowRadius = 8.0
        } else {
            droneToggleButton.configure(title: "Cello Drone: Off ○")
            droneToggleButton.primaryTitleLabel.textColor = AvsTheme.textSecondary
            droneToggleButton.setTitleColor(AvsTheme.textSecondary, for: .normal)
            droneToggleButton.layer.borderColor = AvsTheme.borderInnerGlow.cgColor
            droneToggleButton.layer.borderWidth = 0.5
            droneToggleButton.layer.shadowOpacity = 0.0
        }
    }
    
    private func updateProfileRangeDisplay() {
        let lowName = AcousticMath.noteName(forMidi: userProfile.lowestMidi)
        let highName = AcousticMath.noteName(forMidi: userProfile.highestMidi)
        rangeReadoutLabel.text = "Range: \(lowName) – \(highName)"
    }
    
    @objc private func categorySegmentChanged() {
        rebuildSkillTreeNodes()
    }
    
    // MARK: - Skill Tree Nodes Generation
    private func nodeTemplate(forIndex index: Int, title: String) -> SkillNodeModel {
        switch index {
        case 1:
            return SkillNodeModel(
                nodeIndex: 1,
                title: title,
                status: .mastered,
                telemetry: "Ear Acc: 98% · Vocal Error: ±5c"
            )
        case 2:
            return SkillNodeModel(
                nodeIndex: 2,
                title: title,
                status: .mastered,
                telemetry: "Ear Acc: 92% · Vocal Error: ±9c"
            )
        case 3:
            return SkillNodeModel(
                nodeIndex: 3,
                title: title,
                status: .active,
                telemetry: "Active Challenge · Target Ear-Voice Sync 85%"
            )
        default:
            return SkillNodeModel(
                nodeIndex: index,
                title: title,
                status: .locked,
                telemetry: "Requires 85% Ear-Voice Sync on Node 03"
            )
        }
    }
    
    private func rebuildSkillTreeNodes() {
        nodesStack.arrangedSubviews.forEach { $0.removeFromSuperview() }
        skillCards.removeAll()
        nodeButtons.removeAll()
        
        let selectedIndex = categorySegment.selectedSegmentIndex
        let selectedCategory = DrillCategory.allCases[min(selectedIndex, DrillCategory.allCases.count - 1)]
        let descriptors = categoryDescriptors(for: selectedCategory)
        
        for (offset, descriptor) in descriptors.enumerated() {
            let model = nodeTemplate(forIndex: offset + 1, title: descriptor.title)
            let card = AvsSkillProgressionCardView(model: model)
            
            card.onActionTapped = { [weak self] in
                self?.launchSession(category: selectedCategory)
            }
            
            skillCards.append(card)
            nodeButtons.append(card.actionButton)
            nodesStack.addArrangedSubview(card)
        }
    }
    
    private struct NodeDescriptor {
        let title: String
    }
    
    private func categoryDescriptors(for category: DrillCategory) -> [NodeDescriptor] {
        switch category {
        case .intervals:
            return [
                NodeDescriptor(title: "P4, P5 & Octave Core Frame"),
                NodeDescriptor(title: "Major & Minor 3rd Polarity"),
                NodeDescriptor(title: "Tritone & Sus4 Tension"),
                NodeDescriptor(title: "6ths & 7ths Wide Leaps")
            ]
        case .chords:
            return [
                NodeDescriptor(title: "Major & Minor Triad Recognition"),
                NodeDescriptor(title: "Diminished & Augmented Colors"),
                NodeDescriptor(title: "Dominant 7th & Minor 7th Vocal Arpeggio"),
                NodeDescriptor(title: "Extended & Altered Chords")
            ]
        case .melody:
            return [
                NodeDescriptor(title: "3-Note Stepwise Diatonic Contour"),
                NodeDescriptor(title: "5-Note Pentatonic Melodic Dictation"),
                NodeDescriptor(title: "7-Key Major Scale Dictation & Echo"),
                NodeDescriptor(title: "Minor Scale & Chromatic Inflections")
            ]
        case .notes:
            return [
                NodeDescriptor(title: "Tonic & Dominant Anchor Lock"),
                NodeDescriptor(title: "Major Triad Degrees (1-3-5)"),
                NodeDescriptor(title: "Complete Diatonic Scale Degrees"),
                NodeDescriptor(title: "Non-Diatonic Tension Degrees")
            ]
        }
    }
    
    private func launchSession(category: DrillCategory) {
        let sessionVC = AuralVocalSessionVC(
            profile: userProfile,
            category: category,
            pitchEngine: pitchEngine,
            persistenceStore: persistenceStore
        )
        navigationController?.pushViewController(sessionVC, animated: true)
    }
}
