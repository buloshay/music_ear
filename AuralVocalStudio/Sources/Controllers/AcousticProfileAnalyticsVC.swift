import UIKit

// MARK: - Discrepancy Row Component
public class AvsDiscrepancyRowView: UIView {
    
    public let titleLabel = UILabel()
    public let statsLabel = UILabel()
    public let statusTagLabel = UILabel()
    public let earProgressBar = UIView()
    public let vocalProgressBar = UIView()
    
    public private(set) var earAccuracy: Float = 0.0
    public private(set) var vocalAccuracy: Float = 0.0
    
    private var earWidthConstraint: NSLayoutConstraint?
    private var vocalWidthConstraint: NSLayoutConstraint?
    private let barContainer = UIView()
    
    public init(record: AvsItemDiscrepancyRecord) {
        super.init(frame: .zero)
        setupRow(record: record)
    }
    
    public required init?(coder: NSCoder) {
        fatalError("Programmatic UI Only")
    }
    
    private func setupRow(record: AvsItemDiscrepancyRecord) {
        self.earAccuracy = record.earAccuracy
        self.vocalAccuracy = record.vocalAccuracy
        
        backgroundColor = AvsTheme.obsidianSurface
        layer.cornerRadius = AvsTheme.cornerRadiusMd
        layer.cornerCurve = .continuous
        layer.borderWidth = 0.5
        layer.borderColor = AvsTheme.borderInnerGlow.cgColor
        translatesAutoresizingMaskIntoConstraints = false
        
        titleLabel.text = record.itemTitle
        titleLabel.font = UIFont.systemFont(ofSize: 14, weight: .bold)
        titleLabel.textColor = AvsTheme.textPrimary
        titleLabel.translatesAutoresizingMaskIntoConstraints = false
        
        let earPct = Int(round(record.earAccuracy * 100))
        let vocPct = Int(round(record.vocalAccuracy * 100))
        let centsErr = Int(round(record.averageCentsError))
        statsLabel.text = "Ear: \(earPct)%  |  Sing: \(vocPct)% (±\(centsErr)c)"
        statsLabel.font = AvsTheme.telemetryMonoFont
        statsLabel.textColor = AvsTheme.textSecondary
        statsLabel.translatesAutoresizingMaskIntoConstraints = false
        
        if record.isDiscrepancySignificant {
            statusTagLabel.text = "⚠ SINGING DRIFT"
            statusTagLabel.textColor = AvsTheme.amberWarning
        } else if record.averageCentsError >= 20.0 {
            statusTagLabel.text = "🚨 NEEDS DRILL"
            statusTagLabel.textColor = AvsTheme.crimsonAlert
        } else {
            statusTagLabel.text = "✓ BALANCED"
            statusTagLabel.textColor = AvsTheme.pitchLockEmerald
        }
        statusTagLabel.font = AvsTheme.telemetryMicroMonoFont
        statusTagLabel.textAlignment = .right
        statusTagLabel.translatesAutoresizingMaskIntoConstraints = false
        
        // Mini Dual Progress Bar
        barContainer.backgroundColor = AvsTheme.obsidianElevated
        barContainer.layer.cornerRadius = 3
        barContainer.clipsToBounds = true
        barContainer.translatesAutoresizingMaskIntoConstraints = false
        
        earProgressBar.backgroundColor = AvsTheme.auralPhosphor
        earProgressBar.layer.cornerRadius = 1.5
        earProgressBar.translatesAutoresizingMaskIntoConstraints = false
        
        vocalProgressBar.backgroundColor = AvsTheme.vocalWarmth
        vocalProgressBar.layer.cornerRadius = 1.5
        vocalProgressBar.translatesAutoresizingMaskIntoConstraints = false
        
        barContainer.addSubview(earProgressBar)
        barContainer.addSubview(vocalProgressBar)
        
        addSubview(titleLabel)
        addSubview(statusTagLabel)
        addSubview(statsLabel)
        addSubview(barContainer)
        
        NSLayoutConstraint.activate([
            heightAnchor.constraint(equalToConstant: 72),
            
            titleLabel.topAnchor.constraint(equalTo: topAnchor, constant: 10),
            titleLabel.leadingAnchor.constraint(equalTo: leadingAnchor, constant: 14),
            
            statusTagLabel.centerYAnchor.constraint(equalTo: titleLabel.centerYAnchor),
            statusTagLabel.trailingAnchor.constraint(equalTo: trailingAnchor, constant: -14),
            statusTagLabel.leadingAnchor.constraint(greaterThanOrEqualTo: titleLabel.trailingAnchor, constant: 8),
            
            statsLabel.topAnchor.constraint(equalTo: titleLabel.bottomAnchor, constant: 4),
            statsLabel.leadingAnchor.constraint(equalTo: leadingAnchor, constant: 14),
            
            barContainer.topAnchor.constraint(equalTo: statsLabel.bottomAnchor, constant: 6),
            barContainer.leadingAnchor.constraint(equalTo: leadingAnchor, constant: 14),
            barContainer.trailingAnchor.constraint(equalTo: trailingAnchor, constant: -14),
            barContainer.heightAnchor.constraint(equalToConstant: 8),
            
            earProgressBar.topAnchor.constraint(equalTo: barContainer.topAnchor, constant: 1),
            earProgressBar.leadingAnchor.constraint(equalTo: barContainer.leadingAnchor, constant: 1),
            earProgressBar.heightAnchor.constraint(equalToConstant: 3),
            
            vocalProgressBar.topAnchor.constraint(equalTo: earProgressBar.bottomAnchor, constant: 1),
            vocalProgressBar.leadingAnchor.constraint(equalTo: barContainer.leadingAnchor, constant: 1),
            vocalProgressBar.heightAnchor.constraint(equalToConstant: 3)
        ])
        
        let earMult = CGFloat(max(0.02, min(1.0, record.earAccuracy)))
        let vocMult = CGFloat(max(0.02, min(1.0, record.vocalAccuracy)))
        
        earWidthConstraint = earProgressBar.widthAnchor.constraint(
            equalTo: barContainer.widthAnchor,
            multiplier: earMult,
            constant: -2
        )
        vocalWidthConstraint = vocalProgressBar.widthAnchor.constraint(
            equalTo: barContainer.widthAnchor,
            multiplier: vocMult,
            constant: -2
        )
        
        earWidthConstraint?.isActive = true
        vocalWidthConstraint?.isActive = true
    }
}

