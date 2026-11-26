import CoreLocation
import Foundation

/// PlatformGeolocation reads the device's position for a map, one fix at a time, from the
/// platform's location services.
///
/// It never asks for location access: it reads a fix only while the app holds a permission to,
/// `whenInUse` or `always`, at full accuracy, so the prompt and its wording stay the app's. A
/// reader who turned precise location off is located nowhere rather than kilometres away: under
/// reduced accuracy it reads nothing and answers `denied`. Dart decides how old a held fix may be,
/// how long a fix is waited for and that a fix Core Location marks invalid locates nobody; this
/// side reads the fix, its accuracy and its age.
///
/// It makes its location manager on the first message, so a map that never locates touches no
/// location service, and reads it on the main thread, where Flutter hands every message and the
/// manager calls its delegate.
final class PlatformGeolocation: GeolocationHostApi {
  private var manager: CLLocationManager?
  private let receiver = GeolocationReceiver()
  private var waiting: [(Result<GeolocationAnswerMessage, Error>) -> Void] = []

  init() {
    receiver.receive = { [weak self] locations in self?.received(locations) }
    receiver.fail = { [weak self] in self?.answer(GeolocationAnswerMessage(outcome: .unavailable)) }
    receiver.authorize = { [weak self] in self?.authorizationChanged() }
  }

  // MARK: - GeolocationHostApi

  func readStanding() throws -> GeolocationStandingMessage {
    standing(of: currentManager())
  }

  func lastReading() throws -> GeolocationReadingMessage? {
    let manager = currentManager()
    guard isPrecise(manager), let location = manager.location else { return nil }
    return reading(of: location)
  }

  func requestReading(completion: @escaping (Result<GeolocationAnswerMessage, Error>) -> Void) {
    let manager = currentManager()
    guard isPrecise(manager) else {
      completion(.success(GeolocationAnswerMessage(outcome: .denied)))
      return
    }
    waiting.append(completion)
    guard waiting.count == 1 else { return }
    manager.requestLocation()
  }

  func cancelReading() throws {
    manager?.stopUpdatingLocation()
    answer(GeolocationAnswerMessage(outcome: .unavailable))
  }

  /// close settles every fix still asked for, as the engine the plugin answers goes.
  func close() {
    manager?.stopUpdatingLocation()
    answer(GeolocationAnswerMessage(outcome: .unavailable))
    manager?.delegate = nil
    manager = nil
  }

  // MARK: - The platform

  /// currentManager is the location manager the geolocation reads, made on the first message.
  private func currentManager() -> CLLocationManager {
    if let manager { return manager }
    let manager = CLLocationManager()
    manager.desiredAccuracy = kCLLocationAccuracyHundredMeters
    manager.delegate = receiver
    self.manager = manager
    return manager
  }

  /// received answers every fix asked for with the last location the platform reported, one Core
  /// Location marks invalid with a negative accuracy among them, which Dart reads as none.
  private func received(_ locations: [CLLocation]) {
    guard let location = locations.last else { return }
    answer(GeolocationAnswerMessage(outcome: .located, reading: reading(of: location)))
  }

  /// authorizationChanged answers every fix asked for as denied where the app no longer holds a
  /// permission to read one at full accuracy.
  private func authorizationChanged() {
    guard let manager, !waiting.isEmpty, !isPrecise(manager) else { return }
    manager.stopUpdatingLocation()
    answer(GeolocationAnswerMessage(outcome: .denied))
  }

  /// answer settles every fix asked for with `answer`.
  private func answer(_ answer: GeolocationAnswerMessage) {
    let answered = waiting
    waiting = []
    for completion in answered {
      completion(.success(answer))
    }
  }
}

/// reading is `location` as the channel carries it, with how long ago the platform made it.
private func reading(of location: CLLocation) -> GeolocationReadingMessage {
  let age = max(0, Date().timeIntervalSince(location.timestamp))
  return GeolocationReadingMessage(
    longitude: location.coordinate.longitude,
    latitude: location.coordinate.latitude,
    accuracyMeters: location.horizontalAccuracy,
    ageMilliseconds: Int64((age * 1000).rounded()))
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
private func standing(of manager: CLLocationManager) -> GeolocationStandingMessage {
  let authorization: GeolocationAuthorizationMessage
  switch manager.authorizationStatus {
  case .notDetermined: authorization = .notDetermined
  case .restricted: authorization = .restricted
  case .denied: authorization = .denied
  case .authorizedWhenInUse: authorization = .whenInUse
  case .authorizedAlways: authorization = .always
  @unknown default: authorization = .denied
  }
  let accuracy: GeolocationAccuracyMessage =
    manager.accuracyAuthorization == .fullAccuracy ? .full : .reduced
  return GeolocationStandingMessage(authorization: authorization, accuracy: accuracy)
}

/// GeolocationReceiver is the location manager's delegate, kept apart so the geolocation publishes
/// none of the delegate's methods. The manager calls it on the thread it was made on, the main one.
private final class GeolocationReceiver: NSObject, CLLocationManagerDelegate {
  var receive: ([CLLocation]) -> Void = { _ in }
  var fail: () -> Void = {}
  var authorize: () -> Void = {}

  func locationManager(_ manager: CLLocationManager, didUpdateLocations locations: [CLLocation]) {
    receive(locations)
  }

  func locationManager(_ manager: CLLocationManager, didFailWithError error: Error) {
    fail()
  }

  func locationManagerDidChangeAuthorization(_ manager: CLLocationManager) {
    authorize()
  }
}
