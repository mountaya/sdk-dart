import 'package:meta/meta.dart';

import '../../geodesy/rules/geo_equals.dart';

/// One stop of a slope ramp: the colour a slope of [degrees] paints, the
/// slopes between two stops painting the colour between theirs
/// (`geo.profile.slope-ramp`).
///
/// Two are equal where they hold the same colour and the same number, as every
/// Geo value compares.
@immutable
final class SlopeRampStop {
  /// A stop painting [color] at a slope of [degrees].
  const SlopeRampStop({required this.color, required this.degrees});

  /// The colour, `#RRGGBB`.
  final String color;

  /// The slope's magnitude, in degrees: each half of a ramp is read by
  /// magnitude.
  final double degrees;

  @override
  bool operator ==(Object other) =>
      other is SlopeRampStop &&
      other.color == color &&
      geoEquals(other.degrees, degrees);

  @override
  int get hashCode => Object.hash(color, geoHash(degrees));

  @override
  String toString() => 'SlopeRampStop(color: $color, degrees: $degrees)';
}
