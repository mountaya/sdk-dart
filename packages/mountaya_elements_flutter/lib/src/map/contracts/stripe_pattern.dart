import 'package:meta/meta.dart';
import 'package:mountaya_geo/mountaya_geo.dart' show LineCap;
// ignore: implementation_imports
import 'package:mountaya_geo/src/geodesy/rules/geo_equals.dart';

/// How a stripe pattern is drawn, the square tile a stretch of a route is
/// painted with, repeated along it (`map.icons.stripe-pattern`): the ground it
/// is filled with, and stripes stroked over it.
///
/// Every length is in the tile's logical pixels. Two are equal where every
/// member is the same, each number as the same number and each colour by its
/// characters.
@immutable
final class StripePattern {
  /// A tile [size] pixels square of stripes [width] wide in [color] on
  /// [ground], each end drawn as [lineCap], along [segments].
  const StripePattern({
    required this.size,
    required this.width,
    required this.color,
    required this.ground,
    required this.lineCap,
    required this.segments,
  });

  /// The side of the square tile.
  final double size;

  /// The stroke width of each stripe.
  final double width;

  /// The colour the stripes are stroked in.
  final String color;

  /// The colour the tile is filled with under the stripes, or `null` for gaps
  /// that show what is drawn beneath.
  final String? ground;

  /// How each end of a stripe is drawn.
  final LineCap lineCap;

  /// The stripes, each from its lower left end to its upper right one, `[x,
  /// y]` from the tile's top left corner: the stripe through the tile and the
  /// two halves that complete it across the tile's edges, so the tile repeats
  /// with no seam.
  final List<List<List<double>>> segments;

  @override
  bool operator ==(Object other) =>
      other is StripePattern &&
      geoEquals(other.size, size) &&
      geoEquals(other.width, width) &&
      other.color == color &&
      other.ground == ground &&
      other.lineCap == lineCap &&
      geoEquals(other.segments, segments);

  @override
  int get hashCode => Object.hash(
    geoHash(size),
    geoHash(width),
    color,
    ground,
    lineCap,
    geoHash(segments),
  );

  @override
  String toString() =>
      'StripePattern(size: $size, width: $width, color: $color, ground: '
      '$ground, lineCap: ${lineCap.id}, segments: $segments)';
}
