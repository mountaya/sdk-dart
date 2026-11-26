import 'package:meta/meta.dart';

import '../../geodesy/rules/geo_equals.dart';
import 'profile_span.dart';

/// A stretch of an itinerary its profile's curve is painted in a colour of its
/// own (`geo.profile.curve-stops`): its two ends in meters from the
/// itinerary's start, in either order, and its colour, any CSS colour, painted
/// as given, since it is data and not a theme token.
///
/// Two are equal where they hold the same numbers and the colours are written
/// alike, as every Geo value compares.
@immutable
final class CurveColor implements ProfileSpan<CurveColor> {
  /// The stretch from [from] to [to] painted in [color].
  const CurveColor({required this.from, required this.to, required this.color});

  /// Where the stretch starts, in meters from the start of the itinerary.
  @override
  final double from;

  /// Where the stretch ends, in meters from the start of the itinerary.
  @override
  final double to;

  /// The colour the stretch is painted in.
  final String color;

  @override
  CurveColor spanning(double from, double to) =>
      CurveColor(from: from, to: to, color: color);

  @override
  bool operator ==(Object other) =>
      other is CurveColor &&
      geoEquals(other.from, from) &&
      geoEquals(other.to, to) &&
      other.color == color;

  @override
  int get hashCode => Object.hash(geoHash(from), geoHash(to), color);

  @override
  String toString() => 'CurveColor($from, $to, $color)';
}
