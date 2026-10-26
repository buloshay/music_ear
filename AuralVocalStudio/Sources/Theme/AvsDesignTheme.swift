import UIKit

// MARK: - Global Dark Studio Design System & Tokens
public enum AvsTheme {
    
    // MARK: - Obsidian Deep Space OLED Palette (DESIGN.md)
    public static let obsidianVoid       = UIColor(red: 8.0 / 255.0, green: 9.0 / 255.0, blue: 12.0 / 255.0, alpha: 1.0) // #08090C (L0)
    public static let obsidianSurface    = UIColor(red: 17.0 / 255.0, green: 19.0 / 255.0, blue: 24.0 / 255.0, alpha: 1.0) // #111318 (L1)
    public static let obsidianElevated   = UIColor(red: 26.0 / 255.0, green: 29.0 / 255.0, blue: 36.0 / 255.0, alpha: 1.0) // #1A1D24 (L2)
    public static let obsidianPressed    = UIColor(red: 36.0 / 255.0, green: 40.0 / 255.0, blue: 52.0 / 255.0, alpha: 1.0) // #242834 (L3)
    
    // Luminous Rims & Glows
    public static let borderInnerGlow    = UIColor(white: 1.0, alpha: 0.08) // rgba(255, 255, 255, 0.08)
    public static let borderPhosphorGlow = UIColor(red: 0.0 / 255.0, green: 245.0 / 255.0, blue: 212.0 / 255.0, alpha: 0.16) // rgba(0, 245, 212, 0.16)
    
    // Acoustic Pole Signals & Indicators
    public static let auralPhosphor      = UIColor(red: 0.0 / 255.0, green: 245.0 / 255.0, blue: 212.0 / 255.0, alpha: 1.0) // #00F5D4
    public static let vocalWarmth        = UIColor(red: 255.0 / 255.0, green: 94.0 / 255.0, blue: 108.0 / 255.0, alpha: 1.0) // #FF5E6C
    public static let pitchLockEmerald   = UIColor(red: 0.0 / 255.0, green: 229.0 / 255.0, blue: 117.0 / 255.0, alpha: 1.0) // #00E575
    public static let amberWarning       = UIColor(red: 255.0 / 255.0, green: 176.0 / 255.0, blue: 32.0 / 255.0, alpha: 1.0) // #FFB020
    public static let crimsonAlert       = UIColor(red: 255.0 / 255.0, green: 59.0 / 255.0, blue: 48.0 / 255.0, alpha: 1.0) // #FF3B30
    
    // Semantic High-Contrast Typography Colors
    public static let textPrimary        = UIColor(red: 245.0 / 255.0, green: 246.0 / 255.0, blue: 248.0 / 255.0, alpha: 1.0) // #F5F6F8 (>15:1 against Void)
    public static let textSecondary      = UIColor(red: 148.0 / 255.0, green: 154.0 / 255.0, blue: 168.0 / 255.0, alpha: 1.0) // #949AA8 (>6:1 against Void)
    public static let textTertiary       = UIColor(red: 86.0 / 255.0, green: 92.0 / 255.0, blue: 106.0 / 255.0, alpha: 1.0) // #565C6A
    
    // MARK: - Backward-Compatible Aliases
    public static var studioVoidBg: UIColor       { obsidianVoid }
    public static var rackChassisSurface: UIColor { obsidianSurface }
    public static var oscilloscopeWellBg: UIColor { obsidianVoid }
    public static var rackElevatedControl: UIColor{ obsidianElevated }
    public static var bezelBorderStroke: UIColor  { obsidianElevated }
    public static var bezelTopHighlight: UIColor  { obsidianPressed }
    public static var auralCyan: UIColor          { auralPhosphor }
    public static var vocalCoral: UIColor         { vocalWarmth }
    public static var pitchLockedEmerald: UIColor { pitchLockEmerald }
    public static var crimsonError: UIColor       { crimsonAlert }
    public static var textMuted: UIColor          { textTertiary }
    
