import 'package:meta/meta.dart';

import '../../style/contracts/hex_color.dart';

/// How a point of interest of one category is drawn (`geo.layers.poi-style`):
/// the [glyph] its pin carries, a name of the marker set (`GlyphSet.marker`),
/// and the [color] the pin is drawn in.
///
/// Several categories share a glyph, a pharmacy and a hospital the medical
/// cross, each told apart by its colour. Two are equal where they name the
/// same glyph in the same colour.
@immutable
final class PoiStyle {
  /// A pin carrying [glyph], drawn in [color].
  const PoiStyle({required this.glyph, required this.color});

  /// The name of the glyph the pin carries.
  final String glyph;

  /// The colour the pin is drawn in.
  final HexColor color;

  @override
  bool operator ==(Object other) =>
      other is PoiStyle && other.glyph == glyph && other.color == color;

  @override
  int get hashCode => Object.hash(glyph, color);

  @override
  String toString() => 'PoiStyle($glyph, $color)';
}
