import 'location_accuracy.dart';
import 'location_authorization.dart';

/// Where the app stands on location access: whether it may read the device's location, and how
/// precisely.
///
/// The native reader reads fixes only where [authorization] is
/// [LocationAuthorization.whenInUse] or [LocationAuthorization.always] and [accuracy] is
/// [LocationAccuracy.full]. Two are equal where both members are.
final class LocationStanding {
  /// Creates a standing of [authorization] at [accuracy].
  const LocationStanding({required this.authorization, required this.accuracy});

  /// Whether the app may read the device's location.
  final LocationAuthorization authorization;

  /// How precisely it may read it.
  final LocationAccuracy accuracy;

  @override
  bool operator ==(Object other) =>
      other is LocationStanding &&
      other.authorization == authorization &&
      other.accuracy == accuracy;

  @override
  int get hashCode => Object.hash(authorization, accuracy);

  @override
  String toString() =>
      'LocationStanding(authorization: ${authorization.name}, '
      'accuracy: ${accuracy.name})';
}
