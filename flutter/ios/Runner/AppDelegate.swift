import UIKit
import Flutter
import app_links

@main
@objc class AppDelegate: FlutterAppDelegate {
  override func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
  ) -> Bool {
    // UIKit delivers the launch URL through the open-URL delegate after startup.
    // Let the plugin acknowledge the app's scheme from that single callback.
    AppLinks.shared.urlHandledCallBack = { url in
      url.scheme?.lowercased() == "rustviewer"
    }
    GeneratedPluginRegistrant.register(with: self)
    return super.application(application, didFinishLaunchingWithOptions: launchOptions)
  }
}
