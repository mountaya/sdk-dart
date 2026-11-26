import 'dart:ui' show Color;

import 'package:meta/meta.dart';
import 'package:mountaya_geo/mountaya_geo.dart';

/// [token]'s colour under [scheme], as Flutter paints it: Geo's `themeTokenValue` read as a
/// [Color].
@internal
Color tokenColor(ThemeToken<HexColor> token, ThemeScheme scheme) =>
    hexColor(themeTokenValue(token, scheme));

/// [color] as Flutter paints it: its `#rrggbb` at its opacity.
///
/// Throws a [FormatException] for a hex that is no `#rrggbb`, which the contract's tables never
/// hold, since the printer refuses one.
@internal
Color hexColor(HexColor color) {
  final hex = color.hex;
  if (hex.length != 7 || !hex.startsWith('#')) {
    throw FormatException('a colour is #rrggbb', hex);
  }
  final rgb = int.tryParse(hex.substring(1), radix: 16);
  if (rgb == null) throw FormatException('a colour is #rrggbb', hex);
  final alpha = (color.opacity.clamp(0, 1) * 255).round();
  return Color((alpha << 24) | rgb);
}
