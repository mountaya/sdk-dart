import 'package:mountaya_geo/mountaya_geo.dart' show GlyphSet;

import '../contracts/marker_pin.dart';

/// A marker pin's diameter, its ring included, in logical pixels.
const double markerPinDiameter = 28;

/// The width of the white ring a marker pin is drawn inside, in logical
/// pixels.
const double markerPinRingWidth = 3;

/// The side of the square a marker pin's glyph is drawn in, in logical
/// pixels.
const double markerPinGlyphSize = 16;

/// The diameter of the dot a marker pin with no glyph shows, in logical
/// pixels.
const double markerPinDotSize = 8;

/// The colour of a marker pin's ring and of what it carries at its centre.
const String markerPinMarkColor = '#ffffff';

/// Returns the pin a marker given no view of its own is drawn as
/// (`map.marker.pin`): a disc 28 across in [color], the map's accent where it
/// is `null`, ringed in white 3 wide, with its glyph [glyph] in white in a
/// square of 16 at its centre, or a white dot 8 across where it names no glyph
/// or [set] cannot draw the one it names.
///
/// It is the disc the map's sprites are, so a marker reads as one of the map's
/// own pins.
MarkerPin describeMarkerPin({
  String? color,
  String? glyph,
  required GlyphSet set,
}) {
  final drawn = glyph != null && set.markup.containsKey(glyph) ? glyph : null;
  return MarkerPin(
    diameter: markerPinDiameter,
    fill: color,
    ringColor: markerPinMarkColor,
    ringWidth: markerPinRingWidth,
    glyph: drawn,
    centreSize: drawn == null ? markerPinDotSize : markerPinGlyphSize,
    centreColor: markerPinMarkColor,
  );
}
