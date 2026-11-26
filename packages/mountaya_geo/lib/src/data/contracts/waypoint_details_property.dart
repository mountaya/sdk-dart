import 'package:meta/meta.dart';
import 'package:mountaya_client/rest_schema.dart' as rest_schema;

/// One of a waypoint's own fields: its [key], its [label], its [value] and
/// the [format] its author declared (`geo.data.itinerary-waypoints`).
///
/// Two are equal where every member is written alike.
@immutable
final class WaypointDetailsProperty {
  /// The field [key], shown as [label], holding [value], read by [format].
  const WaypointDetailsProperty({
    required this.key,
    required this.label,
    required this.value,
    this.format,
  });

  /// The field's key, unique within its place.
  final String key;

  /// The words the field is shown with.
  final String label;

  /// The field's value, as written.
  final String value;

  /// How the value is to be read, `null` where its author declares none.
  final rest_schema.WaypointPropertyFormat? format;

  @override
  bool operator ==(Object other) =>
      other is WaypointDetailsProperty &&
      other.key == key &&
      other.label == label &&
      other.value == value &&
      other.format == format;

  @override
  int get hashCode => Object.hash(key, label, value, format);

  @override
  String toString() =>
      'WaypointDetailsProperty($key, $label, $value, format: $format)';
}
