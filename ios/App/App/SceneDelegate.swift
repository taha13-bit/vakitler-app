import UIKit
import Capacitor

class SceneDelegate: UIResponder, UIWindowSceneDelegate {
    var window: UIWindow?

    func scene(_ scene: UIScene, willConnectTo session: UISceneSession, options connectionOptions: UIScene.ConnectionOptions) {
        guard let windowScene = scene as? UIWindowScene else { return }

        window = UIWindow(windowScene: windowScene)
        window?.rootViewController = MainViewController()
        window?.makeKeyAndVisible()

        if let url = connectionOptions.urlContexts.first?.url { SceneDelegate.remember(url) }
        SceneDelegateProxy.shared.scene(scene, willConnectTo: session, options: connectionOptions)
    }

    /// Halka links (noorday://halka/CODE): kept for the web layer, which picks them up when it is ready.
    static func remember(_ url: URL) {
        guard url.scheme?.lowercased() == "noorday" else { return }
        PendingLink.url = url.absoluteString
        NotificationCenter.default.post(name: .noordayOpenURL, object: nil, userInfo: ["url": url.absoluteString])
    }

    func scene(_ scene: UIScene, openURLContexts URLContexts: Set<UIOpenURLContext>) {
        if let url = URLContexts.first?.url { SceneDelegate.remember(url) }
        SceneDelegateProxy.shared.scene(scene, openURLContexts: URLContexts)
    }

    func scene(_ scene: UIScene, continue userActivity: NSUserActivity) {
        SceneDelegateProxy.shared.scene(scene, continue: userActivity)
    }
}
