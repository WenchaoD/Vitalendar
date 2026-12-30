import UIKit

final class SceneDelegate: UIResponder, UIWindowSceneDelegate {

    var window: UIWindow?

    func scene(
        _ scene: UIScene,
        willConnectTo session: UISceneSession,
        options connectionOptions: UIScene.ConnectionOptions
    ) {
        guard let windowScene = scene as? UIWindowScene else { return }
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = .current
        let window = UIWindow(windowScene: windowScene)
        window.rootViewController = UINavigationController(
            rootViewController: CalendarViewController(calendar: calendar)
        )
        window.makeKeyAndVisible()
        self.window = window
    }
}
