import XCTest
@testable import AuralVocalStudio

final class AvsSplashViewControllerTests: XCTestCase {

    func testSplashViewController_initializationAndHierarchy() {
        let splashVC = AvsSplashViewController(displayDuration: 0)
        _ = splashVC.view // trigger loadView & viewDidLoad

        XCTAssertEqual(splashVC.view.backgroundColor, AvsTheme.studioVoidBg)
        XCTAssertEqual(splashVC.displayDuration, 0)
    }

    func testSplashViewController_completeTransition_isIdempotent() {
        let splashVC = AvsSplashViewController(displayDuration: 0)
        var callCount = 0
        splashVC.onSplashCompleted = {
            callCount += 1
        }

        splashVC.completeTransition()
        splashVC.completeTransition()

        XCTAssertEqual(callCount, 1, "completeTransition should only trigger completion once")
    }

    func testSceneDelegate_withSplash_routesToSplashViewController() {
        let sceneDelegate = SceneDelegate()
        let window = UIWindow(frame: UIScreen.main.bounds)
        let tempDir = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        let testStore = AvsAcousticPersistenceStore(directoryURL: tempDir)

        sceneDelegate.configureRootViewController(for: window, persistenceStore: testStore, showSplash: true)

        XCTAssertTrue(window.rootViewController is AvsSplashViewController, "When showSplash is true, initial root must be AvsSplashViewController")
    }

    func testSceneDelegate_splashCompletion_transitionsToDestination() {
        let sceneDelegate = SceneDelegate()
        let window = UIWindow(frame: UIScreen.main.bounds)
        let tempDir = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        let testStore = AvsAcousticPersistenceStore(directoryURL: tempDir)

        sceneDelegate.configureRootViewController(for: window, persistenceStore: testStore, showSplash: true)

        guard let splashVC = window.rootViewController as? AvsSplashViewController else {
            XCTFail("Expected AvsSplashViewController")
            return
        }

        splashVC.completeTransition()
        XCTAssertTrue(window.rootViewController is VocalRangeOnboardingVC, "After splash finishes for new user, root should be VocalRangeOnboardingVC")
    }

    func testAssets_launchLogoLoadsFromBundle() {
        let logoImage = UIImage(named: "LaunchLogo", in: Bundle.main, compatibleWith: nil)
            ?? UIImage(named: "LaunchLogo", in: Bundle(for: AvsSplashViewController.self), compatibleWith: nil)
        XCTAssertNotNil(logoImage, "LaunchLogo asset should be present in the bundle")
    }
}
