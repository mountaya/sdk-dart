import 'package:meta/meta.dart';
// ignore: implementation_imports
import 'package:mountaya_geo/src/geodesy/rules/geo_equals.dart';

/// The glyph an element's cursor marker is drawn with where its caller names
/// none: the filled pin, which stands in the control set alone, so on a map
/// drawing the bundled marker set the marker is the pin's dot.
const String cursorMarkerGlyph = 'pin-filled';

/// The id a profile pins its cursor marker under where its caller names
/// none, so a profile and two tables over one map never move or take down
/// each other's marker.
const String profileCursorMarkerId = 'mtya-profile-cursor';

/// The id a segment table pins its cursor marker under where its caller
/// names none.
const String segmentTableCursorMarkerId = 'mtya-segment-table-cursor';

/// The id a waypoint table pins its cursor marker under where its caller
/// names none.
const String waypointTableCursorMarkerId = 'mtya-waypoint-table-cursor';

/// Where an element's cursor stands and how its marker is drawn
/// (`map.profile.cursor-marker`): the id the marker is pinned under, the
/// position of the sample the cursor stands on, its colour, `null` for the
/// map's own accent, and its glyph.
@immutable
final class CursorMarkerPoint {
  /// The cursor of the marker [id], standing at [lngLat].
  const CursorMarkerPoint({
    required this.id,
    required this.lngLat,
    this.color,
    this.glyph = cursorMarkerGlyph,
  });

  /// The id the marker is pinned under.
  final String id;

  /// Where the cursor stands, `[longitude, latitude]`, an altitude after them
  /// ignored.
  final List<double> lngLat;

  /// The pin's colour, `null` for the map's own accent.
  final String? color;

  /// The name of the glyph the pin carries.
  final String glyph;

  @override
  bool operator ==(Object other) =>
      other is CursorMarkerPoint &&
      other.id == id &&
      geoEquals(other.lngLat, lngLat) &&
      other.color == color &&
      other.glyph == glyph;

  @override
  int get hashCode => Object.hash(id, geoHash(lngLat), color, glyph);

  @override
  String toString() =>
      'CursorMarkerPoint($id, $lngLat, color: $color, glyph: $glyph)';
}