    // MARK: - Typography Scales (DESIGN.md)
    // SF Pro Display / Text Scale (Structure & Direction)
    public static let displayLargeFont        = UIFont.systemFont(ofSize: 28, weight: .heavy)    // 28pt / Heavy (-0.02em)
    public static let title1Font              = UIFont.systemFont(ofSize: 22, weight: .bold)     // 22pt / Bold (-0.015em)
    public static let headlineFont            = UIFont.systemFont(ofSize: 17, weight: .semibold) // 17pt / Semibold (-0.01em)
    public static let bodyFont                = UIFont.systemFont(ofSize: 15, weight: .regular)  // 15pt / Regular (0.0em)
    public static let subheadlineFont         = UIFont.systemFont(ofSize: 13, weight: .medium)   // 13pt / Medium (0.0em)
    public static let footnoteFont            = UIFont.systemFont(ofSize: 11, weight: .regular)  // 11pt / Regular (0.01em)
    public static let captionFont             = footnoteFont
    
    // SF Mono Scale (Acoustic Instrumentation & Anti-Jitter Telemetry)
    public static let heroPitchMonoFont       = UIFont.monospacedSystemFont(ofSize: 52, weight: .heavy)    // 52pt / Heavy (-0.03em)
    public static let telemetryMediumMonoFont = UIFont.monospacedSystemFont(ofSize: 13, weight: .semibold) // 13pt / Semibold (0.02em)
    public static let telemetryMicroMonoFont  = UIFont.monospacedSystemFont(ofSize: 11, weight: .bold)     // 11pt / Bold (0.04em)
    
    // Backward-Compatible Typography Aliases
    public static var heroPitchFont: UIFont       { heroPitchMonoFont }
    public static var screenHeaderFont: UIFont    { title1Font }
    public static var moduleHeaderFont: UIFont    { telemetryMicroMonoFont }
    public static var bodyPromptFont: UIFont      { bodyFont }
    public static var hardwarePadFont: UIFont     { headlineFont }
    public static var hardwarePadSubFont: UIFont  { telemetryMicroMonoFont }
    public static var telemetryMonoFont: UIFont   { telemetryMediumMonoFont }
    public static var subHeaderFont: UIFont       { subheadlineFont }
    
    // Tracking Constants
    public static let displayTracking: CGFloat        = -0.02
    public static let title1Tracking: CGFloat         = -0.015
    public static let headlineTracking: CGFloat       = -0.01
    public static let bodyTracking: CGFloat           = 0.0
    public static let telemetryMonoTracking: CGFloat  = 0.02
    public static let heroPitchMonoTracking: CGFloat  = -0.03
    public static let telemetryMicroTracking: CGFloat = 0.04
    
    // Corner Radii Tokens
    public static let cornerRadiusSm: CGFloat   = 8.0
    public static let cornerRadiusMd: CGFloat   = 14.0
    public static let cornerRadiusLg: CGFloat   = 18.0
    public static let cornerRadiusPill: CGFloat = 9999.0
    public static let cardCornerRadius: CGFloat = 16.0
    
    // Spacing Rhythm Tokens
    public static let spacingXs: CGFloat = 6.0
    public static let spacingSm: CGFloat = 10.0
    public static let spacingMd: CGFloat = 16.0
    public static let spacingLg: CGFloat = 24.0
    public static let spacingXl: CGFloat = 32.0
    
    // Ergonomic Touch Heights
    public static let minTouchTargetHeight: CGFloat = 50.0
    public static let primaryCtaHeight: CGFloat     = 54.0
    
    // Letter Spacing / Kerning Helper
    public static func kerning(for font: UIFont, tracking: CGFloat) -> CGFloat {
        return font.pointSize * tracking
    }
}

// MARK: - Obsidian Frosted Plaque Card View
open class AvsObsidianCardView: UIView {
    
    public let blurEffectView: UIVisualEffectView
    public let tintOverlayView: UIView
    public let contentView: UIView
    
    public init(frame: CGRect = .zero, cornerRadius: CGFloat = AvsTheme.cardCornerRadius) {
        let blur = UIBlurEffect(style: .systemUltraThinMaterialDark)
        self.blurEffectView = UIVisualEffectView(effect: blur)
        self.tintOverlayView = UIView()
        self.contentView = UIView()
        super.init(frame: frame)
        setupCard(cornerRadius: cornerRadius)
    }
    
    public required init?(coder: NSCoder) {
        fatalError("Programmatic UI Only")
    }
    
