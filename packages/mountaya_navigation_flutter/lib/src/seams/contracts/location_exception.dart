import 'package:meta/meta.dart';

import 'location_exception_kind.dart';

/// A failure of the device's location reader, which `DeviceLocationSource` tells its `onError`
/// alone, and drops where it was given none: the device has no satellite positioning to read,
/// location access went, the device's location is turned off, the platform's location services
/// reported a failure of their own, or background updates were asked for that the app declares no
/// mode for.
///
/// The reader keeps reading where it can: a recheck asks the platform again, and fixes resume
/// once it hands them again.
///
/// A caller reads [kind]; the [message] is written for a developer reading a log, and ends on
/// what to do. The kinds are those all three SDKs name, `sdk-kotlin`'s `LocationException.Kind`
/// and `sdk-swift`'s `LocationError.Kind`.
///
/// ```dart
/// final source = DeviceLocationSource(
///   onError: (error) {
///     if (error case LocationException(kind: LocationExceptionKind.providerDisabled)) {
///       showLocationOffBanner();
///     }
///   },
/// );
/// ```
@immutable
final class LocationException implements Exception {
  /// A failure of [kind], with what the platform said of it, [detail], where it said anything.
  const LocationException(this.kind, {this.detail});

  /// Which failure it is.
  final LocationExceptionKind kind;

  /// What the platform said of the failure, or `null` where it said nothing: on iOS the error the
  /// location services reported, its domain, code and description, and on Android what a revoked
  /// permission threw.
  final String? detail;

  /// What happened and what to do, for a developer reading a log.
  String get message => switch (kind) {
    LocationExceptionKind.noProvider =>
      'The device has no satellite positioning to read; navigate with the '
          "positions of the app's own stack, LocationSource.fromStream, or a "
          'ReplayLocationSource.',
    LocationExceptionKind.permissionRevoked =>
      'Location access was revoked as the reader started or read; ask for it '
          "again in the app's own flow, ACCESS_FINE_LOCATION on Android and "
          'full accuracy on iOS, then call '
          'DeviceLocationSource.recheckPermission().',
    LocationExceptionKind.providerDisabled =>
      "The device's location is turned off; fixes resume once the traveller "
          "turns it on in the system's settings.",
    LocationExceptionKind.platformFailed =>
      "The device's location services reported a failure"
          '${detail == null ? '' : ' ($detail)'}; the reader keeps reading.',
    LocationExceptionKind.backgroundUndeclared =>
      'Background location updates were refused: the app declares no background location '
          'mode. On iOS its Info.plist lists `location` under UIBackgroundModes; on Android its '
          'manifest declares ACCESS_BACKGROUND_LOCATION or a foreground service of type '
          '`location`. Fixes are still read while the app is in use.',
    LocationExceptionKind.audioUndeclared =>
      'Background location updates are asked for, and the app declares no `audio` mode under '
          'UIBackgroundModes in its Info.plist: with the screen off, iOS refuses the audio a voice '
          'speaks in, so a navigation says nothing then. An app that says each maneuver aloud '
          'declares `audio` beside `location`; one that says nothing aloud needs no `audio` mode '
          'and may let this pass.',
    _ => "The device's location reader failed ($kind).",
  };

  @override
  bool operator ==(Object other) =>
      other is LocationException &&
      other.kind == kind &&
      other.detail == detail;

  @override
  int get hashCode => Object.hash(kind, detail);

  @override
  String toString() => 'LocationException($kind): $message';
}
