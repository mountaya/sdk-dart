import 'package:mountaya_geo/mountaya_geo.dart'
    show GlyphSet, waypointIconPrefix;

import '../contracts/marker_image.dart';

/// The namespace a point of interest's sprite id opens with, as the Tile
/// API's point-of-interest layers name one: `poi-icon-`, the glyph, a hyphen
/// and the colour's six hexadecimal digits.
const String poiIconPrefix = 'poi-icon-';

/// The namespaces of the image ids a map answers with a marker sprite: a
/// waypoint's, `section-icon-`, and a point of interest's, `poi-icon-`, both
/// the API's own.
const List<String> markerImagePrefixes = [waypointIconPrefix, poiIconPrefix];

/// The length of an id's tail after its glyph's name: a hyphen and six
/// hexadecimal digits.
const int _colorTail = 7;

/// Returns the id of the marker sprite of [glyph] on a disc of [color], as a
/// point of interest's layer names one: `poi-icon-`, the glyph, a hyphen, then
/// the colour with one leading `#` dropped and its ASCII capitals written
/// small, so `mountain` in `#5D4037` is `poi-icon-mountain-5d4037`, which
/// [readMarkerImageId] reads back.
///
/// Every other character of the colour is kept as written, so a colour that is
/// no hexadecimal colour names a sprite the map answers none for.
String poiIconImageId(String glyph, String color) =>
    markerSpriteId(poiIconPrefix, glyph, color);

/// Returns the id of the marker sprite of [glyph] on a disc of [color] under
/// [prefix], as the Tile API's layers name one: the prefix, the glyph, a
/// hyphen, then the colour with one leading `#` dropped and its ASCII capitals
/// written small, so `mountain` in `#5D4037` under `poi-icon-` is
/// `poi-icon-mountain-5d4037`.
///
/// Every other character of the colour is kept as written, so a colour that is
/// no hexadecimal colour names a sprite the map answers none for. A waypoint's
/// own sprite is Geo's `waypointSpriteId`, which takes a waypoint's icon; this
/// one takes any glyph the map draws on a disc, a point of interest's or a
/// restricted stretch's, which is no waypoint icon.
String markerSpriteId(String prefix, String glyph, String color) {
  final digits = color.startsWith('#') ? color.substring(1) : color;
  final small = String.fromCharCodes([
    for (final unit in digits.codeUnits) _isCapital(unit) ? unit + 0x20 : unit,
  ]);
  return '$prefix$glyph-$small';
}

/// Returns the marker sprite the image id [id] names, drawn from [set], or
/// `null` for an id that names none (`map.icons.missing-image`).
///
/// An id names one where it is one of [markerImagePrefixes] followed by a
/// glyph name, a hyphen and six hexadecimal digits in either case, and the set
/// holds that glyph. The name is everything before the hyphen the six digits
/// follow, so a name of several words, `road-access-permit`, is read whole,
/// and holds no line terminator, as a pattern's `.` reads none. The colour is
/// `#` and the six digits as the id writes them. Any other id is left missing:
/// one under no prefix, one whose tail is no name, hyphen and six digits, and
/// one naming a glyph the set does not hold, which would draw a blank disc.
/// Every character the prefix and the tail are read for is one UTF-16 unit, so
/// the id is read unit by unit as it would be code point by code point.
MarkerImage? readMarkerImageId(String id, GlyphSet set) {
  final prefix = markerImagePrefixes
      .where((prefix) => id.startsWith(prefix))
      .firstOrNull;
  if (prefix == null) return null;
  final tail = id.substring(prefix.length);
  // A glyph name of one character at least, a hyphen, and six hexadecimal
  // digits.
  if (tail.length < _colorTail + 1) return null;
  final hex = tail.substring(tail.length - (_colorTail - 1));
  final glyph = tail.substring(0, tail.length - _colorTail);
  if (tail.codeUnitAt(tail.length - _colorTail) != 0x2d ||
      !hex.codeUnits.every(_isHexDigit) ||
      glyph.codeUnits.any(_isLineTerminator)) {
    return null;
  }
  if (!set.markup.containsKey(glyph)) return null;
  return MarkerImage(glyph, '#$hex');
}

/// Whether [unit] is a hexadecimal digit in either case.
bool _isHexDigit(int unit) =>
    (unit >= 0x30 && unit <= 0x39) ||
    (unit >= 0x61 && unit <= 0x66) ||
    (unit >= 0x41 && unit <= 0x46);

/// Whether [unit] ends a line as a pattern's `.` reads one: a line feed, a
/// carriage return, or the line or paragraph separator.
bool _isLineTerminator(int unit) =>
    unit == 0x0a || unit == 0x0d || unit == 0x2028 || unit == 0x2029;

/// Whether [unit] is an ASCII capital, `A` to `Z`.
bool _isCapital(int unit) => unit >= 0x41 && unit <= 0x5a;
