import UIKit

// MARK: - Global Dark Studio Design System & Tokens
public enum AvsTheme {
    
    // MARK: - Color Palette (Dark Studio Hardware Tokens)
    public static let studioVoidBg       = UIColor(red: 11.0 / 255.0, green: 13.0 / 255.0, blue: 20.0 / 255.0, alpha: 1.0) // #0B0D14
    public static let rackChassisSurface = UIColor(red: 19.0 / 255.0, green: 23.0 / 255.0, blue: 34.0 / 255.0, alpha: 1.0) // #131722
    public static let oscilloscopeWellBg = UIColor(red: 8.0 / 255.0, green: 10.0 / 255.0, blue: 15.0 / 255.0, alpha: 1.0) // #080A0F
    public static let rackElevatedControl = UIColor(red: 28.0 / 255.0, green: 34.0 / 255.0, blue: 48.0 / 255.0, alpha: 1.0) // #1C2230
    public static let bezelBorderStroke  = UIColor(red: 42.0 / 255.0, green: 49.0 / 255.0, blue: 66.0 / 255.0, alpha: 1.0) // #2A3142
    public static let bezelTopHighlight  = UIColor(red: 58.0 / 255.0, green: 67.0 / 255.0, blue: 89.0 / 255.0, alpha: 1.0) // #3A4359
    
    // Accents & Signals
    public static let auralCyan          = UIColor(red: 0.0 / 255.0, green: 242.0 / 255.0, blue: 254.0 / 255.0, alpha: 1.0) // #00F2FE
    public static let vocalCoral         = UIColor(red: 255.0 / 255.0, green: 94.0 / 255.0, blue: 98.0 / 255.0, alpha: 1.0) // #FF5E62
    public static let pitchLockedEmerald = UIColor(red: 0.0 / 255.0, green: 230.0 / 255.0, blue: 118.0 / 255.0, alpha: 1.0) // #00E676
    public static let amberWarning       = UIColor(red: 255.0 / 255.0, green: 179.0 / 255.0, blue: 0.0 / 255.0, alpha: 1.0) // #FFB300
    public static let crimsonError       = UIColor(red: 255.0 / 255.0, green: 59.0 / 255.0, blue: 48.0 / 255.0, alpha: 1.0) // #FF3B30
    
    // Typography Colors
    public static let textPrimary        = UIColor(red: 245.0 / 255.0, green: 247.0 / 255.0, blue: 250.0 / 255.0, alpha: 1.0) // #F5F7FA
    public static let textSecondary      = UIColor(red: 155.0 / 255.0, green: 163.0 / 255.0, blue: 181.0 / 255.0, alpha: 1.0) // #9BA3B5
    public static let textMuted          = UIColor(red: 92.0 / 255.0, green: 100.0 / 255.0, blue: 120.0 / 255.0, alpha: 1.0) // #5C6478
    
    // MARK: - Typography & Anti-Jitter Fonts
    public static let heroPitchFont       = UIFont.monospacedSystemFont(ofSize: 56, weight: .heavy)
    public static let screenHeaderFont    = UIFont.systemFont(ofSize: 22, weight: .bold)
    public static let moduleHeaderFont    = UIFont.monospacedSystemFont(ofSize: 11, weight: .bold)
    public static let bodyPromptFont      = UIFont.systemFont(ofSize: 15, weight: .medium)
    public static let hardwarePadFont     = UIFont.systemFont(ofSize: 15, weight: .bold)
    public static let hardwarePadSubFont  = UIFont.monospacedSystemFont(ofSize: 11, weight: .regular)
    public static let telemetryMonoFont   = UIFont.monospacedSystemFont(ofSize: 12, weight: .semibold)
    public static let subHeaderFont       = UIFont.systemFont(ofSize: 13, weight: .semibold)
}

// MARK: - Hardware Chassis Rack Panel View
public class AvsRackPanelView: UIView {
    
    private let cornerScrewInset: CGFloat = 8.0
    public private(set) var screwLayers: [CAShapeLayer] = [CAShapeLayer(), CAShapeLayer(), CAShapeLayer(), CAShapeLayer()]
    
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

// MARK: - Tactile Synthesizer Pad Button
public class AvsHardwarePadButton: UIButton {
    
    private let impactFeedback = UIImpactFeedbackGenerator(style: .light)
    
    public override init(frame: CGRect) {
        super.init(frame: frame)
        setupPad()
    }
    
    public required init?(coder: NSCoder) {
        fatalError("Programmatic UI Only")
    }
    
    private func setupPad() {
        backgroundColor = AvsTheme.rackElevatedControl
        layer.cornerRadius = 12
        layer.borderWidth = 1.2
        layer.borderColor = AvsTheme.bezelBorderStroke.cgColor
        setTitleColor(AvsTheme.textPrimary, for: .normal)
        titleLabel?.font = AvsTheme.hardwarePadFont
        titleLabel?.numberOfLines = 2
        titleLabel?.textAlignment = .center
        impactFeedback.prepare()
    }
    
    public override var isHighlighted: Bool {
        didSet {
            UIView.animate(
                withDuration: 0.15,
                delay: 0,
                usingSpringWithDamping: 0.65,
                initialSpringVelocity: 0.5,
                options: [.curveEaseInOut, .beginFromCurrentState]
            ) {
                self.transform = self.isHighlighted ? CGAffineTransform(scaleX: 0.96, y: 0.96) : .identity
                self.backgroundColor = self.isHighlighted ? AvsTheme.bezelTopHighlight : AvsTheme.rackElevatedControl
            }
            if isHighlighted {
                impactFeedback.impactOccurred()
            }
        }
    }
    
    public func setAccentBorder(color: UIColor, width: CGFloat = 1.5) {
        layer.borderColor = color.cgColor
        layer.borderWidth = width
    }
    
    public func resetBorder() {
        layer.borderColor = AvsTheme.bezelBorderStroke.cgColor
        layer.borderWidth = 1.2
    }
}
