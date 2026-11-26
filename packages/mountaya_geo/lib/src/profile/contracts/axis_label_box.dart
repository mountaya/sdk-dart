import 'package:meta/meta.dart';

import '../../geodesy/rules/geo_equals.dart';

/// One place name laid out under a profile's distance axis
/// (`geo.profile.axis-label-culling`): its key and the left and right edges it
/// takes, in whatever unit the caller measured, the pixels of its own screen.
///
/// Two are equal where they hold the same key, written alike, and the same
/// numbers, as every Geo value compares.
@immutable
final class AxisLabelBox {
  /// The name of the pass [key], from [left] to [right].
  const AxisLabelBox({
    required this.key,
    required this.left,
    required this.right,
  });

  /// The name's place, `id#pass`.
  final String key;

  /// Where the name's left edge stands.
  final double left;

  /// Where the name's right edge stands.
  final double right;

  @override
  bool operator ==(Object other) =>
      other is AxisLabelBox &&
      other.key == key &&
      geoEquals(other.left, left) &&
      geoEquals(other.right, right);

  @override
  int get hashCode => Object.hash(key, geoHash(left), geoHash(right));

  @override
  String toString() => 'AxisLabelBox($key, $left, $right)';
}
