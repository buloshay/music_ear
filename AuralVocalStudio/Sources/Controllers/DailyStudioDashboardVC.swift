import UIKit

// MARK: - Daily Routine Step Row View
public final class AvsRoutineStepRowView: UIView {
    
    public let statusBadgeLabel = UILabel()
    public let titleLabel = UILabel()
    
    public init(status: String, statusColor: UIColor, title: String) {
        super.init(frame: .zero)
        setupView(status: status, statusColor: statusColor, title: title)
    }
    
    public required init?(coder: NSCoder) {
        fatalError("Programmatic UI Only")
    }
    
    private func setupView(status: String, statusColor: UIColor, title: String) {
        translatesAutoresizingMaskIntoConstraints = false
        backgroundColor = .clear
        
        statusBadgeLabel.translatesAutoresizingMaskIntoConstraints = false
        statusBadgeLabel.text = status
        statusBadgeLabel.font = UIFont.monospacedSystemFont(ofSize: 12, weight: .bold)
        statusBadgeLabel.textColor = statusColor
        statusBadgeLabel.setContentHuggingPriority(.required, for: .horizontal)
        statusBadgeLabel.setContentCompressionResistancePriority(.required, for: .horizontal)
        
        titleLabel.translatesAutoresizingMaskIntoConstraints = false
        titleLabel.text = title
        titleLabel.font = UIFont.systemFont(ofSize: 13, weight: .semibold)
        titleLabel.textColor = AvsTheme.textPrimary
        titleLabel.numberOfLines = 1
        
        let stack = UIStackView(arrangedSubviews: [statusBadgeLabel, titleLabel])
        stack.translatesAutoresizingMaskIntoConstraints = false
        stack.axis = .horizontal
        stack.spacing = 8
        stack.alignment = .center
        addSubview(stack)
        
        NSLayoutConstraint.activate([
            stack.topAnchor.constraint(equalTo: topAnchor),
            stack.leadingAnchor.constraint(equalTo: leadingAnchor),
            stack.trailingAnchor.constraint(equalTo: trailingAnchor),
            stack.bottomAnchor.constraint(equalTo: bottomAnchor)
        ])
    }
}

// MARK: - Module Launcher Pad Button (2x2 Grid)
public final class AvsModuleLauncherPadButton: UIButton {
    
    public let category: DrillCategory
    public let indexText: String
    public let titleText: String
    public let subtitleText: String
    public let telemetryText: String
    
    private let indexLabel = UILabel()
    private let iconImageView = UIImageView()
    private let nameLabel = UILabel()
    private let descriptionLabel = UILabel()
    private let telemetryLabelView = UILabel()
    private let feedback = UIImpactFeedbackGenerator(style: .light)
    
    public init(
        category: DrillCategory,
        index: String,
        iconName: String,
        title: String,
        subtitle: String,
        telemetry: String
    ) {
        self.category = category
        self.indexText = index
        self.titleText = title
        self.subtitleText = subtitle
        self.telemetryText = telemetry
        super.init(frame: .zero)
        setupPad(iconName: iconName)
    }
    
    public required init?(coder: NSCoder) {
        fatalError("Programmatic UI Only")
    }
    
