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
        
        backgroundColor = AvsTheme.rackChassisSurface
        layer.cornerRadius = 10
        layer.borderWidth = 1.0
        layer.borderColor = AvsTheme.bezelBorderStroke.cgColor
        translatesAutoresizingMaskIntoConstraints = false
        
        titleLabel.text = record.itemTitle
        titleLabel.font = UIFont.systemFont(ofSize: 14, weight: .bold)
        titleLabel.textColor = AvsTheme.textPrimary
        titleLabel.translatesAutoresizingMaskIntoConstraints = false
        
        let earPct = Int(round(record.earAccuracy * 100))
        let vocPct = Int(round(record.vocalAccuracy * 100))
        let centsErr = Int(round(record.averageCentsError))
        statsLabel.text = "Ear: \(earPct)%  |  Vocal: \(vocPct)% (±\(centsErr)c)"
        statsLabel.font = AvsTheme.telemetryMonoFont
        statsLabel.textColor = AvsTheme.textSecondary
        statsLabel.translatesAutoresizingMaskIntoConstraints = false
        
        let isGap = (record.earAccuracy - record.vocalAccuracy) >= 0.18
        if isGap {
            statusTagLabel.text = "⚠ Ear > Voice Gap"
            statusTagLabel.textColor = AvsTheme.amberWarning
        } else if record.averageCentsError >= 20.0 {
            statusTagLabel.text = "🚨 NEEDS DRILL"
            statusTagLabel.textColor = AvsTheme.crimsonError
        } else {
            statusTagLabel.text = "✓ BALANCED"
            statusTagLabel.textColor = AvsTheme.pitchLockedEmerald
        }
        statusTagLabel.font = UIFont.monospacedSystemFont(ofSize: 11, weight: .bold)
        statusTagLabel.textAlignment = .right
        statusTagLabel.translatesAutoresizingMaskIntoConstraints = false
        
        // Mini Dual Progress Bar
        barContainer.backgroundColor = AvsTheme.rackElevatedControl
        barContainer.layer.cornerRadius = 3
        barContainer.clipsToBounds = true
        barContainer.translatesAutoresizingMaskIntoConstraints = false
        
        earProgressBar.backgroundColor = AvsTheme.auralCyan
        earProgressBar.layer.cornerRadius = 1.5
        earProgressBar.translatesAutoresizingMaskIntoConstraints = false
        
        vocalProgressBar.backgroundColor = AvsTheme.vocalCoral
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
    public let earKpiCard = AvsRackPanelView()
    public let earKpiValueLabel = UILabel()
    public let vocalKpiCard = AvsRackPanelView()
    public let vocalKpiValueLabel = UILabel()
    
    // MARK: - Component 2: Ear vs. Voice Discrepancy Matrix
    public let matrixHeaderLabel = UILabel()
    public let scrollView = UIScrollView()
    public let matrixStackView = UIStackView()
    public private(set) var discrepancyRowViews: [AvsDiscrepancyRowView] = []
    
    // MARK: - Component 3: Remediation CTA
    public let remediationButton = UIButton(type: .system)
    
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
        title = "ACOUSTIC PROFILE"
        view.backgroundColor = AvsTheme.studioVoidBg
        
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
        setupMatrixHeaderAndScroll()
        setupRemediationButton()
    }
    
    private func setupKpiCards() {
        earKpiCard.showsCornerScrews = false
        earKpiCard.translatesAutoresizingMaskIntoConstraints = false
        
        vocalKpiCard.showsCornerScrews = false
        vocalKpiCard.translatesAutoresizingMaskIntoConstraints = false
        
        let earTitle = UILabel()
        earTitle.text = "EAR RECOGNITION"
        earTitle.font = AvsTheme.moduleHeaderFont
        earTitle.textColor = AvsTheme.textSecondary
        earTitle.translatesAutoresizingMaskIntoConstraints = false
        
        earKpiValueLabel.font = UIFont.monospacedSystemFont(ofSize: 26, weight: .heavy)
        earKpiValueLabel.textColor = AvsTheme.auralCyan
        earKpiValueLabel.text = "--%"
        earKpiValueLabel.translatesAutoresizingMaskIntoConstraints = false
        
        let earStack = UIStackView(arrangedSubviews: [earTitle, earKpiValueLabel])
        earStack.axis = .vertical
        earStack.spacing = 6
        earStack.alignment = .leading
        earStack.translatesAutoresizingMaskIntoConstraints = false
        earKpiCard.addSubview(earStack)
        
        let vocalTitle = UILabel()
        vocalTitle.text = "VOCAL 1ST-TRY HIT"
        vocalTitle.font = AvsTheme.moduleHeaderFont
        vocalTitle.textColor = AvsTheme.textSecondary
        vocalTitle.translatesAutoresizingMaskIntoConstraints = false
        
        vocalKpiValueLabel.font = UIFont.monospacedSystemFont(ofSize: 26, weight: .heavy)
        vocalKpiValueLabel.textColor = AvsTheme.vocalCoral
        vocalKpiValueLabel.text = "--%"
        vocalKpiValueLabel.translatesAutoresizingMaskIntoConstraints = false
        
        let vocalStack = UIStackView(arrangedSubviews: [vocalTitle, vocalKpiValueLabel])
        vocalStack.axis = .vertical
        vocalStack.spacing = 6
        vocalStack.alignment = .leading
        vocalStack.translatesAutoresizingMaskIntoConstraints = false
        vocalKpiCard.addSubview(vocalStack)
        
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
            
            earStack.centerYAnchor.constraint(equalTo: earKpiCard.centerYAnchor),
            earStack.leadingAnchor.constraint(equalTo: earKpiCard.leadingAnchor, constant: 16),
            earStack.trailingAnchor.constraint(equalTo: earKpiCard.trailingAnchor, constant: -10),
            
            vocalStack.centerYAnchor.constraint(equalTo: vocalKpiCard.centerYAnchor),
            vocalStack.leadingAnchor.constraint(equalTo: vocalKpiCard.leadingAnchor, constant: 16),
            vocalStack.trailingAnchor.constraint(equalTo: vocalKpiCard.trailingAnchor, constant: -10)
        ])
    }
    
    private func setupMatrixHeaderAndScroll() {
        matrixHeaderLabel.text = "EAR VS. VOICE DISCREPANCY MATRIX"
        matrixHeaderLabel.font = AvsTheme.moduleHeaderFont
        matrixHeaderLabel.textColor = AvsTheme.auralCyan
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
            matrixHeaderLabel.topAnchor.constraint(equalTo: earKpiCard.bottomAnchor, constant: 16),
            matrixHeaderLabel.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 18),
            matrixHeaderLabel.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -18),
            
            scrollView.topAnchor.constraint(equalTo: matrixHeaderLabel.bottomAnchor, constant: 10),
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
        remediationButton.setTitle("🎯 Launch 5-Min Target Discrepancy Drill ->", for: .normal)
        remediationButton.setTitleColor(.black, for: .normal)
        remediationButton.titleLabel?.font = UIFont.systemFont(ofSize: 15, weight: .bold)
        remediationButton.backgroundColor = AvsTheme.auralCyan
        remediationButton.layer.cornerRadius = 14
        remediationButton.addTarget(self, action: #selector(launchWeaknessDrill), for: .touchUpInside)
        remediationButton.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(remediationButton)
        
        NSLayoutConstraint.activate([
            scrollView.bottomAnchor.constraint(equalTo: remediationButton.topAnchor, constant: -12),
            
            remediationButton.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor, constant: -16),
            remediationButton.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 16),
            remediationButton.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -16),
            remediationButton.heightAnchor.constraint(equalToConstant: 52)
        ])
    }
    
    // MARK: - Data Reload
    public func reloadMatrixData() {
        let records = persistenceStore.loadDiscrepancyRecords()
        
        // Update KPI Cards
        if !records.isEmpty {
            let avgEar = records.map { $0.earAccuracy }.reduce(0, +) / Float(records.count)
            let avgVoc = records.map { $0.vocalAccuracy }.reduce(0, +) / Float(records.count)
            earKpiValueLabel.text = String(format: "%.1f%%", avgEar * 100)
            vocalKpiValueLabel.text = String(format: "%.1f%%", avgVoc * 100)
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
    @objc private func launchWeaknessDrill() {
        let records = persistenceStore.loadDiscrepancyRecords()
        
        // Identify the diagnosed weakest item (highest discrepancy gap or lowest vocal hit accuracy)
        var worstRecord = records.first
        var maxDiscrepancy: Float = -1.0
        
        for record in records {
            let gap = record.earAccuracy - record.vocalAccuracy
            if gap > maxDiscrepancy {
                maxDiscrepancy = gap
                worstRecord = record
            }
        }
        
        let targetCategory: DrillCategory
        if let title = worstRecord?.itemTitle {
            if title.contains("Triad") || title.contains("Chord") || title.contains("dim") {
                targetCategory = .chords
            } else if title.contains("Note") || title.contains("Degree") {
                targetCategory = .notes
            } else if title.contains("Melody") {
                targetCategory = .melody
            } else {
                targetCategory = .intervals
            }
        } else {
            targetCategory = .intervals
        }
        
        let sessionVC = AuralVocalSessionVC(
            profile: persistenceStore.currentProfile,
            category: targetCategory,
            persistenceStore: persistenceStore
        )
        navigationController?.pushViewController(sessionVC, animated: true)
    }
}
