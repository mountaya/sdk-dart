import 'package:meta/meta.dart';

import '../../geodesy/rules/geo_equals.dart';

/// A point of a profile's plot, in the 100-unit square it is drawn in, which
/// is also a percentage of the box the square is stretched into: [x] from the
/// window's start at 0 to its end at 100, and [y] down from the top
/// (`geo.profile.plot-scale`).
///
/// Two are equal where they hold the same numbers, as every Geo value
/// compares.
@immutable
final class PlotPoint {
  /// The point at [x] across and [y] down.
  const PlotPoint({required this.x, required this.y});

  /// How far across the plot the point stands.
  final double x;

  /// How far down the plot the point stands.
  final double y;

  @override
  bool operator ==(Object other) =>
      other is PlotPoint && geoEquals(other.x, x) && geoEquals(other.y, y);

  @override
  int get hashCode => Object.hash(geoHash(x), geoHash(y));

  @override
  String toString() => 'PlotPoint($x, $y)';
}