// MARK: - Tab 4: Acoustic Profile & Weakness Analytics
public class AcousticProfileAnalyticsVC: UIViewController {
    
    public let persistenceStore: AvsAcousticPersistenceStore
    
    // MARK: - Component 1: Dual KPI Summary Cards
    public let earKpiCard = AvsObsidianCardView()
    public let earKpiTitleLabel = UILabel()
    public let earKpiValueLabel = UILabel()
    
    public let vocalKpiCard = AvsObsidianCardView()
    public let vocalKpiTitleLabel = UILabel()
    public let vocalKpiValueLabel = UILabel()
    
    // MARK: - Component 2: Formatted Diagnostic Finding Card
    public let diagnosticCardView = AvsObsidianCardView()
    public let diagnosticTitleLabel = UILabel()
    public let diagnosticBodyLabel = UILabel()
    
    // MARK: - Component 3: Ear vs. Voice Discrepancy Matrix
    public let matrixHeaderLabel = UILabel()
    public let scrollView = UIScrollView()
    public let matrixStackView = UIStackView()
    public private(set) var discrepancyRowViews: [AvsDiscrepancyRowView] = []
    
    // MARK: - Component 4: 54pt Remediation Primary CTA
    public let remediationButton = AvsTactilePadButton(style: .primaryWorkout)
    
    // MARK: - Initializers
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
        title = "Acoustic Profile"
        navigationItem.title = "Acoustic Profile"
        view.backgroundColor = AvsTheme.obsidianVoid
        
