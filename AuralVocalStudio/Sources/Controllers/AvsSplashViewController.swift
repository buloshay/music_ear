import UIKit

/// High-end Digital Audio Workstation (DAW) Hardware Splash Transition View Controller
public final class AvsSplashViewController: UIViewController {

    // MARK: - Properties
    public var displayDuration: TimeInterval = 0.85
    public var onSplashCompleted: (() -> Void)?

    private let logoImageView = UIImageView()
    private let titleLabel = UILabel()
    private let subtitleLabel = UILabel()
    
    // Hardware chassis status badge
    private let hardwareChassis = AvsRackPanelView()
    private let earLedDot = UIView()
    private let earLedLabel = UILabel()
    private let vocalLedDot = UIView()
    private let vocalLedLabel = UILabel()
    private let statusTelemetryLabel = UILabel()
    private let footerLabel = UILabel()

    private var hasTriggeredCompletion = false

    // MARK: - Initialization
    public init(displayDuration: TimeInterval = 0.85) {
        self.displayDuration = displayDuration
        super.init(nibName: nil, bundle: nil)
    }

    public required init?(coder: NSCoder) {
        fatalError("Programmatic UI Only")
    }

    // MARK: - Lifecycle
    public override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = AvsTheme.studioVoidBg
        setupLayout()
    }

    public override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        startHardwarePulse()
        
        if displayDuration <= 0 {
            completeTransition()
        } else {
            DispatchQueue.main.asyncAfter(deadline: .now() + displayDuration) { [weak self] in
                self?.completeTransition()
            }
        }
    }

    // MARK: - UI Setup
    private func setupLayout() {
        // Logo
        logoImageView.image = UIImage(named: "LaunchLogo")
        logoImageView.contentMode = .scaleAspectFit
        logoImageView.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(logoImageView)

        // Title
        titleLabel.text = "AuralVocal Studio"
        titleLabel.font = UIFont.systemFont(ofSize: 26, weight: .heavy)
        titleLabel.textColor = AvsTheme.textPrimary
        titleLabel.textAlignment = .center
        titleLabel.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(titleLabel)

        // Subtitle
        subtitleLabel.text = "ACOUSTIC EAR & VOCAL WORKSTATION"
        subtitleLabel.font = UIFont.monospacedSystemFont(ofSize: 11, weight: .bold)
        subtitleLabel.textColor = AvsTheme.auralCyan
        subtitleLabel.textAlignment = .center
        subtitleLabel.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(subtitleLabel)

        // Hardware Status Chassis
        hardwareChassis.showsCornerScrews = true
        hardwareChassis.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(hardwareChassis)

        // Ear Channel LED
        earLedDot.backgroundColor = AvsTheme.auralCyan
        earLedDot.layer.cornerRadius = 4
        earLedDot.translatesAutoresizingMaskIntoConstraints = false
        hardwareChassis.addSubview(earLedDot)

        earLedLabel.text = "AURAL BUS"
        earLedLabel.font = AvsTheme.telemetryMonoFont
        earLedLabel.textColor = AvsTheme.textSecondary
        earLedLabel.translatesAutoresizingMaskIntoConstraints = false
        hardwareChassis.addSubview(earLedLabel)

        // Vocal Channel LED
        vocalLedDot.backgroundColor = AvsTheme.vocalCoral
        vocalLedDot.layer.cornerRadius = 4
        vocalLedDot.translatesAutoresizingMaskIntoConstraints = false
        hardwareChassis.addSubview(vocalLedDot)

        vocalLedLabel.text = "VOCAL DSP"
        vocalLedLabel.font = AvsTheme.telemetryMonoFont
        vocalLedLabel.textColor = AvsTheme.textSecondary
        vocalLedLabel.translatesAutoresizingMaskIntoConstraints = false
        hardwareChassis.addSubview(vocalLedLabel)

        // Telemetry
        statusTelemetryLabel.text = "CALIBRATING HARMONIC BUS... [ACTIVE]"
        statusTelemetryLabel.font = UIFont.monospacedSystemFont(ofSize: 10, weight: .semibold)
        statusTelemetryLabel.textColor = AvsTheme.pitchLockedEmerald
        statusTelemetryLabel.textAlignment = .center
        statusTelemetryLabel.translatesAutoresizingMaskIntoConstraints = false
        hardwareChassis.addSubview(statusTelemetryLabel)

        // Footer
        footerLabel.text = "BERKLEE SOLFÈGE METHODOLOGY • 32-BIT FLOAT DSP"
        footerLabel.font = UIFont.monospacedSystemFont(ofSize: 10, weight: .medium)
        footerLabel.textColor = AvsTheme.textMuted
        footerLabel.textAlignment = .center
        footerLabel.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(footerLabel)

        // Constraints
        NSLayoutConstraint.activate([
            // Logo Image
            logoImageView.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            logoImageView.centerYAnchor.constraint(equalTo: view.centerYAnchor, constant: -90),
            logoImageView.widthAnchor.constraint(equalToConstant: 128),
            logoImageView.heightAnchor.constraint(equalToConstant: 128),

            // Title
            titleLabel.topAnchor.constraint(equalTo: logoImageView.bottomAnchor, constant: 16),
            titleLabel.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            titleLabel.leadingAnchor.constraint(greaterThanOrEqualTo: view.leadingAnchor, constant: 20),
            titleLabel.trailingAnchor.constraint(lessThanOrEqualTo: view.trailingAnchor, constant: -20),

            // Subtitle
            subtitleLabel.topAnchor.constraint(equalTo: titleLabel.bottomAnchor, constant: 6),
            subtitleLabel.centerXAnchor.constraint(equalTo: view.centerXAnchor),

            // Hardware Chassis
            hardwareChassis.topAnchor.constraint(equalTo: subtitleLabel.bottomAnchor, constant: 28),
            hardwareChassis.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            hardwareChassis.widthAnchor.constraint(equalToConstant: 300),
            hardwareChassis.heightAnchor.constraint(equalToConstant: 68),

            // Ear LED
            earLedDot.leadingAnchor.constraint(equalTo: hardwareChassis.leadingAnchor, constant: 28),
            earLedDot.topAnchor.constraint(equalTo: hardwareChassis.topAnchor, constant: 14),
            earLedDot.widthAnchor.constraint(equalToConstant: 8),
            earLedDot.heightAnchor.constraint(equalToConstant: 8),

            earLedLabel.leadingAnchor.constraint(equalTo: earLedDot.trailingAnchor, constant: 6),
            earLedLabel.centerYAnchor.constraint(equalTo: earLedDot.centerYAnchor),

            // Vocal LED
            vocalLedDot.leadingAnchor.constraint(equalTo: hardwareChassis.centerXAnchor, constant: 20),
            vocalLedDot.centerYAnchor.constraint(equalTo: earLedDot.centerYAnchor),
            vocalLedDot.widthAnchor.constraint(equalToConstant: 8),
            vocalLedDot.heightAnchor.constraint(equalToConstant: 8),

            vocalLedLabel.leadingAnchor.constraint(equalTo: vocalLedDot.trailingAnchor, constant: 6),
            vocalLedLabel.centerYAnchor.constraint(equalTo: vocalLedDot.centerYAnchor),

            // Telemetry
            statusTelemetryLabel.topAnchor.constraint(equalTo: earLedDot.bottomAnchor, constant: 12),
            statusTelemetryLabel.leadingAnchor.constraint(equalTo: hardwareChassis.leadingAnchor, constant: 12),
            statusTelemetryLabel.trailingAnchor.constraint(equalTo: hardwareChassis.trailingAnchor, constant: -12),

            // Footer
            footerLabel.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor, constant: -18),
            footerLabel.centerXAnchor.constraint(equalTo: view.centerXAnchor)
        ])
    }

    // MARK: - Animations
    private func startHardwarePulse() {
        // Subtle LED breathing animation
        UIView.animate(
            withDuration: 0.5,
            delay: 0,
            options: [.repeat, .autoreverse, .curveEaseInOut],
            animations: {
                self.earLedDot.alpha = 0.4
                self.vocalLedDot.alpha = 0.4
            },
            completion: nil
        )
    }

    public func completeTransition() {
        guard !hasTriggeredCompletion else { return }
        hasTriggeredCompletion = true
        onSplashCompleted?()
    }
}
