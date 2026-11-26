import CoreLocation
import Flutter
import UIKit

@main
@objc class AppDelegate: FlutterAppDelegate, FlutterImplicitEngineDelegate {
  private var trail: TrailChannel?

  override func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
  ) -> Bool {
    return super.application(application, didFinishLaunchingWithOptions: launchOptions)
  }

  func didInitializeImplicitFlutterEngine(_ engineBridge: FlutterImplicitEngineBridge) {
    GeneratedPluginRegistrant.register(with: engineBridge.pluginRegistry)
    trail = TrailChannel(messenger: engineBridge.applicationRegistrar.messenger())
  }
}

/// Trail's `trail` channel, `lib/trail_platform.dart`'s other half: what Flutter reaches only
/// through a plugin and the SDK leaves to the app, asking for when-in-use location access and
/// keeping the screen awake while Trail navigates. It reads the platform and decides nothing.
final class TrailChannel: NSObject, CLLocationManagerDelegate {
  private let channel: FlutterMethodChannel
  private let locations = CLLocationManager()
  // The calls waiting for the traveller to answer the location prompt.
  private var waiting: [FlutterResult] = []

  init(messenger: FlutterBinaryMessenger) {
    channel = FlutterMethodChannel(name: "trail", binaryMessenger: messenger)
    super.init()
    locations.delegate = self
    channel.setMethodCallHandler { [weak self] call, result in
      self?.handle(call, result: result)
    }
  }

  private func handle(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
    switch call.method {
    case "requestLocationAccess":
      // Asked only where the traveller has not answered yet; Trail declares no "Always" access.
      guard locations.authorizationStatus == .notDetermined else {
        result(nil)
        return
      }
      waiting.append(result)
      locations.requestWhenInUseAuthorization()
    case "keepAwake":
      UIApplication.shared.isIdleTimerDisabled = (call.arguments as? Bool) ?? false
      result(nil)
    default:
      result(FlutterMethodNotImplemented)
    }
  }

  func locationManagerDidChangeAuthorization(_ manager: CLLocationManager) {
    guard manager.authorizationStatus != .notDetermined else { return }
    let answered = waiting
    waiting = []
    answered.forEach { $0(nil) }
  }
}
