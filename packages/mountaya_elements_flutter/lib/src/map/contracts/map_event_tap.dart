part of 'map_event.dart';

/// A tap on the map, with the place and the point of the view it fell at and
/// the topmost marker within its reach.
final class MapEventTap extends MapEvent {
  /// The event of a tap that fell where [tap] says, with the marker it
  /// reached.
  const MapEventTap(this.tap) : super._();

  /// Where the tap fell, on the map and in the view, and the marker it reached.
  final MapTap tap;

  @override
  bool operator ==(Object other) => other is MapEventTap && other.tap == tap;

  @override
  int get hashCode => tap.hashCode;

  @override
  String toString() => 'MapTapped($tap)';
}
