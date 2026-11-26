import 'package:meta/meta.dart';

/// One field a place's author published, as a card and a waypoint table state
/// it (`geo.profile.waypoint-property-value`): its key, the label its author
/// gave it, its value written by the format its author declared, and the
/// address a renderer may anchor it by, only where it is declared a link and
/// its value is a web address.
///
/// Two are equal where every text is written alike, or absent on both.
@immutable
final class WaypointField {
  /// The field [key], shown as [label], reading [value], anchored by [href].
  const WaypointField({
    required this.key,
    required this.label,
    required this.value,
    this.href,
  });

  /// The field's key, unique within its place.
  final String key;

  /// The field's name as a reader reads it.
  final String label;

  /// The field's value as `waypointPropertyValue` writes it.
  final String value;

  /// The address a renderer anchors the field by, `null` where it is no link.
  final String? href;

  @override
  bool operator ==(Object other) =>
      other is WaypointField &&
      other.key == key &&
      other.label == label &&
      other.value == value &&
      other.href == href;

  @override
  int get hashCode => Object.hash(key, label, value, href);

  @override
  String toString() => 'WaypointField($key, $label, $value, href: $href)';
}
