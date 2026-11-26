import 'package:meta/meta.dart';
// ignore: implementation_imports
import 'package:mountaya_geo/src/geodesy/rules/geo_equals.dart';

/// A waypoint being placed on a map: the waypoint's id, where it was placed,
/// and whether the edit's magnet placed it on one of the map's active
/// segments (`map.edit.snap`).
///
/// It is what `MapEngine.beginWaypointEdit` opens and
/// `MapEngine.endWaypointEdit` answers. Two are equal where every member is
/// the same, a position compared as every Geo value is.
@immutable
final class WaypointEdit {
  /// The edit of [waypointId], placed at [position] or not yet.
  const WaypointEdit({
    required this.waypointId,
    this.position,
    this.isSnapped = false,
  });

  /// The id of the waypoint the edit places, the app's own.
  final String waypointId;

  /// Where the waypoint was placed, `[longitude, latitude]`, or `null` before
  /// it is.
  final List<double>? position;

  /// Whether the magnet moved the waypoint onto an active segment.
  final bool isSnapped;

  @override
  bool operator ==(Object other) =>
      other is WaypointEdit &&
      other.waypointId == waypointId &&
      geoEquals(other.position, position) &&
      other.isSnapped == isSnapped;

  @override
  int get hashCode => Object.hash(waypointId, geoHash(position), isSnapped);

  @override
  String toString() =>
      'WaypointEdit(waypointId: $waypointId, position: $position, isSnapped: $isSnapped)';
}