    private func setupCard(cornerRadius: CGFloat) {
        backgroundColor = .clear
        layer.cornerRadius = cornerRadius
        layer.cornerCurve = .continuous
        layer.borderWidth = 0.5
        layer.borderColor = AvsTheme.borderInnerGlow.cgColor
        clipsToBounds = true
        
        blurEffectView.translatesAutoresizingMaskIntoConstraints = false
        blurEffectView.layer.cornerRadius = cornerRadius
        blurEffectView.layer.cornerCurve = .continuous
        blurEffectView.clipsToBounds = true
        blurEffectView.isUserInteractionEnabled = false
        addSubview(blurEffectView)
        
        tintOverlayView.translatesAutoresizingMaskIntoConstraints = false
        tintOverlayView.backgroundColor = AvsTheme.obsidianSurface.withAlphaComponent(0.70)
        tintOverlayView.layer.cornerRadius = cornerRadius
        tintOverlayView.layer.cornerCurve = .continuous
        tintOverlayView.clipsToBounds = true
        tintOverlayView.isUserInteractionEnabled = false
        addSubview(tintOverlayView)
        
        contentView.translatesAutoresizingMaskIntoConstraints = false
        contentView.backgroundColor = .clear
        addSubview(contentView)
        
        NSLayoutConstraint.activate([
            blurEffectView.topAnchor.constraint(equalTo: topAnchor),
            blurEffectView.leadingAnchor.constraint(equalTo: leadingAnchor),
            blurEffectView.trailingAnchor.constraint(equalTo: trailingAnchor),
            blurEffectView.bottomAnchor.constraint(equalTo: bottomAnchor),
            
            tintOverlayView.topAnchor.constraint(equalTo: topAnchor),
            tintOverlayView.leadingAnchor.constraint(equalTo: leadingAnchor),
            tintOverlayView.trailingAnchor.constraint(equalTo: trailingAnchor),
            tintOverlayView.bottomAnchor.constraint(equalTo: bottomAnchor),
            
            contentView.topAnchor.constraint(equalTo: topAnchor),
            contentView.leadingAnchor.constraint(equalTo: leadingAnchor),
            contentView.trailingAnchor.constraint(equalTo: trailingAnchor),
            contentView.bottomAnchor.constraint(equalTo: bottomAnchor)
        ])
    }
    
    public func setAccentBorder(color: UIColor, width: CGFloat = 1.0) {
        layer.borderColor = color.cgColor
        layer.borderWidth = width
    }
    
    public func resetBorder() {
        layer.borderColor = AvsTheme.borderInnerGlow.cgColor
        layer.borderWidth = 0.5
    }
}

// MARK: - Hardware Chassis Rack Panel View (Legacy / Deprecated)
public class AvsRackPanelView: UIView {
    
    private let cornerScrewInset: CGFloat = 8.0
    
    @available(*, deprecated, message: "Mechanical corner screw layers are deprecated in the Obsidian Deep Space design system. Use AvsObsidianCardView instead.")
    public private(set) var screwLayers: [CAShapeLayer] = [CAShapeLayer(), CAShapeLayer(), CAShapeLayer(), CAShapeLayer()]
    
    @available(*, deprecated, message: "Mechanical corner screws are deprecated in the Obsidian Deep Space design system. Use AvsObsidianCardView instead.")
    public var showsCornerScrews: Bool = false {
        didSet {
            screwLayers.forEach { $0.isHidden = !showsCornerScrews }
        }
    }
    
    public override init(frame: CGRect) {
        super.init(frame: frame)
        setupChassis()
    }
    
    public required init?(coder: NSCoder) {
        fatalError("Programmatic UI Only")
    }
    
    private func setupChassis() {
        backgroundColor = AvsTheme.rackChassisSurface
        layer.cornerRadius = 14
        layer.cornerCurve = .continuous
        layer.borderWidth = 1.0
        layer.borderColor = AvsTheme.bezelBorderStroke.cgColor
        layer.masksToBounds = false
        
        // Screws setup
        screwLayers.forEach {
            $0.fillColor = AvsTheme.textMuted.cgColor
            $0.isHidden = true
            layer.addSublayer($0)
        }
    }
    
