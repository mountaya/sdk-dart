import 'package:mountaya_client/tile_schema.dart' as tile_schema;
import 'package:mountaya_geo/mountaya_geo.dart'
    show
        ItineraryStroke,
        LayerRank,
        MapPaint,
        featureColorProperty,
        featureKindProperty,
        featureWidthProperty,
        itineraryStrokeStyle;

import '../contracts/analysis_kind.dart';
import '../contracts/map_layer.dart';

/// The colour a directions result's line is drawn in.
const String directionsLineColor = '#1c7ed6';

/// The opacity an isochrone band's fill paints at.
const double isochroneFillOpacity = 0.35;

/// The colour of the outline of an isochrone band, which tells two nested
/// bands apart where their translucent fills would not.
const String isochroneOutlineColor = '#0b7285';

/// The width of an isochrone band's outline, in pixels.
const double isochroneOutlineWidth = 1;

/// The colour a matrix draws its connectors and its locations in.
const String matrixLineColor = '#7048e8';

/// The opacity a matrix's connectors paint at.
const double matrixLineOpacity = 0.55;

/// The radius of the circle a place, a point of interest or a matrix location
/// is drawn as, in pixels.
const double resultPointRadius = 6;

/// The colour of the ring around a result's circle.
const String resultPointStrokeColor = '#ffffff';

/// The width of the ring around a result's circle, in pixels.
const double resultPointStrokeWidth = 2;

/// Returns the layers a Data API result of [kind] is drawn through, from the
/// GeoJSON source of id [sourceId], each at the kind's rank and named after
/// the source and its role, in the order they stack (`map.analysis.layers`).
///
/// Directions draw a `-casing` then a `-line` in `#1c7ed6`, and suggestions an
/// `-alternative` dashed for every candidate not chosen then a `-chosen`, each
/// in the colour its feature is stamped with, all four stroked as an itinerary
/// is in [paint], at `LayerRank.itineraryLine`; isochrones a `-fill` in the
/// band's stamped colour and an `-outline`, a matrix a `-connector` at its
/// stamped width and a `-location` circle, at `LayerRank.zone`; places and
/// points of interest a `-point` circle in their stamped colour, at
/// `LayerRank.poi`. A stamped colour or width is read from the feature's own
/// property, `mtyaColor` or `mtyaWidth`, so a redrawn result needs no new
/// layer.
List<MapLayer> analysisLayers(
  AnalysisKind kind,
  String sourceId,
  MapPaint paint,
) {
  const stamped = ['get', featureColorProperty];

  MapLayer stroke(ItineraryStroke stroke, String role, {Object? filter}) {
    final style = itineraryStrokeStyle(stroke, paint: paint);
    return MapLayer(
      id: '$sourceId$role',
      type: tile_schema.TileLayerType.line,
      source: sourceId,
      rank: LayerRank.itineraryLine.rank,
      paint: style.paint,
      layout: style.layout,
      filter: filter,
    );
  }

  MapLayer point(String role, Object color, int rank, {Object? filter}) =>
      MapLayer(
        id: '$sourceId$role',
        type: tile_schema.TileLayerType.circle,
        source: sourceId,
        rank: rank,
        paint: {
          'circle-color': color,
          'circle-radius': resultPointRadius,
          'circle-stroke-color': resultPointStrokeColor,
          'circle-stroke-width': resultPointStrokeWidth,
        },
        filter: filter,
      );

  List<Object?> kindIs(String feature) => [
    '==',
    ['get', featureKindProperty],
    feature,
  ];

  return switch (kind) {
    AnalysisKind.directions => [
      stroke(const ItineraryStroke.casing(), '-casing'),
      stroke(const ItineraryStroke.line(directionsLineColor), '-line'),
    ],
    AnalysisKind.suggestions => [
      stroke(
        const ItineraryStroke.dashed(stamped),
        '-alternative',
        filter: const [
          '!',
          ['get', 'chosen'],
        ],
      ),
      stroke(
        const ItineraryStroke.line(stamped),
        '-chosen',
        filter: const ['get', 'chosen'],
      ),
    ],
    AnalysisKind.isochrones => [
      MapLayer(
        id: '$sourceId-fill',
        type: tile_schema.TileLayerType.fill,
        source: sourceId,
        rank: LayerRank.zone.rank,
        paint: const {
          'fill-color': stamped,
          'fill-opacity': isochroneFillOpacity,
        },
      ),
      MapLayer(
        id: '$sourceId-outline',
        type: tile_schema.TileLayerType.line,
        source: sourceId,
        rank: LayerRank.zone.rank,
        paint: const {
          'line-color': isochroneOutlineColor,
          'line-width': isochroneOutlineWidth,
        },
      ),
    ],
    AnalysisKind.matrix => [
      MapLayer(
        id: '$sourceId-connector',
        type: tile_schema.TileLayerType.line,
        source: sourceId,
        rank: LayerRank.zone.rank,
        paint: const {
          'line-color': matrixLineColor,
          'line-opacity': matrixLineOpacity,
          'line-width': ['get', featureWidthProperty],
        },
        layout: const {'line-cap': 'round', 'line-join': 'round'},
        filter: kindIs('matrix-connector'),
      ),
      point(
        '-location',
        matrixLineColor,
        LayerRank.zone.rank,
        filter: kindIs('matrix-location'),
      ),
    ],
    AnalysisKind.places ||
    AnalysisKind.pois => [point('-point', stamped, LayerRank.poi.rank)],
  };
}
