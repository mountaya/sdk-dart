import 'map_marker.dart';

/// The map an element's cursor marker is pinned to
/// (`map.profile.cursor-marker`): the three marker calls a map answers.
///
/// `MapEngine` is one; a map of an app's own, or a test's double recording what
/// an element writes, is another.
abstract interface class CursorMarkerTarget {
  /// Pins [marker] in place of the one pinned under its id.
  void addMarker(MapMarker marker);

  /// Changes the marker pinned under [id], each member given replacing the
  /// one held, and throws a `MapException` of kind `markerNotFound` where none is
  /// pinned under it.
  void editMarker(
    String id, {
    List<double>? position,
    String? color,
    String? glyph,
    String? label,
  });

  /// Takes off the marker pinned under [id], where one is.
  void removeMarker(String id);
}