    public override func layoutSubviews() {
        super.layoutSubviews()
        guard showsCornerScrews, bounds.width > 30, bounds.height > 30 else { return }
        
        let screwSize: CGFloat = 3.0
        let coords: [CGPoint] = [
            CGPoint(x: cornerScrewInset, y: cornerScrewInset),
            CGPoint(x: bounds.width - cornerScrewInset - screwSize, y: cornerScrewInset),
            CGPoint(x: cornerScrewInset, y: bounds.height - cornerScrewInset - screwSize),
            CGPoint(x: bounds.width - cornerScrewInset - screwSize, y: bounds.height - cornerScrewInset - screwSize)
        ]
        
        for (idx, pt) in coords.enumerated() {
            let path = UIBezierPath(ovalIn: CGRect(origin: pt, size: CGSize(width: screwSize, height: screwSize)))
            screwLayers[idx].path = path.cgPath
        }
    }
}

// MARK: - Hardware LED Status Badge
public class AvsLedBadgeView: UIView {
    
    public private(set) var ledDotView = UIView()
    public private(set) var titleLabel = UILabel()
    
    public var currentTitle: String? {
        return titleLabel.text
    }
    
    public var currentLedColor: UIColor? {
        return ledDotView.backgroundColor
    }
    
    public init(title: String, ledColor: UIColor = AvsTheme.auralCyan) {
        super.init(frame: .zero)
        setupView(title: title, ledColor: ledColor)
    }
    
    public required init?(coder: NSCoder) {
        fatalError("Programmatic UI Only")
    }
    
    private func setupView(title: String, ledColor: UIColor) {
        backgroundColor = AvsTheme.rackElevatedControl
        layer.cornerRadius = 12
        layer.cornerCurve = .continuous
        layer.borderWidth = 1.0
        layer.borderColor = AvsTheme.bezelBorderStroke.cgColor
        clipsToBounds = false
        
        ledDotView.translatesAutoresizingMaskIntoConstraints = false
        ledDotView.backgroundColor = ledColor
        ledDotView.layer.cornerRadius = 3.5
        ledDotView.layer.shadowColor = ledColor.cgColor
        ledDotView.layer.shadowRadius = 4
        ledDotView.layer.shadowOpacity = 0.85
        ledDotView.layer.shadowOffset = .zero
        addSubview(ledDotView)
        
        titleLabel.translatesAutoresizingMaskIntoConstraints = false
        titleLabel.font = AvsTheme.moduleHeaderFont
        titleLabel.textColor = AvsTheme.textPrimary
        titleLabel.text = title.uppercased()
        addSubview(titleLabel)
        
        NSLayoutConstraint.activate([
            heightAnchor.constraint(equalToConstant: 24),
            
            ledDotView.leadingAnchor.constraint(equalTo: leadingAnchor, constant: 9),
            ledDotView.centerYAnchor.constraint(equalTo: centerYAnchor),
            ledDotView.widthAnchor.constraint(equalToConstant: 7),
            ledDotView.heightAnchor.constraint(equalToConstant: 7),
            
            titleLabel.leadingAnchor.constraint(equalTo: ledDotView.trailingAnchor, constant: 7),
            titleLabel.trailingAnchor.constraint(equalTo: trailingAnchor, constant: -10),
            titleLabel.centerYAnchor.constraint(equalTo: centerYAnchor)
        ])
    }
    
    public func update(title: String, ledColor: UIColor) {
        titleLabel.text = title.uppercased()
        ledDotView.backgroundColor = ledColor
        ledDotView.layer.shadowColor = ledColor.cgColor
    }
}

// MARK: - Tactile Pad Button & Primary Workout CTA (Tactile Pad Floor)
open class AvsTactilePadButton: UIButton {
    
    public enum Style: Equatable {
        case standardTactile  // min 50pt height, resting #1A1D24, pressed #242834, 0.5pt hairline
        case primaryWorkout   // min 54pt height, Aural Phosphor #00F5D4, obsidian void text, luminous bloom
        
        public var minHeight: CGFloat {
            switch self {
            case .standardTactile:
                return AvsTheme.minTouchTargetHeight // 50.0
            case .primaryWorkout:
                return AvsTheme.primaryCtaHeight     // 54.0
            }
        }
    }
    
    public private(set) var style: Style
    
    public let primaryTitleLabel = UILabel()
    public let telemetryCaptionLabel = UILabel()
    public let labelsStackView = UIStackView()
    public let topHighlightLayer = CAShapeLayer()
    
    private let impactFeedback = UIImpactFeedbackGenerator(style: .medium)
    internal var minHeightConstraint: NSLayoutConstraint?
    
