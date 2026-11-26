import 'package:meta/meta.dart';

import '../../geodesy/rules/geo_equals.dart';

/// A screen inset in pixels on each edge of a frame: the room a camera's fit
/// leaves between a box and the canvas's edges.
///
/// Two are equal where they hold the same numbers, `NaN` the same as `NaN`
/// and 0 another than -0, as every Geo value compares.
@immutable
final class PixelPadding {
  /// A padding of [top], [right], [bottom] and [left] pixels.
  const PixelPadding({
    required this.top,
    required this.right,
    required this.bottom,
    required this.left,
  });

  /// A padding of [pixels] on every edge.
  const PixelPadding.all(double pixels)
    : top = pixels,
      right = pixels,
      bottom = pixels,
      left = pixels;

  /// The inset at the top edge, toward the north, in pixels.
  final double top;

  /// The inset at the right edge, toward the east, in pixels.
  final double right;

  /// The inset at the bottom edge, toward the south, in pixels.
  final double bottom;

  /// The inset at the left edge, toward the west, in pixels.
  final double left;

  @override
  bool operator ==(Object other) =>
      other is PixelPadding &&
      geoEquals(other.top, top) &&
      geoEquals(other.right, right) &&
      geoEquals(other.bottom, bottom) &&
      geoEquals(other.left, left);

  @override
  int get hashCode =>
      Object.hash(geoHash(top), geoHash(right), geoHash(bottom), geoHash(left));

  @override
  String toString() =>
      'PixelPadding(top: $top, right: $right, bottom: $bottom, left: $left)';
}
