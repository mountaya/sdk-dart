import 'package:meta/meta.dart';
import 'package:mountaya_client/rest_schema.dart' as rest_schema;

/// One service a place's card states (`geo.profile.waypoint-card`): the
/// wire's own value, which names its glyph, and the reader's name for it, or
/// the value itself where the reader's words hold none.
///
/// Two are equal where both are written alike.
@immutable
final class WaypointCardFactsService {
  /// The service [amenity], named [name].
  const WaypointCardFactsService({required this.amenity, required this.name});

  /// The service as the wire spells it.
  final rest_schema.WaypointAmenity amenity;

  /// The reader's name for it.
  final String name;

  @override
  bool operator ==(Object other) =>
      other is WaypointCardFactsService &&
      other.amenity == amenity &&
      other.name == name;

  @override
  int get hashCode => Object.hash(amenity, name);

  @override
  String toString() => 'WaypointCardFactsService($amenity, $name)';
}