    private var configuredTitle: String?
    private var configuredTelemetry: String?
    
    public init(style: Style = .standardTactile) {
        self.style = style
        super.init(frame: .zero)
        setupPadButton()
    }
    
    public override init(frame: CGRect) {
        self.style = .standardTactile
        super.init(frame: frame)
        setupPadButton()
    }
    
    public init(frame: CGRect = .zero, style: Style = .standardTactile) {
        self.style = style
        super.init(frame: frame)
        setupPadButton()
    }
    
    public required init?(coder: NSCoder) {
        self.style = .standardTactile
        super.init(coder: coder)
        setupPadButton()
    }
    
    private func setupPadButton() {
        layer.cornerRadius = AvsTheme.cornerRadiusMd // 14.0
        layer.cornerCurve = .continuous
        clipsToBounds = false
        
        topHighlightLayer.strokeColor = UIColor.white.withAlphaComponent(0.12).cgColor
        topHighlightLayer.fillColor = nil
        topHighlightLayer.lineWidth = 0.5
        layer.addSublayer(topHighlightLayer)
        
        setupLabels()
        applyStyleAppearance()
        enforceMinHeightConstraint()
        impactFeedback.prepare()
    }
    
    private func setupLabels() {
        labelsStackView.axis = .vertical
        labelsStackView.alignment = .center
        labelsStackView.distribution = .fill
        labelsStackView.spacing = 2.0
        labelsStackView.isUserInteractionEnabled = false
        labelsStackView.translatesAutoresizingMaskIntoConstraints = false
        
        primaryTitleLabel.translatesAutoresizingMaskIntoConstraints = false
        primaryTitleLabel.textAlignment = .center
        primaryTitleLabel.font = AvsTheme.headlineFont
        primaryTitleLabel.numberOfLines = 1
        
        telemetryCaptionLabel.translatesAutoresizingMaskIntoConstraints = false
        telemetryCaptionLabel.textAlignment = .center
        telemetryCaptionLabel.font = AvsTheme.telemetryMicroMonoFont
        telemetryCaptionLabel.numberOfLines = 1
        telemetryCaptionLabel.isHidden = true
        
        labelsStackView.addArrangedSubview(primaryTitleLabel)
        labelsStackView.addArrangedSubview(telemetryCaptionLabel)
        
        addSubview(labelsStackView)
        
        NSLayoutConstraint.activate([
            labelsStackView.centerXAnchor.constraint(equalTo: centerXAnchor),
            labelsStackView.centerYAnchor.constraint(equalTo: centerYAnchor),
            labelsStackView.leadingAnchor.constraint(greaterThanOrEqualTo: leadingAnchor, constant: 12),
            labelsStackView.trailingAnchor.constraint(lessThanOrEqualTo: trailingAnchor, constant: -12),
            labelsStackView.topAnchor.constraint(greaterThanOrEqualTo: topAnchor, constant: 4),
            labelsStackView.bottomAnchor.constraint(lessThanOrEqualTo: bottomAnchor, constant: -4)
        ])
    }
    
    private func applyStyleAppearance() {
        switch style {
        case .standardTactile:
            backgroundColor = AvsTheme.obsidianElevated
            layer.borderWidth = 0.5
            layer.borderColor = AvsTheme.borderInnerGlow.cgColor
            
            layer.shadowColor = UIColor.black.cgColor
            layer.shadowOpacity = 0.35
            layer.shadowRadius = 4.0
            layer.shadowOffset = CGSize(width: 0, height: 2)
            
            primaryTitleLabel.textColor = AvsTheme.textPrimary
            telemetryCaptionLabel.textColor = AvsTheme.textSecondary
            super.setTitleColor(AvsTheme.textPrimary, for: .normal)
            topHighlightLayer.isHidden = false
            
        case .primaryWorkout:
            backgroundColor = AvsTheme.auralPhosphor
            layer.borderWidth = 0.0
            layer.borderColor = UIColor.clear.cgColor
            
            layer.shadowColor = AvsTheme.auralPhosphor.cgColor
            layer.shadowOpacity = 0.30
            layer.shadowRadius = 10.0
            layer.shadowOffset = .zero
            
            primaryTitleLabel.textColor = AvsTheme.obsidianVoid
            telemetryCaptionLabel.textColor = AvsTheme.obsidianVoid.withAlphaComponent(0.75)
            super.setTitleColor(AvsTheme.obsidianVoid, for: .normal)
            topHighlightLayer.isHidden = true
        }
    }
    
