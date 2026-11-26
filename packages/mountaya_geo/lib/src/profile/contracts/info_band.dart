import 'package:meta/meta.dart';

import '../../geodesy/rules/geo_equals.dart';

/// One band of an analysis bar: the stretch of an itinerary's distance axis an
/// analysis value holds over, in kilometers, so it stands under the points it
/// colours (`geo.profile.info-bands`).
///
/// Two are equal where they hold the same numbers and equal values, as every
/// Geo value compares: a number that is no number equals another that is
/// none, and 0 is another number than -0, the value's included.
@immutable
final class InfoBand<T> {
  /// A band holding [value] from [startKm] to [endKm].
  const InfoBand({
    required this.startKm,
    required this.endKm,
    required this.value,
  });

  /// Where the band starts, in kilometers from the itinerary's start.
  final double startKm;

  /// Where it ends, past [startKm].
  final double endKm;

  /// The value over the band.
  final T value;

  @override
  bool operator ==(Object other) =>
      other is InfoBand<T> &&
      geoEquals(other.startKm, startKm) &&
      geoEquals(other.endKm, endKm) &&
      geoEquals(other.value, value);

  @override
  int get hashCode =>
      Object.hash(geoHash(startKm), geoHash(endKm), geoHash(value));

  @override
  String toString() => 'InfoBand($startKm, $endKm, $value)';
}
