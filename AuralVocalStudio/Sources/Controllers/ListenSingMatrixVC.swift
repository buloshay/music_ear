import UIKit

/// Tab 2: Skill Matrix & Synth Modulator (Listen & Sing Matrix)
public enum MatrixPlaybackPreference: String {
    case melodic = "Melodic"
    case harmonic = "Harmonic"
}

public class ListenSingMatrixVC: UIViewController {
    
    public let persistenceStore: AvsAcousticPersistenceStore
    public let pitchEngine: PitchDetectorEngine
    public private(set) var userProfile: UserAcousticProfile
    public private(set) var selectedPlaybackMode: MatrixPlaybackPreference = .melodic
    
    // MARK: - Component 1: Top Synth & Acoustic Modulator Rack
    public let modulatorRackView = AvsRackPanelView()
    public let timbreSegment = UISegmentedControl(items: ["Warm EP", "Acoustic Git", "Synth Pad"])
    public let playbackSegment = UISegmentedControl(items: ["Melodic", "Harmonic"])
    public let droneToggleButton = UIButton(type: .system)
    public let rangeReadoutLabel = UILabel()
    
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
        title = "LISTEN & SING MATRIX"
        view.backgroundColor = AvsTheme.studioVoidBg
        
        setupUI()
        rebuildSkillTreeNodes()
        updateProfileRangeDisplay()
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
        setupModulatorRack()
        setupCategorySegment()
        setupScrollViewAndNodes()
    }
    
    private func setupModulatorRack() {
        modulatorRackView.translatesAutoresizingMaskIntoConstraints = false
        modulatorRackView.showsCornerScrews = true
        view.addSubview(modulatorRackView)
        
        // Row 1: Timbre selector
        let timbreTitle = UILabel()
        timbreTitle.text = "TIMBRE:"
        timbreTitle.font = AvsTheme.moduleHeaderFont
        timbreTitle.textColor = AvsTheme.textSecondary
        timbreTitle.translatesAutoresizingMaskIntoConstraints = false
        
        timbreSegment.selectedSegmentIndex = 0
        timbreSegment.selectedSegmentTintColor = AvsTheme.auralCyan
        timbreSegment.setTitleTextAttributes([
            .foregroundColor: UIColor.black,
            .font: UIFont.systemFont(ofSize: 11, weight: .bold)
        ], for: .selected)
        timbreSegment.setTitleTextAttributes([
            .foregroundColor: AvsTheme.textSecondary,
            .font: UIFont.systemFont(ofSize: 11, weight: .medium)
        ], for: .normal)
        timbreSegment.addTarget(self, action: #selector(timbreChanged), for: .valueChanged)
        timbreSegment.translatesAutoresizingMaskIntoConstraints = false
        
        let row1Stack = UIStackView(arrangedSubviews: [timbreTitle, timbreSegment])
        row1Stack.axis = .horizontal
        row1Stack.spacing = 8
        row1Stack.alignment = .center
        row1Stack.translatesAutoresizingMaskIntoConstraints = false
        
        // Row 2: Playback mode + Cello Drone + Range
        playbackSegment.selectedSegmentIndex = 0
        playbackSegment.selectedSegmentTintColor = AvsTheme.rackElevatedControl
        playbackSegment.setTitleTextAttributes([
            .foregroundColor: AvsTheme.auralCyan,
            .font: UIFont.systemFont(ofSize: 10, weight: .bold)
        ], for: .selected)
        playbackSegment.setTitleTextAttributes([
            .foregroundColor: AvsTheme.textMuted,
            .font: UIFont.systemFont(ofSize: 10, weight: .medium)
        ], for: .normal)
        playbackSegment.addTarget(self, action: #selector(playbackSegmentChanged), for: .valueChanged)
        playbackSegment.translatesAutoresizingMaskIntoConstraints = false
        
        droneToggleButton.setTitle("CELLO DRONE: OFF ○", for: .normal)
        droneToggleButton.titleLabel?.font = AvsTheme.telemetryMonoFont
        droneToggleButton.setTitleColor(AvsTheme.textSecondary, for: .normal)
        droneToggleButton.backgroundColor = AvsTheme.rackElevatedControl
        droneToggleButton.layer.cornerRadius = 6
        droneToggleButton.layer.borderWidth = 1.0
        droneToggleButton.layer.borderColor = AvsTheme.bezelBorderStroke.cgColor
        droneToggleButton.contentEdgeInsets = UIEdgeInsets(top: 4, left: 8, bottom: 4, right: 8)
        droneToggleButton.addTarget(self, action: #selector(toggleDroneTapped), for: .touchUpInside)
        droneToggleButton.translatesAutoresizingMaskIntoConstraints = false
        
        rangeReadoutLabel.font = AvsTheme.telemetryMonoFont
        rangeReadoutLabel.textColor = AvsTheme.auralCyan
        rangeReadoutLabel.textAlignment = .right
        rangeReadoutLabel.translatesAutoresizingMaskIntoConstraints = false
        
        let row2Stack = UIStackView(arrangedSubviews: [playbackSegment, droneToggleButton, rangeReadoutLabel])
        row2Stack.axis = .horizontal
        row2Stack.spacing = 8
        row2Stack.distribution = .equalSpacing
        row2Stack.alignment = .center
        row2Stack.translatesAutoresizingMaskIntoConstraints = false
        
        let rackContentStack = UIStackView(arrangedSubviews: [row1Stack, row2Stack])
        rackContentStack.axis = .vertical
        rackContentStack.spacing = 10
        rackContentStack.distribution = .fillEqually
        rackContentStack.translatesAutoresizingMaskIntoConstraints = false
        modulatorRackView.addSubview(rackContentStack)
        
        NSLayoutConstraint.activate([
            modulatorRackView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 10),
            modulatorRackView.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 16),
            modulatorRackView.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -16),
            modulatorRackView.heightAnchor.constraint(equalToConstant: 86),
            
            rackContentStack.topAnchor.constraint(equalTo: modulatorRackView.topAnchor, constant: 10),
            rackContentStack.leadingAnchor.constraint(equalTo: modulatorRackView.leadingAnchor, constant: 14),
            rackContentStack.trailingAnchor.constraint(equalTo: modulatorRackView.trailingAnchor, constant: -14),
            rackContentStack.bottomAnchor.constraint(equalTo: modulatorRackView.bottomAnchor, constant: -10)
        ])
    }
    
    private func setupCategorySegment() {
        categorySegment.selectedSegmentIndex = 0
        categorySegment.selectedSegmentTintColor = AvsTheme.auralCyan
        categorySegment.setTitleTextAttributes([
            .foregroundColor: UIColor.black,
            .font: UIFont.systemFont(ofSize: 12, weight: .bold)
        ], for: .selected)
        categorySegment.setTitleTextAttributes([
            .foregroundColor: AvsTheme.textSecondary,
            .font: UIFont.systemFont(ofSize: 12, weight: .medium)
        ], for: .normal)
        categorySegment.addTarget(self, action: #selector(categorySegmentChanged), for: .valueChanged)
        categorySegment.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(categorySegment)
        
        NSLayoutConstraint.activate([
            categorySegment.topAnchor.constraint(equalTo: modulatorRackView.bottomAnchor, constant: 14),
            categorySegment.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 16),
            categorySegment.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -16),
            categorySegment.heightAnchor.constraint(equalToConstant: 38)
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
            scrollView.topAnchor.constraint(equalTo: categorySegment.bottomAnchor, constant: 14),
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
    
    // MARK: - Actions & Updates
    @objc public func playbackSegmentChanged() {
        selectedPlaybackMode = playbackSegment.selectedSegmentIndex == 1 ? .harmonic : .melodic
    }
    
    @objc private func timbreChanged() {
        switch timbreSegment.selectedSegmentIndex {
        case 0: pitchEngine.activeTimbre = .warmElectricPiano
        case 1: pitchEngine.activeTimbre = .acousticGuitar
        case 2: pitchEngine.activeTimbre = .warmSynthPad
        default: break
        }
    }
    
    @objc private func toggleDroneTapped() {
        isDroneActive.toggle()
        pitchEngine.toggleTonicDrone(rootMidi: userProfile.lowestMidi, enable: isDroneActive)
        updateDroneButtonTitle()
    }
    
    private func updateDroneButtonTitle() {
        if isDroneActive {
            droneToggleButton.setTitle("CELLO DRONE: ON ●", for: .normal)
            droneToggleButton.setTitleColor(AvsTheme.pitchLockedEmerald, for: .normal)
            droneToggleButton.layer.borderColor = AvsTheme.pitchLockedEmerald.withAlphaComponent(0.6).cgColor
        } else {
            droneToggleButton.setTitle("CELLO DRONE: OFF ○", for: .normal)
            droneToggleButton.setTitleColor(AvsTheme.textSecondary, for: .normal)
            droneToggleButton.layer.borderColor = AvsTheme.bezelBorderStroke.cgColor
        }
    }
    
    private func updateProfileRangeDisplay() {
        let lowName = AcousticMath.noteName(forMidi: userProfile.lowestMidi)
        let highName = AcousticMath.noteName(forMidi: userProfile.highestMidi)
        rangeReadoutLabel.text = "RANGE: \(lowName)–\(highName)"
    }
    
    @objc private func categorySegmentChanged() {
        rebuildSkillTreeNodes()
    }
    
    // MARK: - Skill Tree Nodes Generation
    private func rebuildSkillTreeNodes() {
        nodesStack.arrangedSubviews.forEach { $0.removeFromSuperview() }
        nodeButtons.removeAll()
        
        let selectedIndex = categorySegment.selectedSegmentIndex
        let selectedCategory = DrillCategory.allCases[min(selectedIndex, DrillCategory.allCases.count - 1)]
        
        let descriptors = categoryDescriptors(for: selectedCategory)
        
        for (idx, descriptor) in descriptors.enumerated() {
            let button = UIButton(type: .system)
            button.titleLabel?.numberOfLines = 2
            button.contentHorizontalAlignment = .left
            button.contentEdgeInsets = UIEdgeInsets(top: 14, left: 16, bottom: 14, right: 16)
            button.layer.cornerRadius = 12
            button.layer.borderWidth = 1.2
            button.translatesAutoresizingMaskIntoConstraints = false
            
            if idx == 0 {
                // Node 01: Passed
                let fullTitle = "★ NODE 01 · PASSED — \(descriptor.title)\nEar Acc: 98%  |  Vocal Error: ±5c"
                button.setTitle(fullTitle, for: .normal)
                button.setAttributedTitle(createNodeAttributedText(
                    title: fullTitle,
                    accentColor: AvsTheme.pitchLockedEmerald
                ), for: .normal)
                button.backgroundColor = AvsTheme.rackChassisSurface
                button.layer.borderColor = AvsTheme.pitchLockedEmerald.withAlphaComponent(0.8).cgColor
                button.isEnabled = true
                button.addAction(UIAction { [weak self] _ in
                    self?.launchSession(category: selectedCategory)
                }, for: .touchUpInside)
            } else if idx == 1 {
                // Node 02: Passed
                let fullTitle = "★ NODE 02 · PASSED — \(descriptor.title)\nEar Acc: 92%  |  Vocal Error: ±9c"
                button.setTitle(fullTitle, for: .normal)
                button.setAttributedTitle(createNodeAttributedText(
                    title: fullTitle,
                    accentColor: AvsTheme.pitchLockedEmerald
                ), for: .normal)
                button.backgroundColor = AvsTheme.rackChassisSurface
                button.layer.borderColor = AvsTheme.pitchLockedEmerald.withAlphaComponent(0.8).cgColor
                button.isEnabled = true
                button.addAction(UIAction { [weak self] _ in
                    self?.launchSession(category: selectedCategory)
                }, for: .touchUpInside)
            } else if idx == 2 {
                // Node 03: Active Challenge
                let fullTitle = "● NODE 03 · ACTIVE CHALLENGE — \(descriptor.title)\n[ 🎯 Launch Closed-Loop Drill -> ]"
                button.setTitle(fullTitle, for: .normal)
                button.setAttributedTitle(createNodeAttributedText(
                    title: fullTitle,
                    accentColor: AvsTheme.auralCyan
                ), for: .normal)
                button.backgroundColor = UIColor(red: 26.0 / 255.0, green: 40.0 / 255.0, blue: 60.0 / 255.0, alpha: 1.0)
                button.layer.borderColor = AvsTheme.auralCyan.cgColor
                button.isEnabled = true
                button.addAction(UIAction { [weak self] _ in
                    self?.launchSession(category: selectedCategory)
                }, for: .touchUpInside)
            } else {
                // Node 04: Locked
                let fullTitle = "🔒 NODE 04 · LOCKED — \(descriptor.title)\nRequires 85% Ear-Voice Sync on Node 03"
                button.setTitle(fullTitle, for: .normal)
                button.setAttributedTitle(createNodeAttributedText(
                    title: fullTitle,
                    accentColor: AvsTheme.textMuted
                ), for: .normal)
                button.backgroundColor = UIColor(white: 0.08, alpha: 1.0)
                button.layer.borderColor = AvsTheme.bezelBorderStroke.cgColor
                button.isEnabled = false
            }
            
            nodeButtons.append(button)
            nodesStack.addArrangedSubview(button)
        }
    }
    
    private func createNodeAttributedText(title: String, accentColor: UIColor) -> NSAttributedString {
        let lines = title.components(separatedBy: "\n")
        let firstLine = lines.first ?? ""
        let secondLine = lines.count > 1 ? lines[1] : ""
        
        let attr = NSMutableAttributedString(
            string: firstLine + "\n",
            attributes: [
                .font: UIFont.monospacedSystemFont(ofSize: 13, weight: .bold),
                .foregroundColor: accentColor
            ]
        )
        attr.append(NSAttributedString(
            string: secondLine,
            attributes: [
                .font: UIFont.monospacedSystemFont(ofSize: 11, weight: .medium),
                .foregroundColor: accentColor == AvsTheme.textMuted ? AvsTheme.textMuted : AvsTheme.textSecondary
            ]
        ))
        return attr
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