    private func enforceMinHeightConstraint() {
        minHeightConstraint?.isActive = false
        minHeightConstraint = heightAnchor.constraint(greaterThanOrEqualToConstant: style.minHeight)
        minHeightConstraint?.priority = .required
        minHeightConstraint?.isActive = true
        
        setContentHuggingPriority(.defaultHigh, for: .vertical)
        setContentCompressionResistancePriority(.required, for: .vertical)
    }
    
    open override var intrinsicContentSize: CGSize {
        let base = super.intrinsicContentSize
        let calculated = labelsStackView.systemLayoutSizeFitting(UIView.layoutFittingCompressedSize)
        let w = max(base.width, calculated.width + 32.0, style == .primaryWorkout ? 120.0 : 60.0)
        let h = max(base.height, calculated.height + 16.0, style.minHeight)
        return CGSize(width: w, height: h)
    }
    
    open override func sizeThatFits(_ size: CGSize) -> CGSize {
        var s = super.sizeThatFits(size)
        s.height = max(s.height, style.minHeight)
        return s
    }
    
    open override func layoutSubviews() {
        super.layoutSubviews()
        if bounds.width > 0 && bounds.height > 0 {
            layer.shadowPath = UIBezierPath(roundedRect: bounds, cornerRadius: layer.cornerRadius).cgPath
            
            if style == .standardTactile {
                topHighlightLayer.isHidden = false
                let r = layer.cornerRadius
                let path = UIBezierPath()
                path.move(to: CGPoint(x: r, y: 0.25))
                path.addLine(to: CGPoint(x: bounds.width - r, y: 0.25))
                topHighlightLayer.path = path.cgPath
                topHighlightLayer.frame = bounds
            } else {
                topHighlightLayer.isHidden = true
            }
        }
    }
    
    open override var isHighlighted: Bool {
        didSet {
            UIView.animate(
                withDuration: 0.15,
                delay: 0,
                usingSpringWithDamping: 0.65,
                initialSpringVelocity: 0.5,
                options: [.curveEaseInOut, .beginFromCurrentState]
            ) {
                self.transform = self.isHighlighted ? CGAffineTransform(scaleX: 0.96, y: 0.96) : .identity
                self.updateHighlightedBackground(isHighlighted: self.isHighlighted)
            }
            if isHighlighted {
                impactFeedback.impactOccurred()
            }
            updateLabelsForCurrentState()
        }
    }
    
    open override var isEnabled: Bool {
        didSet {
            super.isEnabled = isEnabled
            updateLabelsForCurrentState()
        }
    }
    
    open override var isSelected: Bool {
        didSet {
            super.isSelected = isSelected
            updateLabelsForCurrentState()
        }
    }
    
    private func updateHighlightedBackground(isHighlighted: Bool) {
        switch style {
        case .standardTactile:
            backgroundColor = isHighlighted ? AvsTheme.obsidianPressed : AvsTheme.obsidianElevated
        case .primaryWorkout:
            backgroundColor = isHighlighted ? AvsTheme.auralPhosphor.withAlphaComponent(0.85) : AvsTheme.auralPhosphor
        }
    }
    
    // MARK: - Primary Clean Two-Line API
    open func configure(title: String, telemetry: String? = nil) {
        self.configuredTitle = title
        self.configuredTelemetry = telemetry
        let combined = (telemetry != nil && !telemetry!.isEmpty) ? "\(title)\n\(telemetry!)" : title
        super.setTitle(combined, for: .normal)
        titleLabel?.isHidden = true
        titleLabel?.alpha = 0.0
        updateLabelsForCurrentState()
    }
    
    // MARK: - UIControl.State-Respecting API (Non-Destructive)
    open override func setTitle(_ title: String?, for state: UIControl.State) {
        super.setTitle(title, for: state)
        titleLabel?.isHidden = true
        titleLabel?.alpha = 0.0
        if state == .normal {
            if let title = title, title.contains("\n") {
                let parts = title.components(separatedBy: "\n")
                self.configuredTitle = parts.first ?? ""
                self.configuredTelemetry = parts.dropFirst().joined(separator: "\n")
            } else {
                self.configuredTitle = title
                self.configuredTelemetry = nil
            }
        }
        updateLabelsForCurrentState()
    }
    
