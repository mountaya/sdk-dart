import '../contracts/cursor_marker_pin.dart';
import '../contracts/cursor_marker_target.dart';

/// Takes an element's cursor marker, pinned under [id], down from [map] where
/// the cursor no longer stands or the element goes
/// (`map.profile.cursor-marker`), only where the element added it, [pinned]: a
/// marker another holder of the id pinned is never its to take.
///
/// The element holds no marker after it.
void hideCursorMarker(
  CursorMarkerTarget map,
  CursorMarkerPin? pinned,
  String id,
) {
  if (pinned == null) return;
  map.removeMarker(id);
}
