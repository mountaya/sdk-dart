import 'geolocation_fix.dart';
import 'geolocation_permission.dart';

/// How old a fix the platform holds may be and still be answered at once by the device's own
/// geolocation, the seam a map takes where it is handed none: `constants.maxFixAgeMs` of
/// `map/camera-locate.json`, as both native SDKs publish it.
const Duration locateMaxFixAge = Duration(seconds: 60);

/// How long the device's own geolocation waits for a fix it asked the platform for before it
/// answers `GeolocationRefusal.unavailable`: `constants.fixWaitMs` of `map/camera-locate.json`, as
/// both native SDKs publish it.
const Duration locateFixWait = Duration(seconds: 10);

/// Where a map's fix of the device's position comes from: the platform's location services,
/// `DeviceGeolocation`; none at all, `InertGeolocation`; or the app's own, such as a fix its own
/// location stack already holds, [Geolocation.fromFunctions].
///
/// [locate] answers one fix or the reason there is none, and [permission] what asking would do,
/// without asking. Neither throws: a refusal is an answer a map reads, and `MapEngine.locate`
/// moves nothing on one and names its reason (`map.camera.locate`). A geolocation never asks the
/// reader for location access: that prompt and its wording are the app's, so one asked before the
/// app holds a permission answers [GeolocationRefusal.denied], and the permission reads
/// [GeolocationPermission.prompt].
abstract interface class Geolocation {
  /// A geolocation answered by an app's own two functions, for an app whose location stack is
  /// its own: [locate] answers a fix and [permission] the standing permission, read without
  /// asking anyone.
  ///
  /// They are called as the map asks, each time, and what either answers, an error included,
  /// reaches the map as it is.
  factory Geolocation.fromFunctions({
    required Future<GeolocationFix> Function() locate,
    required Future<GeolocationPermission> Function() permission,
  }) => _FunctionGeolocation(locate, permission);

  /// Answers one fix of the device's position, or the reason there is none.
  Future<GeolocationFix> locate();

  /// Answers what asking for a fix would do, without asking anyone.
  Future<GeolocationPermission> permission();
}

/// The geolocation [Geolocation.fromFunctions] makes.
final class _FunctionGeolocation implements Geolocation {
  const _FunctionGeolocation(this._locate, this._permission);

  final Future<GeolocationFix> Function() _locate;
  final Future<GeolocationPermission> Function() _permission;

  @override
  Future<GeolocationFix> locate() => _locate();

  @override
  Future<GeolocationPermission> permission() => _permission();

  @override
  String toString() => 'Geolocation.fromFunctions';
}