        setupUI()
        reloadMatrixData()
    }
    
    public override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        reloadMatrixData()
    }
    
    // MARK: - UI Layout Setup
    private func setupUI() {
        setupKpiCards()
        setupDiagnosticCard()
        setupMatrixHeaderAndScroll()
        setupRemediationButton()
    }
    
    private func setupKpiCards() {
        earKpiCard.translatesAutoresizingMaskIntoConstraints = false
        vocalKpiCard.translatesAutoresizingMaskIntoConstraints = false
        
        earKpiTitleLabel.text = "PERCEPTUAL ACCURACY"
        earKpiTitleLabel.font = AvsTheme.telemetryMicroMonoFont
        earKpiTitleLabel.textColor = AvsTheme.textSecondary
        earKpiTitleLabel.translatesAutoresizingMaskIntoConstraints = false
        
        earKpiValueLabel.font = UIFont.monospacedSystemFont(ofSize: 26, weight: .heavy)
        earKpiValueLabel.textColor = AvsTheme.auralPhosphor
        earKpiValueLabel.text = "--%"
        earKpiValueLabel.translatesAutoresizingMaskIntoConstraints = false
        
        let earStack = UIStackView(arrangedSubviews: [earKpiTitleLabel, earKpiValueLabel])
        earStack.axis = .vertical
        earStack.spacing = 6
        earStack.alignment = .leading
        earStack.translatesAutoresizingMaskIntoConstraints = false
        earKpiCard.contentView.addSubview(earStack)
        
        vocalKpiTitleLabel.text = "VOCAL HIT ACCURACY"
        vocalKpiTitleLabel.font = AvsTheme.telemetryMicroMonoFont
        vocalKpiTitleLabel.textColor = AvsTheme.textSecondary
        vocalKpiTitleLabel.translatesAutoresizingMaskIntoConstraints = false
        
        vocalKpiValueLabel.font = UIFont.monospacedSystemFont(ofSize: 26, weight: .heavy)
        vocalKpiValueLabel.textColor = AvsTheme.vocalWarmth
        vocalKpiValueLabel.text = "--%"
        vocalKpiValueLabel.translatesAutoresizingMaskIntoConstraints = false
        
        let vocalStack = UIStackView(arrangedSubviews: [vocalKpiTitleLabel, vocalKpiValueLabel])
        vocalStack.axis = .vertical
        vocalStack.spacing = 6
        vocalStack.alignment = .leading
        vocalStack.translatesAutoresizingMaskIntoConstraints = false
        vocalKpiCard.contentView.addSubview(vocalStack)
        
        let cardsStack = UIStackView(arrangedSubviews: [earKpiCard, vocalKpiCard])
        cardsStack.axis = .horizontal
        cardsStack.spacing = 12
        cardsStack.distribution = .fillEqually
        cardsStack.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(cardsStack)
        
        NSLayoutConstraint.activate([
            cardsStack.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 10),
            cardsStack.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 16),
            cardsStack.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -16),
            cardsStack.heightAnchor.constraint(equalToConstant: 82),
            
            earStack.centerYAnchor.constraint(equalTo: earKpiCard.contentView.centerYAnchor),
            earStack.leadingAnchor.constraint(equalTo: earKpiCard.contentView.leadingAnchor, constant: 16),
            earStack.trailingAnchor.constraint(equalTo: earKpiCard.contentView.trailingAnchor, constant: -10),
            
            vocalStack.centerYAnchor.constraint(equalTo: vocalKpiCard.contentView.centerYAnchor),
            vocalStack.leadingAnchor.constraint(equalTo: vocalKpiCard.contentView.leadingAnchor, constant: 16),
            vocalStack.trailingAnchor.constraint(equalTo: vocalKpiCard.contentView.trailingAnchor, constant: -10)
        ])
    }
    
    private func setupDiagnosticCard() {
        diagnosticCardView.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(diagnosticCardView)
        
        diagnosticTitleLabel.text = "DIAGNOSTIC TELEMETRY"
        diagnosticTitleLabel.font = AvsTheme.telemetryMicroMonoFont
        diagnosticTitleLabel.textColor = AvsTheme.auralPhosphor
        diagnosticTitleLabel.translatesAutoresizingMaskIntoConstraints = false
        
        diagnosticBodyLabel.font = AvsTheme.subheadlineFont
        diagnosticBodyLabel.textColor = AvsTheme.textPrimary
        diagnosticBodyLabel.numberOfLines = 0
        diagnosticBodyLabel.translatesAutoresizingMaskIntoConstraints = false
        
        let diagnosticStack = UIStackView(arrangedSubviews: [diagnosticTitleLabel, diagnosticBodyLabel])
        diagnosticStack.axis = .vertical
        diagnosticStack.spacing = 6
        diagnosticStack.alignment = .leading
        diagnosticStack.translatesAutoresizingMaskIntoConstraints = false
        diagnosticCardView.contentView.addSubview(diagnosticStack)
        
        NSLayoutConstraint.activate([
            diagnosticCardView.topAnchor.constraint(equalTo: earKpiCard.bottomAnchor, constant: 10),
            diagnosticCardView.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 16),
            diagnosticCardView.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -16),
            
            diagnosticStack.topAnchor.constraint(equalTo: diagnosticCardView.contentView.topAnchor, constant: 12),
            diagnosticStack.leadingAnchor.constraint(equalTo: diagnosticCardView.contentView.leadingAnchor, constant: 16),
            diagnosticStack.trailingAnchor.constraint(equalTo: diagnosticCardView.contentView.trailingAnchor, constant: -16),
            diagnosticStack.bottomAnchor.constraint(equalTo: diagnosticCardView.contentView.bottomAnchor, constant: -12)
        ])
    }
    
    private func setupMatrixHeaderAndScroll() {
        matrixHeaderLabel.text = "EAR VS. VOICE DISCREPANCY MATRIX"
        matrixHeaderLabel.font = AvsTheme.subheadlineFont
        matrixHeaderLabel.textColor = AvsTheme.textSecondary
        matrixHeaderLabel.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(matrixHeaderLabel)
        
        scrollView.translatesAutoresizingMaskIntoConstraints = false
        scrollView.showsVerticalScrollIndicator = false
        view.addSubview(scrollView)
        
        matrixStackView.axis = .vertical
        matrixStackView.spacing = 8
        matrixStackView.translatesAutoresizingMaskIntoConstraints = false
        scrollView.addSubview(matrixStackView)
        
        NSLayoutConstraint.activate([
            matrixHeaderLabel.topAnchor.constraint(equalTo: diagnosticCardView.bottomAnchor, constant: 14),
            matrixHeaderLabel.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 18),
            matrixHeaderLabel.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -18),
            
            scrollView.topAnchor.constraint(equalTo: matrixHeaderLabel.bottomAnchor, constant: 8),
            scrollView.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 16),
            scrollView.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -16),
            
            matrixStackView.topAnchor.constraint(equalTo: scrollView.contentLayoutGuide.topAnchor),
            matrixStackView.leadingAnchor.constraint(equalTo: scrollView.contentLayoutGuide.leadingAnchor),
            matrixStackView.trailingAnchor.constraint(equalTo: scrollView.contentLayoutGuide.trailingAnchor),
            matrixStackView.bottomAnchor.constraint(equalTo: scrollView.contentLayoutGuide.bottomAnchor),
            matrixStackView.widthAnchor.constraint(equalTo: scrollView.frameLayoutGuide.widthAnchor)
        ])
    }
    
    private func setupRemediationButton() {
        remediationButton.setTitle("Launch 5-Min Remediation Drill →", for: .normal)
        remediationButton.addTarget(self, action: #selector(launchWeaknessDrill), for: .touchUpInside)
        remediationButton.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(remediationButton)
        
        let heightConstraint = remediationButton.heightAnchor.constraint(equalToConstant: 54)
        
        NSLayoutConstraint.activate([
            scrollView.bottomAnchor.constraint(equalTo: remediationButton.topAnchor, constant: -12),
            
            remediationButton.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor, constant: -16),
            remediationButton.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 16),
            remediationButton.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -16),
            heightConstraint
        ])
    }
    
    // MARK: - Data Reload
    public func reloadMatrixData() {
        let records = persistenceStore.loadDiscrepancyRecords()
        
        // Update KPI Cards and Diagnostic Finding
        if !records.isEmpty {
            let avgEar = records.map { $0.earAccuracy }.reduce(0, +) / Float(records.count)
            let avgVoc = records.map { $0.vocalAccuracy }.reduce(0, +) / Float(records.count)
            let avgCents = records.map { $0.averageCentsError }.reduce(0, +) / Float(records.count)
            let maxGap = records.map { $0.discrepancyGap }.max() ?? 0.0
            let avgGap = Double(avgEar - avgVoc)
            
            earKpiValueLabel.text = String(format: "%.1f%%", avgEar * 100)
            vocalKpiValueLabel.text = String(format: "%.1f%%", avgVoc * 100)
            
            if maxGap >= 0.18 || avgGap >= 0.15 {
                let displayGap = Int(round(max(avgGap, maxGap) * 100))
                diagnosticTitleLabel.text = "AUDIATION LEAD DETECTED"
                diagnosticTitleLabel.textColor = AvsTheme.amberWarning
                diagnosticBodyLabel.text = "Audiation Lead: Ear recognition outperforms vocal reproduction by \(displayGap)%. Vocal motor coordination requires targeted pitch anchoring."
            } else if avgCents >= 20.0 || records.contains(where: { $0.averageCentsError >= 20.0 }) {
                diagnosticTitleLabel.text = "INTONATION ALERT"
                diagnosticTitleLabel.textColor = AvsTheme.crimsonAlert
                diagnosticBodyLabel.text = "Intonation Alert: High microtonal drift detected. Practice sustained pitch holding with Cello Tonic Drone."
            } else {
                diagnosticTitleLabel.text = "ACOUSTIC EQUILIBRIUM"
                diagnosticTitleLabel.textColor = AvsTheme.pitchLockEmerald
                diagnosticBodyLabel.text = "Acoustic Equilibrium: Auditory comprehension and vocal reproduction are harmoniously aligned."
            }
        } else {
            earKpiValueLabel.text = "--%"
            vocalKpiValueLabel.text = "--%"
            diagnosticTitleLabel.text = "DIAGNOSTIC TELEMETRY"
            diagnosticTitleLabel.textColor = AvsTheme.auralPhosphor
            diagnosticBodyLabel.text = "No telemetry recorded yet. Complete daily drills to analyze your acoustic profile."
        }
        
        // Rebuild Matrix Rows
        matrixStackView.arrangedSubviews.forEach { $0.removeFromSuperview() }
        discrepancyRowViews.removeAll()
        
        for record in records {
            let row = AvsDiscrepancyRowView(record: record)
            discrepancyRowViews.append(row)
            matrixStackView.addArrangedSubview(row)
        }
    }
    
    // MARK: - Actions
    @objc public func launchWeaknessDrill() {
        let records = persistenceStore.loadDiscrepancyRecords()
        
        // Identify the diagnosed weakest item (highest discrepancy gap or lowest vocal hit accuracy)
        var worstRecord = records.first
        var maxDiscrepancy: Double = -1.0
        
        for record in records {
            let gap = record.discrepancyGap
            if gap > maxDiscrepancy {
                maxDiscrepancy = gap
                worstRecord = record
            }
        }
        
        let targetCategory = worstRecord?.resolvedCategory ?? .intervals
        let sessionVC = AuralVocalSessionVC(
            profile: persistenceStore.currentProfile,
            category: targetCategory,
            targetItemTitle: worstRecord?.itemTitle,
            persistenceStore: persistenceStore
        )
        navigationController?.pushViewController(sessionVC, animated: true)
    }
}
