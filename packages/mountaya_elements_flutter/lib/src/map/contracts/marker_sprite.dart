import 'package:meta/meta.dart';
// ignore: implementation_imports
import 'package:mountaya_geo/src/geodesy/rules/geo_equals.dart';

import 'marker_sprite_disc.dart';
import 'marker_sprite_glyph.dart';

/// What a marker sprite draws, the image a waypoint's or a point of
/// interest's symbol layer names for a glyph in a colour
/// (`map.icons.marker-sprite`): a square colour image the style never
/// recolours, a disc at its centre under a border, and the glyph fitted to the
/// square half the image wide at its centre.
///
/// Every length is in the image's logical pixels, which a renderer draws at
/// its screen's density, so a sprite is the same size on every screen. Two
/// are equal where every member is the same.
@immutable
final class MarkerSprite {
  /// A sprite [size] pixels square, its [disc] and its [glyph].
  const MarkerSprite({
    required this.size,
    required this.disc,
    required this.glyph,
  });

  /// The side of the square image.
  final double size;

  /// The disc the glyph stands on.
  final MarkerSpriteDisc disc;

  /// Where the glyph is drawn, painted as its set paints it.
  final MarkerSpriteGlyph glyph;

  @override
  bool operator ==(Object other) =>
      other is MarkerSprite &&
      geoEquals(other.size, size) &&
      other.disc == disc &&
      other.glyph == glyph;

  @override
  int get hashCode => Object.hash(geoHash(size), disc, glyph);

  @override
  String toString() => 'MarkerSprite(size: $size, disc: $disc, glyph: $glyph)';
}
