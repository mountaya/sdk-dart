import Flutter
import UIKit

/// MountayaElementsPlugin answers the elements plugin's channel on iOS: the device's geolocation
/// for the map, the time zone the device keeps, the opening of an address in the app the device
/// opens it in, and MapLibre's request hook, each of which reads the platform and decides nothing.
///
/// Flutter makes one per engine, on the main thread, and every message it answers arrives there.
public final class MountayaElementsPlugin: NSObject, FlutterPlugin {
  private let geolocation = PlatformGeolocation()
  private let timeZone = PlatformTimeZone()
  private let links = PlatformLinkOpener()
  private let requests: PlatformRequestHook

  private init(messenger: FlutterBinaryMessenger) {
    requests = PlatformRequestHook(flutter: MapRequestFlutterApi(binaryMessenger: messenger))
  }

  /// register answers the channel's messages on `registrar`'s messenger.
  public static func register(with registrar: FlutterPluginRegistrar) {
    let plugin = MountayaElementsPlugin(messenger: registrar.messenger())
    GeolocationHostApiSetup.setUp(binaryMessenger: registrar.messenger(), api: plugin.geolocation)
    TimeZoneHostApiSetup.setUp(binaryMessenger: registrar.messenger(), api: plugin.timeZone)
    LinkHostApiSetup.setUp(binaryMessenger: registrar.messenger(), api: plugin.links)
    MapRequestHostApiSetup.setUp(binaryMessenger: registrar.messenger(), api: plugin.requests)
    registrar.publish(plugin)
  }

  /// detachFromEngine stops answering, settles any fix still asked for, and stops telling Dart
  /// what MapLibre's requests got.
  public func detachFromEngine(for registrar: FlutterPluginRegistrar) {
    GeolocationHostApiSetup.setUp(binaryMessenger: registrar.messenger(), api: nil)
    TimeZoneHostApiSetup.setUp(binaryMessenger: registrar.messenger(), api: nil)
    LinkHostApiSetup.setUp(binaryMessenger: registrar.messenger(), api: nil)
    MapRequestHostApiSetup.setUp(binaryMessenger: registrar.messenger(), api: nil)
    geolocation.close()
    requests.close()
  }
}
