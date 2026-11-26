import 'package:meta/meta.dart';
// ignore: implementation_imports
import 'package:mountaya_geo/src/geodesy/rules/geo_equals.dart';

/// Where a marker sprite's glyph is drawn, and in what colour
/// (`map.icons.marker-sprite`): the set's view box starts [offset] pixels from
/// the image's left and top edges, and one of its units is [scale] pixels, so a
/// set drawn on any grid fills the same square.
@immutable
final class MarkerSpriteGlyph {
  /// A glyph fitted at [offset] and [scale], in [color].
  const MarkerSpriteGlyph({
    required this.offset,
    required this.scale,
    required this.color,
  });

  /// How far the glyph's square starts from the image's left and top edges.
  final double offset;

  /// How many pixels one unit of the set's view box is drawn as.
  final double scale;

  /// The colour the glyph's current colour is.
  final String color;

  @override
  bool operator ==(Object other) =>
      other is MarkerSpriteGlyph &&
      geoEquals(other.offset, offset) &&
      geoEquals(other.scale, scale) &&
      other.color == color;

  @override
  int get hashCode => Object.hash(geoHash(offset), geoHash(scale), color);

  @override
  String toString() =>
      'MarkerSpriteGlyph(offset: $offset, scale: $scale, color: $color)';
}