    open override func setTitleColor(_ color: UIColor?, for state: UIControl.State) {
        super.setTitleColor(color, for: state)
        updateLabelsForCurrentState()
    }
    
    private func updateLabelsForCurrentState() {
        let currentTitle = title(for: state) ?? title(for: .normal)
        if let currentTitle = currentTitle {
            if currentTitle.contains("\n") {
                let parts = currentTitle.components(separatedBy: "\n")
                primaryTitleLabel.text = parts.first ?? ""
                let rest = parts.dropFirst().joined(separator: "\n")
                telemetryCaptionLabel.text = rest
                telemetryCaptionLabel.isHidden = rest.isEmpty
            } else {
                primaryTitleLabel.text = currentTitle
                if let telemetry = configuredTelemetry, !telemetry.isEmpty, state == .normal {
                    telemetryCaptionLabel.text = telemetry
                    telemetryCaptionLabel.isHidden = false
                } else {
                    telemetryCaptionLabel.text = nil
                    telemetryCaptionLabel.isHidden = true
                }
            }
        } else if let configuredTitle = configuredTitle {
            primaryTitleLabel.text = configuredTitle
            if let telemetry = configuredTelemetry, !telemetry.isEmpty, state == .normal {
                telemetryCaptionLabel.text = telemetry
                telemetryCaptionLabel.isHidden = false
            } else {
                telemetryCaptionLabel.text = nil
                telemetryCaptionLabel.isHidden = true
            }
        } else {
            primaryTitleLabel.text = nil
            telemetryCaptionLabel.text = nil
            telemetryCaptionLabel.isHidden = true
        }
        
        let currentColor = titleColor(for: state) ?? titleColor(for: .normal)
        if let currentColor = currentColor {
            primaryTitleLabel.textColor = currentColor
        }
        
        invalidateIntrinsicContentSize()
        setNeedsLayout()
    }
    
    open func setAccentBorder(color: UIColor, width: CGFloat = 1.0) {
        layer.borderColor = color.cgColor
        layer.borderWidth = width
    }
    
    open func resetBorder() {
        switch style {
        case .standardTactile:
            layer.borderColor = AvsTheme.borderInnerGlow.cgColor
            layer.borderWidth = 0.5
        case .primaryWorkout:
            layer.borderColor = UIColor.clear.cgColor
            layer.borderWidth = 0.0
        }
    }
    
    open func setStyle(_ style: Style) {
        self.style = style
        applyStyleAppearance()
        enforceMinHeightConstraint()
        invalidateIntrinsicContentSize()
        setNeedsLayout()
    }
}

// MARK: - Tactile Synthesizer Pad Button (Backward-Compatible Subclass)
open class AvsHardwarePadButton: AvsTactilePadButton {
    
    private let hardwareFeedback = UIImpactFeedbackGenerator(style: .light)
    
    public override init(frame: CGRect) {
        super.init(frame: frame, style: .standardTactile)
        setupLegacyPad()
    }
    
    public init() {
        super.init(frame: .zero, style: .standardTactile)
        setupLegacyPad()
    }
    
    public required init?(coder: NSCoder) {
        fatalError("Programmatic UI Only")
    }
    
    private func setupLegacyPad() {
        backgroundColor = AvsTheme.rackElevatedControl
        layer.cornerRadius = 12
        layer.cornerCurve = .continuous
        layer.borderWidth = 1.2
        layer.borderColor = AvsTheme.bezelBorderStroke.cgColor
        super.setTitleColor(AvsTheme.textPrimary, for: .normal)
        primaryTitleLabel.font = AvsTheme.hardwarePadFont
        primaryTitleLabel.numberOfLines = 2
        primaryTitleLabel.textAlignment = .center
        hardwareFeedback.prepare()
    }
    
    open override func setAccentBorder(color: UIColor, width: CGFloat = 1.5) {
        layer.borderColor = color.cgColor
        layer.borderWidth = width
    }
    
    open override func resetBorder() {
        layer.borderColor = AvsTheme.bezelBorderStroke.cgColor
        layer.borderWidth = 1.2
    }
}
