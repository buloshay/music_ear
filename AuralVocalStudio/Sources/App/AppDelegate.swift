import UIKit

@main
public class AppDelegate: UIResponder, UIApplicationDelegate {
    public var window: UIWindow?

    public func application(
        _ application: UIApplication,
        didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
    ) -> Bool {
        return true
    }

    public func application(
        _ application: UIApplication,
        configurationForConnecting connectingSceneSession: UISceneSession,
        options: UIScene.ConnectionOptions
    ) -> UISceneConfiguration {
        return UISceneConfiguration(name: "Default Configuration", sessionRole: connectingSceneSession.role)
    }

    public func configureRootViewController(
        for window: UIWindow,
        persistenceStore: AvsAcousticPersistenceStore = .shared
    ) {
        if persistenceStore.hasCompletedOnboarding {
            window.rootViewController = AvsMainTabBarController(persistenceStore: persistenceStore)
        } else {
            let onboardingVC = VocalRangeOnboardingVC(persistenceStore: persistenceStore)
            onboardingVC.onCalibrationFinished = { [weak window] _ in
                guard let window = window else { return }
                let mainTabBar = AvsMainTabBarController(persistenceStore: persistenceStore)
                UIView.transition(
                    with: window,
                    duration: 0.35,
                    options: .transitionCrossDissolve,
                    animations: {
                        window.rootViewController = mainTabBar
                    },
                    completion: nil
                )
            }
            window.rootViewController = onboardingVC
        }
    }
}