    private func setupPad(iconName: String) {
        translatesAutoresizingMaskIntoConstraints = false
        backgroundColor = AvsTheme.rackElevatedControl
        layer.cornerRadius = 12
        layer.borderWidth = 1.2
        layer.borderColor = AvsTheme.bezelBorderStroke.cgColor
        clipsToBounds = true
        
        indexLabel.translatesAutoresizingMaskIntoConstraints = false
        indexLabel.text = indexText
        indexLabel.font = AvsTheme.moduleHeaderFont
        indexLabel.textColor = AvsTheme.textMuted
        
        let config = UIImage.SymbolConfiguration(pointSize: 14, weight: .semibold)
        iconImageView.translatesAutoresizingMaskIntoConstraints = false
        iconImageView.image = UIImage(systemName: iconName, withConfiguration: config)
        iconImageView.tintColor = AvsTheme.auralCyan
        iconImageView.contentMode = .scaleAspectFit
        
        let headerStack = UIStackView(arrangedSubviews: [indexLabel, iconImageView])
        headerStack.translatesAutoresizingMaskIntoConstraints = false
        headerStack.axis = .horizontal
        headerStack.distribution = .equalSpacing
        headerStack.alignment = .center
        
        nameLabel.translatesAutoresizingMaskIntoConstraints = false
        nameLabel.text = titleText
        nameLabel.font = UIFont.systemFont(ofSize: 15, weight: .bold)
        nameLabel.textColor = AvsTheme.textPrimary
        
        descriptionLabel.translatesAutoresizingMaskIntoConstraints = false
        descriptionLabel.text = subtitleText
        descriptionLabel.font = UIFont.systemFont(ofSize: 11, weight: .regular)
        descriptionLabel.textColor = AvsTheme.textSecondary
        descriptionLabel.numberOfLines = 2
        
        telemetryLabelView.translatesAutoresizingMaskIntoConstraints = false
        telemetryLabelView.text = telemetryText
        telemetryLabelView.font = UIFont.monospacedSystemFont(ofSize: 11, weight: .semibold)
        telemetryLabelView.textColor = AvsTheme.auralCyan
        
        let mainStack = UIStackView(arrangedSubviews: [
            headerStack,
            nameLabel,
            descriptionLabel,
            telemetryLabelView
        ])
        mainStack.translatesAutoresizingMaskIntoConstraints = false
        mainStack.axis = .vertical
        mainStack.spacing = 4
        mainStack.alignment = .leading
        mainStack.isUserInteractionEnabled = false
        addSubview(mainStack)
        
        NSLayoutConstraint.activate([
            headerStack.widthAnchor.constraint(equalTo: mainStack.widthAnchor),
            mainStack.topAnchor.constraint(equalTo: topAnchor, constant: 12),
            mainStack.leadingAnchor.constraint(equalTo: leadingAnchor, constant: 12),
            mainStack.trailingAnchor.constraint(equalTo: trailingAnchor, constant: -12),
            mainStack.bottomAnchor.constraint(lessThanOrEqualTo: bottomAnchor, constant: -10)
        ])
        
        feedback.prepare()
    }
    
    public override var isHighlighted: Bool {
        didSet {
            UIView.animate(
                withDuration: 0.12,
                delay: 0,
                usingSpringWithDamping: 0.7,
                initialSpringVelocity: 0.5,
                options: [.curveEaseInOut, .beginFromCurrentState]
            ) {
                self.transform = self.isHighlighted ? CGAffineTransform(scaleX: 0.97, y: 0.97) : .identity
                self.backgroundColor = self.isHighlighted ? AvsTheme.bezelTopHighlight : AvsTheme.rackElevatedControl
            }
            if isHighlighted {
                feedback.impactOccurred()
            }
        }
    }
}

// MARK: - DailyStudioDashboardVC (Tab 1: Studio Dashboard)
public final class DailyStudioDashboardVC: UIViewController {
    
    public let persistenceStore: AvsAcousticPersistenceStore
    
    // Component 1: Top Acoustic Telemetry Plaque
    public let telemetryPlaqueView = AvsRackPanelView()
    public let rangeTagLabel = UILabel()
    public let metricTagLabel = UILabel()
    public let recalibrateButton = UIButton(type: .system)
    
    // Component 2: Daily Closed-Loop Routine Card
    public let routineCardView = AvsRackPanelView()
    public let routineBadgeView = AvsLedBadgeView(
        title: "DAILY ROUTINE · 10-MIN CLOSED-LOOP WORKOUT",
        ledColor: AvsTheme.auralCyan
    )
    public private(set) var stepRowViews: [AvsRoutineStepRowView] = []
    public let continueRoutineButton = UIButton(type: .system)
    
