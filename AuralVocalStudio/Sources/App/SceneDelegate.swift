import UIKit

public class SceneDelegate: UIResponder, UIWindowSceneDelegate {
    public var window: UIWindow?

    public func scene(
        _ scene: UIScene,
        willConnectTo session: UISceneSession,
        options connectionOptions: UIScene.ConnectionOptions
    ) {
        guard let windowScene = (scene as? UIWindowScene) else { return }
        let window = UIWindow(windowScene: windowScene)
        window.backgroundColor = AvsTheme.studioVoidBg
        self.window = window
        configureRootViewController(for: window, persistenceStore: .shared)
        window.makeKeyAndVisible()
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
