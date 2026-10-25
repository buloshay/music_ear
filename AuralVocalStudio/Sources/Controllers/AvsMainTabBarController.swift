import UIKit

/// Root Tab Navigation Shell for AuralVocal Studio
public class AvsMainTabBarController: UITabBarController {
    
    public let persistenceStore: AvsAcousticPersistenceStore
    
    public init(persistenceStore: AvsAcousticPersistenceStore = .shared) {
        self.persistenceStore = persistenceStore
        super.init(nibName: nil, bundle: nil)
    }
    
    public required init?(coder: NSCoder) {
        self.persistenceStore = .shared
        super.init(coder: coder)
    }
    
    public override func viewDidLoad() {
        super.viewDidLoad()
        setupAppearance()
        setupTabs()
    }
    
    private func setupAppearance() {
        let appearance = UITabBarAppearance()
        appearance.configureWithOpaqueBackground()
        appearance.backgroundColor = AvsTheme.studioVoidBg
        
        // Selected item appearance
        appearance.stackedLayoutAppearance.selected.iconColor = AvsTheme.auralCyan
        appearance.stackedLayoutAppearance.selected.titleTextAttributes = [
            .foregroundColor: AvsTheme.auralCyan,
            .font: UIFont.systemFont(ofSize: 10, weight: .bold)
        ]
        
        // Normal (unselected) item appearance
        appearance.stackedLayoutAppearance.normal.iconColor = AvsTheme.textMuted
        appearance.stackedLayoutAppearance.normal.titleTextAttributes = [
            .foregroundColor: AvsTheme.textMuted,
            .font: UIFont.systemFont(ofSize: 10, weight: .medium)
        ]
        
        tabBar.standardAppearance = appearance
        if #available(iOS 15.0, *) {
            tabBar.scrollEdgeAppearance = appearance
        }
        
        tabBar.isTranslucent = false
        tabBar.backgroundColor = AvsTheme.studioVoidBg
        tabBar.tintColor = AvsTheme.auralCyan
        tabBar.unselectedItemTintColor = AvsTheme.textMuted
    }
    
    private func setupTabs() {
        // Tab 1: Studio Dashboard
        let dashboardVC = DailyStudioDashboardVC(persistenceStore: persistenceStore)
        let tab1 = createNavController(
            for: dashboardVC,
            title: "Studio",
            iconName: "waveform.path.ecg",
            tag: 0
        )
        
        // Tab 2: Skill Matrix & Modulator
        let matrixVC = ListenSingMatrixVC(persistenceStore: persistenceStore)
        let tab2 = createNavController(
            for: matrixVC,
            title: "Matrix",
            iconName: "point.3.connected.trianglepath.dotted",
            tag: 1
        )
        
        // Tab 3: Vocal Gym & Pitch Sandbox
        let gymVC = VocalPitchSandboxVC(persistenceStore: persistenceStore)
        let tab3 = createNavController(
            for: gymVC,
            title: "Vocal Gym",
            iconName: "mic.badge.plus",
            tag: 2
        )
        
        // Tab 4: Acoustic Profile & Weakness Analytics
        let analyticsVC = AcousticProfileAnalyticsVC(persistenceStore: persistenceStore)
        let tab4 = createNavController(
            for: analyticsVC,
            title: "Analytics",
            iconName: "chart.bar.xaxis",
            tag: 3
        )
        
        viewControllers = [tab1, tab2, tab3, tab4]
    }
    
    private func createNavController(
        for rootVC: UIViewController,
        title: String,
        iconName: String,
        tag: Int
    ) -> UINavigationController {
        let nav = UINavigationController(rootViewController: rootVC)
        nav.tabBarItem = UITabBarItem(
            title: title,
            image: UIImage(systemName: iconName),
            tag: tag
        )
        
        let navAppearance = UINavigationBarAppearance()
        navAppearance.configureWithOpaqueBackground()
        navAppearance.backgroundColor = AvsTheme.studioVoidBg
        navAppearance.titleTextAttributes = [
            .foregroundColor: AvsTheme.textPrimary,
            .font: UIFont.monospacedSystemFont(ofSize: 15, weight: .bold)
        ]
        nav.navigationBar.standardAppearance = navAppearance
        nav.navigationBar.scrollEdgeAppearance = navAppearance
        nav.navigationBar.compactAppearance = navAppearance
        nav.navigationBar.tintColor = AvsTheme.auralCyan
        nav.navigationBar.isTranslucent = false
        
        return nav
    }
}
