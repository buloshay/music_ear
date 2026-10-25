import UIKit

// MARK: - Global Dark Studio Design System & Tokens
public enum AvsTheme {
    
    // MARK: - Color Palette (Dark Studio Hardware Tokens)
    public static let studioVoidBg       = UIColor(red: 0.043, green: 0.051, blue: 0.078, alpha: 1.0) // #0B0D14
    public static let rackChassisSurface = UIColor(red: 0.075, green: 0.090, blue: 0.133, alpha: 1.0) // #131722
    public static let oscilloscopeWellBg = UIColor(red: 0.031, green: 0.039, blue: 0.059, alpha: 1.0) // #080A0F
    public static let rackElevatedControl = UIColor(red: 0.110, green: 0.133, blue: 0.188, alpha: 1.0) // #1C2230
    public static let bezelBorderStroke  = UIColor(red: 0.165, green: 0.192, blue: 0.259, alpha: 1.0) // #2A3142
    public static let bezelTopHighlight  = UIColor(red: 0.227, green: 0.263, blue: 0.349, alpha: 1.0) // #3A4359
    
    // Accents & Signals
    public static let auralCyan          = UIColor(red: 0.000, green: 0.949, blue: 0.996, alpha: 1.0) // #00F2FE
    public static let vocalCoral         = UIColor(red: 1.000, green: 0.369, blue: 0.384, alpha: 1.0) // #FF5E62
    public static let pitchLockedEmerald = UIColor(red: 0.000, green: 0.902, blue: 0.463, alpha: 1.0) // #00E676
    public static let amberWarning       = UIColor(red: 1.000, green: 0.702, blue: 0.000, alpha: 1.0) // #FFB300
    public static let crimsonError       = UIColor(red: 1.000, green: 0.231, blue: 0.188, alpha: 1.0) // #FF3B30
    
    // Typography Colors
    public static let textPrimary        = UIColor(red: 0.961, green: 0.969, blue: 0.980, alpha: 1.0) // #F5F7FA
    public static let textSecondary      = UIColor(red: 0.608, green: 0.639, blue: 0.710, alpha: 1.0) // #9BA3B5
    public static let textMuted          = UIColor(red: 0.361, green: 0.392, blue: 0.471, alpha: 1.0) // #5C6478
    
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
    private let screwLayers: [CAShapeLayer] = [CAShapeLayer(), CAShapeLayer(), CAShapeLayer(), CAShapeLayer()]
    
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
    
    private let ledDotView = UIView()
    private let titleLabel = UILabel()
    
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
            UIView.animate(withDuration: 0.08, delay: 0, options: [.curveEaseInOut, .beginFromCurrentState]) {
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
