import 'dart:ui';

import 'package:mountaya_geo/mountaya_geo.dart' show GlyphSet;

import '../../map/contracts/marker_pin.dart';
import 'paint_glyph.dart';

/// Paints [pin], a marker's pin, on [canvas], its top left corner at the
/// origin and one of its logical pixels one unit (`map.marker.pin`): a disc
/// [MarkerPin.diameter] across in the marker's own colour, [accent] where it
/// names none, its ring drawn inside that diameter in the pin's ring colour,
/// and at its centre the glyph drawn from [set] in its square, or a dot where
/// the pin carries no glyph.
///
/// A colour that is no CSS hexadecimal colour fills no disc, as a marker
/// sprite's does and as `sdk-swift` draws a pin, and the ring and the centre
/// are drawn all the same.
void paintMarkerPin(Canvas canvas, MarkerPin pin, Color accent, GlyphSet set) {
  final radius = pin.diameter / 2;
  final centre = Offset(radius, radius);
  final mark = cssHexColor(pin.centreColor) ?? const Color(0xffffffff);
  final fill = switch (pin.fill) {
    final css? => cssHexColor(css),
    null => accent,
  };
  if (fill != null) {
    canvas.drawCircle(
      centre,
      radius,
      Paint()
        ..color = fill
        ..isAntiAlias = true,
    );
  }
  if (pin.ringWidth > 0) {
    // The ring lies within the diameter, as a border drawn inside its box.
    canvas.drawCircle(
      centre,
      radius - pin.ringWidth / 2,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = pin.ringWidth
        ..color = cssHexColor(pin.ringColor) ?? const Color(0xffffffff)
        ..isAntiAlias = true,
    );
  }
  final side = pin.centreSize;
  if (pin.glyph case final glyph?) {
    canvas
      ..save()
      ..translate(radius - side / 2, radius - side / 2);
    paintGlyph(canvas, glyph, set, size: side, color: mark);
    canvas.restore();
    return;
  }
  canvas.drawCircle(
    centre,
    side / 2,
    Paint()
      ..color = mark
      ..isAntiAlias = true,
  );
}

/// The colour a CSS hexadecimal colour [css] names, `#rgb`, `#rgba`,
/// `#rrggbb` or `#rrggbbaa` in either case, or `null` for any other text.
Color? cssHexColor(String css) {
  if (!css.startsWith('#')) return null;
  final digits = css.substring(1);
  final expanded = switch (digits.length) {
    3 || 4 => [for (final digit in digits.split('')) '$digit$digit'].join(),
    6 || 8 => digits,
    _ => null,
  };
  if (expanded == null) return null;
  final value = int.tryParse(expanded, radix: 16);
  if (value == null || expanded.contains(RegExp('[^0-9a-fA-F]'))) return null;
  final argb = expanded.length == 6
      ? 0xff000000 | value
      : ((value & 0xff) << 24) | (value >> 8);
  return Color(argb);
}
