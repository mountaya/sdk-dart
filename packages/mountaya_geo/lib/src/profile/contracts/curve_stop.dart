import 'package:meta/meta.dart';

import '../../geodesy/rules/geo_equals.dart';

/// One stop of the gradient a profile's curve is painted with
/// (`geo.profile.curve-stops`): where it stands, a fraction of the plot's
/// width from 0 to 1, and its colour, or `null` where no stretch is coloured,
/// which a renderer paints in its own accent.
///
/// Two are equal where they hold the same number and the colours are written
/// alike, or absent on both, as every Geo value compares.
@immutable
final class CurveStop {
  /// A stop at [offset] of [color].
  const CurveStop({required this.offset, required this.color});

  /// Where the stop stands, from 0 at the plot's left edge to 1 at its right.
  final double offset;

  /// The stretch's colour, or `null` for ground no stretch covers.
  final String? color;

  @override
  bool operator ==(Object other) =>
      other is CurveStop &&
      geoEquals(other.offset, offset) &&
      other.color == color;

  @override
  int get hashCode => Object.hash(geoHash(offset), color);

  @override
  String toString() => 'CurveStop($offset, $color)';
}
