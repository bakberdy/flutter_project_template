import Flutter
import UIKit

@main
@objc class AppDelegate: FlutterAppDelegate, FlutterImplicitEngineDelegate {
  override func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
  ) -> Bool {
    return super.application(application, didFinishLaunchingWithOptions: launchOptions)
  }

  func didInitializeImplicitFlutterEngine(_ engineBridge: FlutterImplicitEngineBridge) {
    GeneratedPluginRegistrant.register(with: engineBridge.pluginRegistry)
    registerAppLanguageChannel(engineBridge.applicationRegistrar.messenger())
  }

  /// Reads and writes the language iOS keeps for this app alone (Settings →
  /// (the app) → Language), so the choice made in the app and the one made in
  /// Settings stay the same.
  private func registerAppLanguageChannel(_ messenger: FlutterBinaryMessenger) {
    let channel = FlutterMethodChannel(name: "app/app_language", binaryMessenger: messenger)
    channel.setMethodCallHandler { call, result in
      // iOS stores the per-app language under this key in the app's own
      // defaults; without it the app follows the device languages.
      let key = "AppleLanguages"
      let defaults = UserDefaults.standard
      switch call.method {
      case "read":
        let own = Bundle.main.bundleIdentifier.flatMap { defaults.persistentDomain(forName: $0) }
        let languages = own?[key] as? [String]
        result(languages?.first.flatMap { Locale(identifier: $0).languageCode })
      case "write":
        if let languageCode = call.arguments as? String {
          defaults.set([languageCode], forKey: key)
        } else {
          defaults.removeObject(forKey: key)
        }
        // The Flutter engine reads the preferred languages again, so
        // "system default" takes effect without a restart.
        NotificationCenter.default.post(
          name: NSLocale.currentLocaleDidChangeNotification, object: nil)
        result(nil)
      default:
        result(FlutterMethodNotImplemented)
      }
    }
  }
}
