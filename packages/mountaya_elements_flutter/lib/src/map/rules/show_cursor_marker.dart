import '../contracts/cursor_marker_pin.dart';
import '../contracts/cursor_marker_point.dart';
import '../contracts/cursor_marker_target.dart';
import '../contracts/map_exception.dart';
import '../contracts/map_marker.dart';
import '../contracts/map_exception_kind.dart';

/// Pins an element's cursor marker on [map] where the cursor stands, [point],
/// and answers what the marker is drawn with (`map.profile.cursor-marker`).
///
/// A marker the element added, [pinned], drawn with the point's colour and
/// glyph, is moved by editing its position, so a label opened on it stays
/// open; one whose colour or glyph changed is added again, since an edit
/// cannot take a colour off, and so is one something else took down, the
/// edit finding no marker. It throws what the map throws for a write it
/// refuses, but a missing marker on an edit.
CursorMarkerPin showCursorMarker(
  CursorMarkerTarget map,
  CursorMarkerPin? pinned,
  CursorMarkerPoint point,
) {
  final position = point.lngLat.take(2).toList();
  final drawn = CursorMarkerPin(color: point.color, glyph: point.glyph);
  if (pinned == drawn) {
    try {
      map.editMarker(point.id, position: position);
      return drawn;
    } on MapException catch (refused) {
      // The marker is gone, and is added again below.
      if (refused.kind != MapExceptionKind.markerNotFound) rethrow;
    }
  }
  map.addMarker(
    MapMarker(
      id: point.id,
      position: position,
      color: point.color,
      glyph: point.glyph,
    ),
  );
  return drawn;
}
