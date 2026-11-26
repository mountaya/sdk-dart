part of 'map_event.dart';

/// A long press on the map, or a secondary click of a pointer, told as a tap
/// is.
final class MapEventLongTap extends MapEvent {
  /// The event of a long press that fell where [tap] says, with the marker it
  /// reached.
  const MapEventLongTap(this.tap) : super._();

  /// The long press.
  final MapTap tap;

  @override
  bool operator ==(Object other) =>
      other is MapEventLongTap && other.tap == tap;

  @override
  int get hashCode => tap.hashCode;

  @override
  String toString() => 'MapLongPressed($tap)';
}
