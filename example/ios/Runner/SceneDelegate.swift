import Flutter
import UIKit
#if canImport(AppDNASDK)
import AppDNASDK
#else
import appdna_sdk
#endif

/// Hands every link iOS opens this app with (`appdnasample://…`, declared in Info.plist) to the SDK, which passes it to
/// the deep-link delegate. In a scene-based app iOS calls these three methods and never the AppDelegate's
/// `application(_:open:)` / `application(_:continue:)`. The same code is in the deep links guide.
class SceneDelegate: FlutterSceneDelegate {
  // The link that started the app. The other two methods are not called for it.
  override func scene(
    _ scene: UIScene,
    willConnectTo session: UISceneSession,
    options connectionOptions: UIScene.ConnectionOptions
  ) {
    super.scene(scene, willConnectTo: session, options: connectionOptions)
    connectionOptions.urlContexts.forEach { AppDNA.deepLinks.handleURL($0.url) }
    connectionOptions.userActivities.forEach(handleUniversalLink)
  }

  // A custom-scheme link while the app is running.
  override func scene(_ scene: UIScene, openURLContexts URLContexts: Set<UIOpenURLContext>) {
    super.scene(scene, openURLContexts: URLContexts)
    URLContexts.forEach { AppDNA.deepLinks.handleURL($0.url) }
  }

  // A universal link while the app is running.
  override func scene(_ scene: UIScene, continue userActivity: NSUserActivity) {
    super.scene(scene, continue: userActivity)
    handleUniversalLink(userActivity)
  }

  private func handleUniversalLink(_ userActivity: NSUserActivity) {
    guard userActivity.activityType == NSUserActivityTypeBrowsingWeb, let url = userActivity.webpageURL else { return }
    AppDNA.deepLinks.handleURL(url)
  }
}
