import '../../geodesy/rules/geo_equals.dart';
import 'search_row_payload.dart';

/// What picking a zone hands back: its id, which opens it, at its [point] and
/// framed on its [bounds] where the search answered them.
final class SearchZonePayload extends SearchRowPayload {
  /// The zone [zoneId], with its [point] and its [bounds] where it states them.
  const SearchZonePayload({required this.zoneId, this.point, this.bounds});

  /// The id the picked zone is opened by, as the Map Studio API names it.
  final String zoneId;

  /// Its anchor point, or `null` where it states none.
  final List<double>? point;

  /// Its extent, or `null` where it states none.
  final List<double>? bounds;

  @override
  bool operator ==(Object other) =>
      other is SearchZonePayload &&
      other.zoneId == zoneId &&
      geoEquals(other.point, point) &&
      geoEquals(other.bounds, bounds);

  @override
  int get hashCode =>
      Object.hash('zone', zoneId, geoHash(point), geoHash(bounds));

  @override
  String toString() =>
      'SearchZonePayload(zoneId: $zoneId, point: $point, bounds: $bounds)';
}
