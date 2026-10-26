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
        configureRootViewController(for: window, persistenceStore: .shared, showSplash: true)
        window.makeKeyAndVisible()
    }

    public func configureRootViewController(
        for window: UIWindow,
        persistenceStore: AvsAcousticPersistenceStore = .shared,
        showSplash: Bool = false
    ) {
        let destinationVC: UIViewController
        if persistenceStore.hasCompletedOnboarding {
            destinationVC = AvsMainTabBarController(persistenceStore: persistenceStore)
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
            destinationVC = onboardingVC
        }

        if showSplash {
            let splashVC = AvsSplashViewController()
            splashVC.onSplashCompleted = { [weak window] in
                guard let window = window else { return }
                UIView.transition(
                    with: window,
                    duration: 0.35,
                    options: .transitionCrossDissolve,
                    animations: {
                        window.rootViewController = destinationVC
                    },
                    completion: nil
                )
            }
            window.rootViewController = splashVC
        } else {
            window.rootViewController = destinationVC
        }
    }
}
