import '../contracts/geolocation.dart';
import '../contracts/geolocation_fix.dart';
import '../contracts/geolocation_permission.dart';
import '../contracts/geolocation_refusal.dart';

/// A geolocation turned off: it answers as a platform with no location services does,
/// [GeolocationRefusal.noApi], and reads its permission as [GeolocationPermission.denied], so a
/// map reads a seam that will never locate rather than one still to be asked.
///
/// A stated absence rather than an omitted seam, because "this app does not locate its reader" is
/// a decision a map has to be able to read.
final class InertGeolocation implements Geolocation {
  /// Creates a geolocation that never locates.
  const InertGeolocation();

  /// Answers no fix, as a platform with no location services does.
  @override
  Future<GeolocationFix> locate() async =>
      const GeolocationFix.refused(GeolocationRefusal.noApi);

  /// Answers [GeolocationPermission.denied].
  @override
  Future<GeolocationPermission> permission() async =>
      GeolocationPermission.denied;

  @override
  String toString() => 'InertGeolocation';
}
