import CoreLocation
import Foundation

/// PlatformLocation reads where the device is for a navigation, from the platform's location
/// services at the rate Dart names, the accuracy they give a navigation unless it names another,
/// and tells each fix to Dart while it is listened to.
///
/// It never asks for location access: it reads positions only while the app holds a permission to,
/// `whenInUse` or `always`, at full accuracy, and starts reading the moment the app is granted
/// both, so the prompt and its wording stay the app's. A traveller who turned precise location off
/// is read nowhere rather than kilometres away: under reduced accuracy it reads nothing, and it
/// never asks for more. A position the platform marks invalid is not told.
///
/// It keeps reading with the screen off only where the host asked for it and the app declares the
/// `location` background mode; it refuses the request otherwise, since setting
/// `allowsBackgroundLocationUpdates` without that mode ends the app. Whether it reads with the
/// screen off or not, it answers whether the app declares the `audio` background mode, without
/// which the audio session a voice speaks in is refused with the screen off.
///
/// Each error the location manager reports is told to Dart in the channel's words, and the reader
/// keeps reading: a refusal of access, `kCLErrorDenied`, as `providerDisabled` where the location
/// services are off and as `permissionRevoked` where they are on, which arrives as a change of
/// authorisation too; a position it cannot fix yet, `kCLErrorLocationUnknown`, which it keeps
/// trying to fix and Apple's documentation says to ignore, as `locationUnknown`, which Dart lets
/// pass; and every other as `platformFailed`. Location services off as the reader is listened to
/// are told as `providerDisabled` too, once until a fix or a check finds them on. Whether they are
/// on is read off the main thread, where Apple asks that `locationServicesEnabled()` be read.
///
/// Its location manager is made on the first message and read on the main thread, where Flutter
/// hands every message and the manager calls its delegate.
final class PlatformLocation: LocationEventsStreamHandler, LocationHostApi {
  private var manager: CLLocationManager?
  private let receiver = LocationReceiver()
  private var sink: PigeonEventSink<LocationEventMessage>?
  private var updating = false
  private var rate = LocationRateMessage.navigation
  /// servicesOffTold is whether the location services being off was told, which is told once until
  /// a fix or a check finds them on.
  private var servicesOffTold = false

  override init() {
    super.init()
    receiver.receive = { [weak self] locations in self?.receive(locations) }
    receiver.authorize = { [weak self] in self?.authorizationChanged() }
    receiver.fail = { [weak self] error in self?.failed(error) }
  }

  // MARK: - LocationHostApi

  func readStanding() throws -> LocationStandingMessage {
    standing(of: currentManager())
  }

  func recheckPermission() throws -> LocationStandingMessage {
    update()
    return standing(of: currentManager())
  }

  func setRate(rate: LocationRateMessage) throws {
    self.rate = rate
    // The location manager reads its accuracy and its distance filter again for the fixes it
    // delivers next, running or not.
    apply(rate, to: currentManager())
  }

  func setBackgroundUpdates(enabled: Bool) throws -> BackgroundUpdatesMessage {
    let manager = currentManager()
    guard enabled else {
      manager.allowsBackgroundLocationUpdates = false
      return .off
    }
    // A voice is heard with the screen off only where the app declares `audio`, whether the
    // location mode is declared or not.
    let audio = declaresBackgroundMode("audio")
    guard declaresBackgroundMode("location") else {
      manager.allowsBackgroundLocationUpdates = false
      return audio ? .refused : .refusedWithoutAudio
    }
    manager.allowsBackgroundLocationUpdates = true
    return audio ? .on : .onWithoutAudio
  }

  // MARK: - The stream

  override func onListen(withArguments arguments: Any?, sink: PigeonEventSink<LocationEventMessage>) {
    self.sink = sink
    servicesOffTold = false
    sink.success(LocationStandingEvent(standing: standing(of: currentManager())))
    update()
    whenServicesRead { [weak self] isEnabled in
      if !isEnabled { self?.tellServicesOff(detail: nil) }
    }
  }

  override func onCancel(withArguments arguments: Any?) {
    sink = nil
    update()
  }

  /// close stops reading, as the engine the plugin answers goes.
  func close() {
    sink = nil
    update()
    manager?.delegate = nil
    manager = nil
  }

  // MARK: - The platform

  /// currentManager is the location manager the reader reads, made on the first message: at the
  /// reader's rate, as a fitness activity, and never paused by the platform on its own, since a
  /// traveller who stops at a junction is still navigating.
  private func currentManager() -> CLLocationManager {
    if let manager { return manager }
    let manager = CLLocationManager()
    apply(rate, to: manager)
    manager.activityType = .fitness
    manager.pausesLocationUpdatesAutomatically = false
    manager.delegate = receiver
    self.manager = manager
    return manager
  }


  /// receive tells each location the platform reports as it reports it, one Core Location marks
  /// invalid with a negative accuracy among them, which Dart drops.
  private func receive(_ locations: [CLLocation]) {
    guard let sink else { return }
    for location in locations {
      servicesOffTold = false
      sink.success(
        LocationFixEvent(
          longitude: location.coordinate.longitude,
          latitude: location.coordinate.latitude,
          accuracyMeters: location.horizontalAccuracy))
    }
  }

  /// authorizationChanged tells where the app now stands, and reads positions again as it allows.
  private func authorizationChanged() {
    guard let manager else { return }
    sink?.success(LocationStandingEvent(standing: standing(of: manager)))
    update()
  }

