import Foundation

/// PlatformTimeZone answers the time zone the device keeps: the identifier
/// `TimeZone.autoupdatingCurrent` reports, the tz database's IANA name such as `Europe/Paris`,
/// which follows the device's settings as they change, read afresh at each call since a traveller
/// crosses zones. It reads the platform and decides nothing: Dart hands the name on, and an app
/// falls back where none is named.
final class PlatformTimeZone: TimeZoneHostApi {
  func readTimeZone() throws -> String? {
    let name = TimeZone.autoupdatingCurrent.identifier
    return name.isEmpty ? nil : name
  }
}
