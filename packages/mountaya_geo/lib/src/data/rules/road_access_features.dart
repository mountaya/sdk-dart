import 'dart:math' as math;

import 'package:mountaya_client/mountaya_client.dart';
import 'package:mountaya_client/rest_schema.dart' as rest_schema;

import '../../camera/rules/lines_of.dart';
import '../../layers/contracts/geo_json_feature.dart';
import 'road_access_kind_of.dart';

/// A segment's restricted stretches cut out of its [geometry]
/// (`geo.data.road-access-stretches`): one LineString feature per piece,
/// whose property `kind` is its stretch's `RoadAccessKind` as the contract
/// spells it, `local-access`, the property the itinerary tiles' restricted
/// stretches carry, so a line drawn live and a saved one are striped by the
/// same layers.
///
/// [info] is the segment's `road_access_info`, as REST answers it, and `null`
/// or no stretch cuts nothing. The lines [geometry] holds, a LineString, each
/// line of a MultiLineString and the lines a GeometryCollection holds, in
/// order, are laid end to end, a geometry that is no line counting for
/// nothing, and a stretch's two indexes count their positions, both included.
/// A stretch is cut into one piece per line it touches and never across the
/// gap between two lines, each piece clamped to its line, so an index before
/// the first position or past the last reads the geometry's end. A piece of
/// fewer than two positions, which covers no length, is left out, and so is a
/// stretch whose values name no kind ([roadAccessKindOf]), a value the table
/// does not name reading as `restricted`.
///
/// The pieces are in the order [info] lists the stretches, a stretch's in the
/// order of its lines, each position as the geometry writes it.
List<GeoJsonFeature> roadAccessFeatures(
  GeoJsonGeometry? geometry,
  List<rest_schema.RoadAccessInfo>? info,
) {
  if (info == null || info.isEmpty) return const [];
  final lines = linesOf(geometry);
  final features = <GeoJsonFeature>[];
  for (final stretch in info) {
    final kind = roadAccessKindOf(stretch.values);
    if (kind == null) continue;
    // The index of each line's first position, the lines laid end to end.
    var offset = 0;
    for (final line in lines) {
      final last = offset + line.length - 1;
      final from = math.max(stretch.from_index, offset);
      final to = math.min(stretch.to_index, last);
      if (to > from) {
        features.add(
          GeoJsonFeature(
            geometry: GeoJsonLineString(
              List.unmodifiable(line.sublist(from - offset, to - offset + 1)),
            ),
            properties: {'kind': kind.id},
          ),
        );
      }
      offset = last + 1;
    }
  }
  return features;
}
