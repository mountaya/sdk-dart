part of 'map_event.dart';

/// The end of the last refusal of access that stood, told once
/// (`map.events.access-standing`).
final class MapEventAccessRestored extends MapEvent {
  /// The end of the last refusal.
  const MapEventAccessRestored() : super._();

  @override
  bool operator ==(Object other) => other is MapEventAccessRestored;

  @override
  int get hashCode => (MapEventAccessRestored).hashCode;

  @override
  String toString() => 'AccessRestored()';
}
