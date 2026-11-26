import '../../geodesy/rules/geo_equals.dart';
import '../../style/contracts/hex_color.dart';

/// The shadow a drawing casts beneath its shapes, never over them: its
/// silhouette offset by [dx] and [dy], blurred by a Gaussian of the standard
/// deviation [blur], each in the drawing's units, and painted in [color].
///
/// Two are equal where every member is, a number compared as every Geo value
/// compares one.
final class DrawingShadow {
  /// The shadow offset by [dx] and [dy], blurred by [blur], in [color].
  const DrawingShadow({
    required this.dx,
    required this.dy,
    required this.blur,
    required this.color,
  });

  /// How far the shadow falls to the right, in the drawing's units.
  final double dx;

  /// How far the shadow falls downwards, in the drawing's units.
  final double dy;

  /// The standard deviation of the Gaussian the silhouette is blurred by, in
  /// the drawing's units.
  final double blur;

  /// The colour the shadow is painted in, its opacity among it.
  final HexColor color;

  @override
  bool operator ==(Object other) =>
      other is DrawingShadow &&
      geoEquals(other.dx, dx) &&
      geoEquals(other.dy, dy) &&
      geoEquals(other.blur, blur) &&
      other.color == color;

  @override
  int get hashCode =>
      Object.hash(geoHash(dx), geoHash(dy), geoHash(blur), color);

  @override
  String toString() =>
      'DrawingShadow(dx: $dx, dy: $dy, blur: $blur, color: $color)';
}