  /// failed tells the error the location manager reports, in the channel's words, with its domain,
  /// code and description, and reads on: a refusal of access once the location services are read,
  /// as the device's location turned off where they are off.
  private func failed(_ error: Error) {
    let failure = error as NSError
    let detail = "\(failure.domain) \(failure.code): \(failure.localizedDescription)"
    guard (error as? CLError)?.code == .denied else {
      sink?.success(LocationFailureEvent(failure: failureOf(error), detail: detail))
      return
    }
    whenServicesRead { [weak self] isEnabled in
      guard let self else { return }
      if isEnabled {
        self.servicesOffTold = false
        self.sink?.success(LocationFailureEvent(failure: .permissionRevoked, detail: detail))
      } else {
        self.tellServicesOff(detail: detail)
      }
    }
  }

  /// tellServicesOff tells the location services are off, once until a fix or a check finds them
  /// on.
  private func tellServicesOff(detail: String?) {
    guard let sink, !servicesOffTold else { return }
    servicesOffTold = true
    sink.success(LocationFailureEvent(failure: .providerDisabled, detail: detail))
  }

  /// whenServicesRead reads whether the location services are on off the main thread, where Apple
  /// asks that `locationServicesEnabled()` be read, and hands the answer to `read` on the main
  /// thread, where the reader keeps its state.
  private func whenServicesRead(_ read: @escaping (Bool) -> Void) {
    DispatchQueue.global(qos: .userInitiated).async {
      let isEnabled = CLLocationManager.locationServicesEnabled()
      DispatchQueue.main.async { read(isEnabled) }
    }
  }

  /// update reads positions where the reader is listened to and the app holds a permission to read
  /// them at full accuracy, and reads none otherwise.
  private func update() {
    let manager = currentManager()
    let wanted = sink != nil && isPrecise(manager)
    guard wanted != updating else { return }
    updating = wanted
    if wanted {
      manager.startUpdatingLocation()
    } else {
      manager.stopUpdatingLocation()
    }
  }

  /// declaresBackgroundMode tells whether the app's Info.plist lists `mode` among its background
  /// modes, `location` or `audio`.
  private func declaresBackgroundMode(_ mode: String) -> Bool {
    let modes = Bundle.main.object(forInfoDictionaryKey: "UIBackgroundModes") as? [String]
    return modes?.contains(mode) ?? false
  }
}

/// apply has `manager` read at `rate`: for a navigation at the best accuracy the platform gives
/// one, with no distance filter, every fix it reads; for a traveller on foot at its best accuracy
/// short of that, and a fix once the device moved 5 m, the slack a prompt falling due 55 m before
/// its maneuver is read within.
private func apply(_ rate: LocationRateMessage, to manager: CLLocationManager) {
  switch rate {
  case .navigation:
    manager.desiredAccuracy = kCLLocationAccuracyBestForNavigation
    manager.distanceFilter = kCLDistanceFilterNone
  case .walking:
    manager.desiredAccuracy = kCLLocationAccuracyBest
    manager.distanceFilter = 5
  }
}

/// failureOf names an error the location manager reports as the channel does, but a refusal of
/// access, which the location services read first name (`failed`): a refusal as
/// `permissionRevoked`, the name `sdk-kotlin` gives a permission that went, a position it cannot
/// fix yet as `locationUnknown`, and every other as `platformFailed`.
private func failureOf(_ error: Error) -> LocationFailureMessage {
  switch (error as? CLError)?.code {
  case .denied?: return .permissionRevoked
  case .locationUnknown?: return .locationUnknown
  default: return .platformFailed
  }
}

/// isPrecise tells whether `manager`'s app holds a permission to read a location at full accuracy.
private func isPrecise(_ manager: CLLocationManager) -> Bool {
  switch manager.authorizationStatus {
  case .authorizedAlways, .authorizedWhenInUse:
    return manager.accuracyAuthorization == .fullAccuracy
  default:
    return false
  }
}

/// standing is where `manager`'s app stands on location access, as the platform states it.
private func standing(of manager: CLLocationManager) -> LocationStandingMessage {
  let authorization: LocationAuthorizationMessage
  switch manager.authorizationStatus {
  case .notDetermined: authorization = .notDetermined
  case .restricted: authorization = .restricted
  case .denied: authorization = .denied
  case .authorizedWhenInUse: authorization = .whenInUse
  case .authorizedAlways: authorization = .always
  @unknown default: authorization = .denied
  }
  let accuracy: LocationAccuracyMessage =
    manager.accuracyAuthorization == .fullAccuracy ? .full : .reduced
  return LocationStandingMessage(authorization: authorization, accuracy: accuracy)
}

/// LocationReceiver is the location manager's delegate, kept apart so the reader publishes none of
/// the delegate's methods. The manager calls it on the thread it was made on, the main one.
private final class LocationReceiver: NSObject, CLLocationManagerDelegate {
  var receive: ([CLLocation]) -> Void = { _ in }
  var authorize: () -> Void = {}
  var fail: (Error) -> Void = { _ in }

  func locationManager(_ manager: CLLocationManager, didUpdateLocations locations: [CLLocation]) {
    receive(locations)
  }

  func locationManagerDidChangeAuthorization(_ manager: CLLocationManager) {
    authorize()
  }

  func locationManager(_ manager: CLLocationManager, didFailWithError error: Error) {
    // Told, and the reader keeps reading: a failure to find a fix passes on its own, and a
    // refusal arrives as a change of authorisation too.
    fail(error)
  }
}
