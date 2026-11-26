import 'package:mountaya_geo/mountaya_geo.dart' show GlyphSet;

import '../contracts/marker_sprite.dart';
import '../contracts/marker_sprite_disc.dart';
import '../contracts/marker_sprite_glyph.dart';

/// The side of a marker sprite, in logical pixels.
const double markerSpritePx = 48;

/// The width of the border around a marker sprite's disc, in logical pixels.
const double markerBorderPx = 3;

/// The colour of a marker sprite's border and of its glyph.
const String markerWhite = '#ffffff';

/// Returns what the marker sprite of [glyph] in [color] draws from [set], or
/// `null` where the set does not hold the glyph, which makes no sprite
/// (`map.icons.marker-sprite`).
///
/// The image is 48 pixels square: a disc in the feature's colour, as given, of
/// radius 21 under a white border 3 pixels wide centred on its edge, which the
/// image holds whole with a pixel and a half to spare, and the glyph in white
/// fitted to the 24-pixel square at its centre, half the image, whatever the
/// box the set draws in: one unit of a 48-unit box is half a pixel, of a
/// 16-unit box a pixel and a half. The glyph is painted as its set paints it
/// (`glyphPaint`). A glyph the set holds with no shape still makes a sprite:
/// the rule asks whether the set holds it, never what it draws.
MarkerSprite? describeMarkerSprite(String glyph, String color, GlyphSet set) {
  if (!set.markup.containsKey(glyph)) return null;
  const half = markerSpritePx / 2;
  // The glyph's square is half the image, centred.
  const glyphPx = markerSpritePx / 2;
  return MarkerSprite(
    size: markerSpritePx,
    disc: MarkerSpriteDisc(
      center: const [half, half],
      radius: half - markerBorderPx,
      fill: color,
      borderColor: markerWhite,
      borderWidth: markerBorderPx,
    ),
    glyph: MarkerSpriteGlyph(
      offset: (markerSpritePx - glyphPx) / 2,
      scale: glyphPx / set.viewBox,
      color: markerWhite,
    ),
  );
}
