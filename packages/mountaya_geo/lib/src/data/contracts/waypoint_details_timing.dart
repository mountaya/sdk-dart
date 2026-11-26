import 'package:meta/meta.dart';

/// When a place is to be reached by, and how long is spent there, as a
/// waypoint states it (`geo.data.itinerary-waypoints`): each member `null`
/// where the waypoint states nothing of it.
///
/// Two are equal where they hold the same instant and the same seconds.
@immutable
final class WaypointDetailsTiming {
  /// The timing of a place, each member `null` where it states none.
  const WaypointDetailsTiming({this.cutoffAt, this.stopDuration});

  /// The instant the place is to be reached by, carried unwritten, since
  /// writing it needs a time zone only the caller holds.
  final DateTime? cutoffAt;

  /// The whole seconds planned at the place.
  final int? stopDuration;

  @override
  bool operator ==(Object other) =>
      other is WaypointDetailsTiming &&
      other.cutoffAt == cutoffAt &&
      other.stopDuration == stopDuration;

  @override
  int get hashCode => Object.hash(cutoffAt, stopDuration);

  @override
  String toString() =>
      'WaypointDetailsTiming(cutoffAt: $cutoffAt, stopDuration: $stopDuration)';
}
