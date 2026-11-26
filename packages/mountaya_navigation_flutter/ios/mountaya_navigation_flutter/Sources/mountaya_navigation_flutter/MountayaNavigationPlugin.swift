import Flutter
import UIKit

/// MountayaNavigationPlugin answers the navigation plugin's channel on iOS: the location reader and
/// the platform's speech, which read the platform and decide nothing.
///
/// Flutter makes one per engine, on the main thread, and every message it answers arrives there.
public final class MountayaNavigationPlugin: NSObject, FlutterPlugin {
  private let location = PlatformLocation()
  private let speech = PlatformSpeech()

  /// register answers the channel's messages on `registrar`'s messenger.
  public static func register(with registrar: FlutterPluginRegistrar) {
    let plugin = MountayaNavigationPlugin()
    let messenger = registrar.messenger()
    LocationHostApiSetup.setUp(binaryMessenger: messenger, api: plugin.location)
    SpeechHostApiSetup.setUp(binaryMessenger: messenger, api: plugin.speech)
    LocationEventsStreamHandler.register(with: messenger, streamHandler: plugin.location)
    registrar.publish(plugin)
  }

  /// detachFromEngine stops answering, stops the reader and shuts the speech down.
  public func detachFromEngine(for registrar: FlutterPluginRegistrar) {
    let messenger = registrar.messenger()
    LocationHostApiSetup.setUp(binaryMessenger: messenger, api: nil)
    SpeechHostApiSetup.setUp(binaryMessenger: messenger, api: nil)
    LocationEventsEventChannel(messenger: messenger).setStreamHandler(nil)
    location.close()
    speech.shutDown()
  }
}
