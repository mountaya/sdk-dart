import 'dart:ui' show Color;

import 'package:mountaya_geo/mountaya_geo.dart' show HexColor;

import 'token_color.dart';

/// The colour an itinerary's data states, [hex], as Flutter paints it, or `null` where it states
/// none or one that is no `#rrggbb`, which an element then paints in its own token.
///
/// A colour the wire carries is the author's, so an element never trusts it to parse: a malformed
/// one falls back where a token's would throw.
Color? dataColor(String? hex) {
  if (hex == null) return null;
  try {
    return hexColor(HexColor(hex: hex));
  } on FormatException {
    return null;
  }
}