    // Component 3: 2x2 Hardware Rack Grid
    public let modulesHeaderLabel = UILabel()
    public private(set) var moduleLaunchButtons: [DrillCategory: AvsModuleLauncherPadButton] = [:]
    
    private let scrollView = UIScrollView()
    private let contentView = UIView()
    
    // MARK: - Initializer
    public init(persistenceStore: AvsAcousticPersistenceStore = .shared) {
        self.persistenceStore = persistenceStore
        super.init(nibName: nil, bundle: nil)
    }
    
    public required init?(coder: NSCoder) {
        self.persistenceStore = .shared
        super.init(coder: coder)
    }
    
    // MARK: - Lifecycle
    public override func viewDidLoad() {
        super.viewDidLoad()
        title = "AURALVOCAL STUDIO"
        view.backgroundColor = AvsTheme.studioVoidBg
        
        setupNavigationAppearance()
        setupScrollView()
        setupComponent1TelemetryPlaque()
        setupComponent2DailyRoutineCard()
        setupComponent3DrillModulesGrid()
        setupConstraints()
    }
    
    public override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        updateTelemetryLabels()
    }
    
    private func setupNavigationAppearance() {
        navigationController?.navigationBar.prefersLargeTitles = false
        navigationItem.title = "AURALVOCAL STUDIO"
    }
    
    private func setupScrollView() {
        scrollView.translatesAutoresizingMaskIntoConstraints = false
        scrollView.showsVerticalScrollIndicator = false
        scrollView.alwaysBounceVertical = true
        view.addSubview(scrollView)
        
        contentView.translatesAutoresizingMaskIntoConstraints = false
        scrollView.addSubview(contentView)
    }
    
    // MARK: - Component 1: Top Acoustic Telemetry Plaque
    private func setupComponent1TelemetryPlaque() {
        telemetryPlaqueView.translatesAutoresizingMaskIntoConstraints = false
        telemetryPlaqueView.showsCornerScrews = true
        contentView.addSubview(telemetryPlaqueView)
        
        rangeTagLabel.translatesAutoresizingMaskIntoConstraints = false
        rangeTagLabel.font = UIFont.monospacedSystemFont(ofSize: 13, weight: .bold)
        rangeTagLabel.textColor = AvsTheme.auralCyan
        
        metricTagLabel.translatesAutoresizingMaskIntoConstraints = false
        metricTagLabel.font = UIFont.monospacedSystemFont(ofSize: 11, weight: .regular)
        metricTagLabel.textColor = AvsTheme.textSecondary
        
        let textStack = UIStackView(arrangedSubviews: [rangeTagLabel, metricTagLabel])
        textStack.translatesAutoresizingMaskIntoConstraints = false
        textStack.axis = .vertical
        textStack.spacing = 4
        textStack.alignment = .leading
        telemetryPlaqueView.addSubview(textStack)
        
        recalibrateButton.translatesAutoresizingMaskIntoConstraints = false
        recalibrateButton.setTitle("Recalibrate", for: .normal)
        recalibrateButton.setTitleColor(.white, for: .normal)
        recalibrateButton.titleLabel?.font = UIFont.systemFont(ofSize: 12, weight: .bold)
        recalibrateButton.backgroundColor = AvsTheme.rackElevatedControl
        recalibrateButton.layer.cornerRadius = 8
        recalibrateButton.layer.borderWidth = 1.0
        recalibrateButton.layer.borderColor = AvsTheme.bezelBorderStroke.cgColor
        recalibrateButton.addTarget(self, action: #selector(handleRecalibrateTapped), for: .touchUpInside)
        telemetryPlaqueView.addSubview(recalibrateButton)
        
        NSLayoutConstraint.activate([
            textStack.leadingAnchor.constraint(equalTo: telemetryPlaqueView.leadingAnchor, constant: 14),
            textStack.centerYAnchor.constraint(equalTo: telemetryPlaqueView.centerYAnchor),
            textStack.trailingAnchor.constraint(lessThanOrEqualTo: recalibrateButton.leadingAnchor, constant: -10),
            
            recalibrateButton.trailingAnchor.constraint(equalTo: telemetryPlaqueView.trailingAnchor, constant: -14),
            recalibrateButton.centerYAnchor.constraint(equalTo: telemetryPlaqueView.centerYAnchor),
            recalibrateButton.widthAnchor.constraint(equalToConstant: 88),
            recalibrateButton.heightAnchor.constraint(equalToConstant: 30)
        ])
    }
    
    // MARK: - Component 2: Daily Routine Card
    private func setupComponent2DailyRoutineCard() {
        routineCardView.translatesAutoresizingMaskIntoConstraints = false
        routineCardView.layer.borderColor = AvsTheme.auralCyan.withAlphaComponent(0.4).cgColor
        routineCardView.layer.borderWidth = 1.0
        routineCardView.layer.shadowColor = AvsTheme.auralCyan.cgColor
        routineCardView.layer.shadowRadius = 8.0
        routineCardView.layer.shadowOpacity = 0.25
        routineCardView.layer.shadowOffset = .zero
        contentView.addSubview(routineCardView)
        
        routineBadgeView.translatesAutoresizingMaskIntoConstraints = false
        routineCardView.addSubview(routineBadgeView)
        
        let step1 = AvsRoutineStepRowView(
            status: "[✓ DONE]",
            statusColor: AvsTheme.pitchLockedEmerald,
            title: "01. Vocal Warm-Up: 5-Tone Siren (2 min)"
        )
        let step2 = AvsRoutineStepRowView(
            status: "[● ACTIVE]",
            statusColor: AvsTheme.auralCyan,
            title: "02. Interval Construction: M3 & P5 Listen & Sing (4 min)"
        )
        let step3 = AvsRoutineStepRowView(
            status: "[○ NEXT]",
            statusColor: AvsTheme.textMuted,
            title: "03. Melodic Solfège: 4-Note Dictation & Echo (4 min)"
        )
        stepRowViews = [step1, step2, step3]
        
        let stepsStack = UIStackView(arrangedSubviews: stepRowViews)
        stepsStack.translatesAutoresizingMaskIntoConstraints = false
        stepsStack.axis = .vertical
        stepsStack.spacing = 10
        stepsStack.alignment = .fill
        routineCardView.addSubview(stepsStack)
        
        continueRoutineButton.translatesAutoresizingMaskIntoConstraints = false
        continueRoutineButton.setTitle("Continue Daily Session ->", for: .normal)
        continueRoutineButton.setTitleColor(AvsTheme.studioVoidBg, for: .normal)
        continueRoutineButton.titleLabel?.font = UIFont.systemFont(ofSize: 15, weight: .bold)
        continueRoutineButton.backgroundColor = AvsTheme.auralCyan
        continueRoutineButton.layer.cornerRadius = 10
        continueRoutineButton.layer.shadowColor = AvsTheme.auralCyan.cgColor
        continueRoutineButton.layer.shadowRadius = 6
        continueRoutineButton.layer.shadowOpacity = 0.35
        continueRoutineButton.layer.shadowOffset = .zero
        continueRoutineButton.addTarget(self, action: #selector(handleContinueDailySession), for: .touchUpInside)
        routineCardView.addSubview(continueRoutineButton)
        
        NSLayoutConstraint.activate([
            routineBadgeView.topAnchor.constraint(equalTo: routineCardView.topAnchor, constant: 14),
            routineBadgeView.leadingAnchor.constraint(equalTo: routineCardView.leadingAnchor, constant: 14),
            
            stepsStack.topAnchor.constraint(equalTo: routineBadgeView.bottomAnchor, constant: 14),
            stepsStack.leadingAnchor.constraint(equalTo: routineCardView.leadingAnchor, constant: 14),
            stepsStack.trailingAnchor.constraint(equalTo: routineCardView.trailingAnchor, constant: -14),
            
            continueRoutineButton.topAnchor.constraint(equalTo: stepsStack.bottomAnchor, constant: 16),
            continueRoutineButton.leadingAnchor.constraint(equalTo: routineCardView.leadingAnchor, constant: 14),
            continueRoutineButton.trailingAnchor.constraint(equalTo: routineCardView.trailingAnchor, constant: -14),
            continueRoutineButton.heightAnchor.constraint(equalToConstant: 46),
            continueRoutineButton.bottomAnchor.constraint(equalTo: routineCardView.bottomAnchor, constant: -14)
        ])
    }
    
    // MARK: - Component 3: 2x2 Hardware Rack Grid
    private func setupComponent3DrillModulesGrid() {
        modulesHeaderLabel.translatesAutoresizingMaskIntoConstraints = false
        modulesHeaderLabel.text = "CORE DUAL-MODE MODULES"
        modulesHeaderLabel.font = AvsTheme.moduleHeaderFont
        modulesHeaderLabel.textColor = AvsTheme.textMuted
        contentView.addSubview(modulesHeaderLabel)
        
        let intervalsBtn = AvsModuleLauncherPadButton(
            category: .intervals,
            index: "01",
            iconName: "arrow.up.and.down.and.sparkles",
            title: "INTERVALS",
            subtitle: "Identify Distance + Sing Root & Peak",
            telemetry: "Ear 91% · ±8c"
        )
        intervalsBtn.addTarget(self, action: #selector(handleModuleLauncherTapped(_:)), for: .touchUpInside)
        
        let chordsBtn = AvsModuleLauncherPadButton(
            category: .chords,
            index: "02",
            iconName: "pianokeys",
            title: "CHORDS",
            subtitle: "Identify Quality + Vocal Arpeggio",
            telemetry: "Ear 84% · ±14c"
        )
        chordsBtn.addTarget(self, action: #selector(handleModuleLauncherTapped(_:)), for: .touchUpInside)
        
        let melodyBtn = AvsModuleLauncherPadButton(
            category: .melody,
            index: "03",
            iconName: "music.quarternote.3",
            title: "MELODY",
            subtitle: "7-Key Dictation + Phrase Echo",
            telemetry: "Ear 79% · ±16c"
        )
        melodyBtn.addTarget(self, action: #selector(handleModuleLauncherTapped(_:)), for: .touchUpInside)
        
        let notesBtn = AvsModuleLauncherPadButton(
            category: .notes,
            index: "04",
            iconName: "tuningfork",
            title: "NOTES",
            subtitle: "Cello Drone + Scale Degree Lock",
            telemetry: "Ear 95% · ±6c"
        )
        notesBtn.addTarget(self, action: #selector(handleModuleLauncherTapped(_:)), for: .touchUpInside)
        
        moduleLaunchButtons[.intervals] = intervalsBtn
        moduleLaunchButtons[.chords] = chordsBtn
        moduleLaunchButtons[.melody] = melodyBtn
        moduleLaunchButtons[.notes] = notesBtn
        
        let row1 = UIStackView(arrangedSubviews: [intervalsBtn, chordsBtn])
        row1.axis = .horizontal
        row1.spacing = 12
        row1.distribution = .fillEqually
        
        let row2 = UIStackView(arrangedSubviews: [melodyBtn, notesBtn])
        row2.axis = .horizontal
        row2.spacing = 12
        row2.distribution = .fillEqually
        
        let gridStack = UIStackView(arrangedSubviews: [row1, row2])
        gridStack.translatesAutoresizingMaskIntoConstraints = false
        gridStack.axis = .vertical
        gridStack.spacing = 12
        gridStack.distribution = .fillEqually
        contentView.addSubview(gridStack)
        
        NSLayoutConstraint.activate([
            modulesHeaderLabel.topAnchor.constraint(equalTo: routineCardView.bottomAnchor, constant: 18),
            modulesHeaderLabel.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 16),
            
            gridStack.topAnchor.constraint(equalTo: modulesHeaderLabel.bottomAnchor, constant: 10),
            gridStack.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 16),
            gridStack.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -16),
            gridStack.bottomAnchor.constraint(equalTo: contentView.bottomAnchor, constant: -24),
            
            intervalsBtn.heightAnchor.constraint(equalToConstant: 100),
            chordsBtn.heightAnchor.constraint(equalToConstant: 100),
            melodyBtn.heightAnchor.constraint(equalToConstant: 100),
            notesBtn.heightAnchor.constraint(equalToConstant: 100)
        ])
    }
    
    // MARK: - Constraints
    private func setupConstraints() {
        NSLayoutConstraint.activate([
            scrollView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
            scrollView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            scrollView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            scrollView.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor),
            
            contentView.topAnchor.constraint(equalTo: scrollView.contentLayoutGuide.topAnchor),
            contentView.leadingAnchor.constraint(equalTo: scrollView.contentLayoutGuide.leadingAnchor),
            contentView.trailingAnchor.constraint(equalTo: scrollView.contentLayoutGuide.trailingAnchor),
            contentView.bottomAnchor.constraint(equalTo: scrollView.contentLayoutGuide.bottomAnchor),
            contentView.widthAnchor.constraint(equalTo: scrollView.frameLayoutGuide.widthAnchor),
            
            telemetryPlaqueView.topAnchor.constraint(equalTo: contentView.topAnchor, constant: 12),
            telemetryPlaqueView.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 16),
            telemetryPlaqueView.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -16),
            telemetryPlaqueView.heightAnchor.constraint(equalToConstant: 68),
            
            routineCardView.topAnchor.constraint(equalTo: telemetryPlaqueView.bottomAnchor, constant: 14),
            routineCardView.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 16),
            routineCardView.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -16)
        ])
    }
    
    // MARK: - Telemetry Updating
    public func updateTelemetryLabels() {
        let profile = persistenceStore.currentProfile
        let lowNote = AcousticMath.noteName(forMidi: profile.lowestMidi)
        let highNote = AcousticMath.noteName(forMidi: profile.highestMidi)
        rangeTagLabel.text = "VOCAL RANGE: \(lowNote) – \(highNote)"
        
        let records = persistenceStore.loadDiscrepancyRecords()
        let syncPct: Double
        if !records.isEmpty {
            let totalEar = records.reduce(0.0) { $0 + Double($1.earAccuracy) }
            let totalVocal = records.reduce(0.0) { $0 + Double($1.vocalAccuracy) }
            let avgEar = totalEar / Double(records.count)
            let avgVocal = totalVocal / Double(records.count)
            syncPct = (avgEar + avgVocal) / 2.0 * 100.0
        } else {
            syncPct = 88.4
        }
        metricTagLabel.text = String(format: "EAR-VOICE SYNC: %.1f%% (+2.1%%)  ·  STREAK: 12 DAYS", syncPct)
    }
    
    // MARK: - Actions
    @objc public func handleRecalibrateTapped() {
        let onboardingVC = VocalRangeOnboardingVC(persistenceStore: persistenceStore)
        onboardingVC.modalPresentationStyle = .fullScreen
        onboardingVC.onCalibrationFinished = { [weak self, weak onboardingVC] _ in
            onboardingVC?.dismiss(animated: true) {
                self?.updateTelemetryLabels()
            }
            self?.updateTelemetryLabels()
        }
        present(onboardingVC, animated: true)
    }
    
    @objc public func handleContinueDailySession() {
        let sessionVC = AuralVocalSessionVC(
            profile: persistenceStore.currentProfile,
            category: .intervals,
            persistenceStore: persistenceStore
        )
        navigationController?.pushViewController(sessionVC, animated: true)
    }
    
    @objc public func handleModuleLauncherTapped(_ sender: AvsModuleLauncherPadButton) {
        let sessionVC = AuralVocalSessionVC(
            profile: persistenceStore.currentProfile,
            category: sender.category,
            persistenceStore: persistenceStore
        )
        navigationController?.pushViewController(sessionVC, animated: true)
    }
}
