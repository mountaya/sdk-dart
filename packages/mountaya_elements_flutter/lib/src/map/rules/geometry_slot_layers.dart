import 'package:mountaya_client/tile_schema.dart' as tile_schema;
import 'package:mountaya_geo/mountaya_geo.dart'
    show ItineraryStroke, MapPaint, itineraryStrokeStyle;

import '../contracts/geometry_slot.dart';
import '../contracts/map_layer.dart';
import 'analysis_layers.dart';

/// Returns the layers [slot] draws its geometry with, in [color], from its
/// own source, at its band, in the order they stack (`map.geometry.layers`):
/// the itinerary's cased line in [paint], a `-casing` then a `-line` in the
/// slot's colour, and, for the highlight alone, a `-point` circle drawn only
/// for a point or a multi-point, in its colour, ringed in the paint's casing
/// colour, since a picked place is a point.
List<MapLayer> geometrySlotLayers(
  GeometrySlot slot,
  String color,
  MapPaint paint,
) {
  final source = slot.sourceId;

  MapLayer stroke(ItineraryStroke stroke, String role) {
    final style = itineraryStrokeStyle(stroke, paint: paint);
    return MapLayer(
      id: '$source$role',
      type: tile_schema.TileLayerType.line,
      source: source,
      rank: slot.rank,
      paint: style.paint,
      layout: style.layout,
    );
  }

  return [
    stroke(const ItineraryStroke.casing(), '-casing'),
    stroke(ItineraryStroke.line(color), '-line'),
    if (slot == GeometrySlot.highlight)
      MapLayer(
        id: '$source-point',
        type: tile_schema.TileLayerType.circle,
        source: source,
        rank: slot.rank,
        paint: {
          'circle-color': color,
          'circle-radius': resultPointRadius,
          'circle-stroke-color': paint.itinerary.casingColor,
          'circle-stroke-width': resultPointStrokeWidth,
        },
        filter: const [
          'in',
          ['geometry-type'],
          [
            'literal',
            ['Point', 'MultiPoint'],
          ],
        ],
      ),
  ];
}
