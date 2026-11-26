import 'dart:ui';

import 'package:mountaya_geo/mountaya_geo.dart' show GlyphSet, HexColor;

import '../../map/contracts/marker_sprite.dart';
import 'paint_glyph.dart';
import 'token_color.dart';

/// Paints [sprite], the marker sprite of [glyph] drawn from [set], on
/// [canvas], its top left corner at the origin and one of its logical pixels
/// one unit (`map.icons.marker-sprite`): the disc in the feature's colour
/// under its border, centred on the disc's edge, and the glyph fitted to its
/// square at the centre in the sprite's glyph colour, painted as its set
/// paints it.
///
/// A colour that is no `#rrggbb` is painted as nothing, so the sprite keeps
/// its border and its glyph.
void paintMarkerSprite(
  Canvas canvas,
  MarkerSprite sprite,
  String glyph,
  GlyphSet set,
) {
  final disc = sprite.disc;
  final centre = Offset(disc.center[0], disc.center[1]);
  if (_colorOf(disc.fill) case final fill?) {
    canvas.drawCircle(
      centre,
      disc.radius,
      Paint()
        ..style = PaintingStyle.fill
        ..color = fill
        ..isAntiAlias = true,
    );
  }
  if (_colorOf(disc.borderColor) case final border?) {
    canvas.drawCircle(
      centre,
      disc.radius,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = disc.borderWidth
        ..color = border
        ..isAntiAlias = true,
    );
  }
  final mark = sprite.glyph;
  final color = _colorOf(mark.color);
  if (color == null) return;
  canvas
    ..save()
    ..translate(mark.offset, mark.offset);
  paintGlyph(canvas, glyph, set, size: mark.scale * set.viewBox, color: color);
  canvas.restore();
}

/// The colour [hex] names, or `null` where it is no `#rrggbb`.
Color? _colorOf(String hex) {
  try {
    return hexColor(HexColor(hex: hex));
  } on FormatException {
    return null;
  }
}
