// ignore: implementation_imports
import 'package:mountaya_geo/src/geodesy/rules/geo_equals.dart';

import 'geolocation_refusal.dart';

/// What asking for the device's position answered: where it stands and how precisely,
/// [GeolocationLocated], or the reason there is no fix, [GeolocationRefused].
///
/// The accuracy travels with the position because framing a camera on a fix needs both: a coarse
/// fix that filled the view at street zoom would claim a precision it does not have. Two are equal
/// where they are of one kind and hold the same, each number as the same number, `NaN` the same as
/// `NaN` and 0 another than -0.
///
/// The set is closed, as the contract fixes it, so a `switch` over a fix is exhaustive; its two
/// members sit in this library, since Dart holds a sealed family within one.
sealed class GeolocationFix {
  const GeolocationFix();

  /// A fix at [position], `[longitude, latitude]` in degrees, the device standing within
  /// [accuracyMeters] of it.
  const factory GeolocationFix.located({
    required List<double> position,
    required double accuracyMeters,
  }) = GeolocationLocated;

  /// No fix, for [reason].
  const factory GeolocationFix.refused(GeolocationRefusal reason) =
      GeolocationRefused;
}

/// A fix: where the device stands, and how far from there it may stand.
final class GeolocationLocated extends GeolocationFix {
  /// Creates a fix at [position], `[longitude, latitude]` in degrees, within [accuracyMeters].
  const GeolocationLocated({
    required this.position,
    required this.accuracyMeters,
  });

  /// Where the device stands, `[longitude, latitude]` in degrees.
  final List<double> position;

  /// How far from [position] the device may stand, in meters.
  final double accuracyMeters;

  @override
  bool operator ==(Object other) =>
      other is GeolocationLocated &&
      geoEquals(other.position, position) &&
      geoEquals(other.accuracyMeters, accuracyMeters);

  @override
  int get hashCode => Object.hash(geoHash(position), geoHash(accuracyMeters));

  @override
  String toString() =>
      'GeolocationFix.located($position, accuracyMeters: $accuracyMeters)';
}

/// No fix, for the reason named.
final class GeolocationRefused extends GeolocationFix {
  /// Creates the refusal of a fix for [reason].
  const GeolocationRefused(this.reason);

  /// Why there is no fix.
  final GeolocationRefusal reason;

  @override
  bool operator ==(Object other) =>
      other is GeolocationRefused && other.reason == reason;

  @override
  int get hashCode => reason.hashCode;

  @override
  String toString() => 'GeolocationFix.refused(${reason.id})';
}
