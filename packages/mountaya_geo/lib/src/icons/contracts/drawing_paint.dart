import '../../geodesy/rules/geo_equals.dart';
import '../../style/contracts/hex_color.dart';
import 'drawing_gradient.dart';

/// A drawing's fill or stroke: a colour of its own, one of the elements'
/// colour tokens, read under the scheme drawn in, at an opacity, or a linear
/// gradient of colours of its own.
///
/// Two are equal where they paint alike, the opacity compared as every Geo
/// value compares a number.
final class DrawingPaint {
  /// A colour the drawing fixes, whatever the scheme.
  const DrawingPaint.color(HexColor this.color)
    : token = null,
      linear = null,
      opacity = 1;

  /// The colour token the tokens table names [token], read under the scheme
  /// drawn in and drawn at [opacity], from 0 to 1.
  const DrawingPaint.token({required String this.token, this.opacity = 1})
    : color = null,
      linear = null;

  /// The linear gradient [linear] the drawing fixes, whatever the scheme.
  const DrawingPaint.linear(DrawingGradient this.linear)
    : color = null,
      token = null,
      opacity = 1;

  /// The colour the drawing fixes, or `null` where it paints in a token or a
  /// gradient.
  final HexColor? color;

  /// The gradient the drawing fixes, or `null` where it paints in a colour or
  /// a token.
  final DrawingGradient? linear;

  /// The name the tokens table gives the colour token it paints in,
  /// `control-bg`, which `ElementTokens.colorNamed` reads, or `null` where it
  /// paints in a colour or a gradient of its own.
  final String? token;

  /// How opaque a token's colour is drawn, from 0 to 1; 1 for a colour or a
  /// gradient of its own, which carries its opacity itself.
  final double opacity;

  @override
  bool operator ==(Object other) =>
      other is DrawingPaint &&
      other.color == color &&
      other.token == token &&
      other.linear == linear &&
      geoEquals(other.opacity, opacity);

  @override
  int get hashCode => Object.hash(color, token, linear, geoHash(opacity));

  @override
  String toString() => switch ((color, linear)) {
    (final HexColor color, _) => 'DrawingPaint.color($color)',
    (_, final DrawingGradient linear) => 'DrawingPaint.linear($linear)',
    _ => 'DrawingPaint.token(token: $token, opacity: $opacity)',
  };
}
