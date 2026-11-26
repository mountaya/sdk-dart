import 'package:mountaya_client/tile_schema.dart' as tile_schema;
import 'package:mountaya_geo/mountaya_geo.dart'
    show
        LayerRank,
        RoadAccessKind,
        ZoomBounds,
        roadAccessColor,
        roadAccessGlyph,
        waypointIconPrefix;

import '../contracts/map_layer.dart';
import 'read_marker_image_id.dart';
import 'read_road_access_stripe_image_id.dart';

/// The source layer an itinerary's tiles carry its lines in.
const String itineraryLineSourceLayer = 'itinerary_lines';

/// The source layer an itinerary's tiles carry its waypoints in.
const String itineraryPointSourceLayer = 'itinerary_points';

/// The source layer an itinerary's tiles carry its restricted stretches in,
/// one line feature per stretch carrying its `kind`, which no specification
/// declares a layer for, so a map draws it with layers of its own.
const String itineraryRestrictionSourceLayer = 'itinerary_restrictions';

/// The ending of the id of the white halo drawn beneath an itinerary's line,
/// which shares the line's source layer, so its id alone tells the two apart.
const String itineraryCasingSuffix = '-casing';

/// The opacity the stripes paint at: below full, so the route under them
/// shows through a little and a stretch reads as a mark on the route rather
/// than a second line.
const double roadAccessStripeOpacity = 0.9;

/// The scale of a kind's 48-pixel warning sprite to the size a waypoint's
/// marker is drawn at, so a warning on the route reads as clearly as the stops
/// along it.
const double roadAccessIconSize = 0.7;

/// The width a renderer draws a line that states none at, in pixels: the
/// width of the stripes over such a line, which then cover the route they
/// mark.
const double unstatedLineWidth = 1;

/// The ending of the id of the layer a source's restricted stretches are
/// striped on, after the line's.
const String roadAccessStripeLayerSuffix = '__road-access-stripe';

/// The ending of the id of the layer a source's restricted-stretch warnings
/// are drawn on, after the line's.
const String roadAccessIconLayerSuffix = '__road-access-icon';

/// Returns the two layers an itinerary [source]'s restricted stretches are
/// drawn on, each at its rank, or none for a source that draws no itinerary
/// line (`map.road-access.layers`).
///
/// The pair stands beside the source's first `itinerary_lines` layer that is
/// a line and no casing (an id ending in `-casing`), binds that line's source,
/// its own where it names one, and reads the `itinerary_restrictions` source
/// layer; its ids are the line's followed by `__road-access-stripe` and
/// `__road-access-icon`. The stripes are a line at the line's width, 1 where it
/// states none, and in its zoom window, with round caps and joins, painting
/// each stretch's kind's stripe pattern (`road-access-stripe-` then the kind)
/// at 0.9, at `LayerRank.itineraryRestriction`. The icons stamp each kind's
/// warning sprite, its glyph on a disc of its colour as
/// `map.icons.missing-image` names it, at a size of 0.7, upright and giving
/// way to one another, at the middle of each stretch, in the zoom window of
/// the source's first `itinerary_points` layer or the line's where it has
/// none, at `LayerRank.itineraryPoint`. Each image is matched on the feature's
/// `kind` over [RoadAccessKind.values], most severe first, and a kind the
/// table does not name draws as `restricted`. Where [isShown] is false, the
/// host hid the stretches, and both are born hidden.
List<MapLayer> roadAccessLayersOf(
  tile_schema.TileSource source, {
  bool isShown = true,
}) {
  final line = source.layers
      .where(
        (layer) =>
            layer.source_layer == itineraryLineSourceLayer &&
            layer.type == tile_schema.TileLayerType.line &&
            !layer.id.endsWith(itineraryCasingSuffix),
      )
      .firstOrNull;
  if (line == null) return const [];
  final sourceId = line.source ?? source.id;
  final points =
      source.layers
          .where((layer) => layer.source_layer == itineraryPointSourceLayer)
          .firstOrNull ??
      line;
  final linePaint = line.paint;
  final width = linePaint != null && linePaint.containsKey('line-width')
      ? linePaint['line-width']
      : unstatedLineWidth;
  return [
    MapLayer(
      id: '${line.id}$roadAccessStripeLayerSuffix',
      type: tile_schema.TileLayerType.line,
      source: sourceId,
      sourceLayer: itineraryRestrictionSourceLayer,
      rank: LayerRank.itineraryRestriction.rank,
      paint: {
        'line-opacity': roadAccessStripeOpacity,
        'line-pattern': _kindMatch(roadAccessStripeImageId),
        'line-width': width,
      },
      layout: {
        'line-cap': 'round',
        'line-join': 'round',
        if (!isShown) 'visibility': 'none',
      },
      zoom: ZoomBounds(
        minZoom: line.zoom_min.toDouble(),
        maxZoom: line.zoom_max.toDouble(),
      ),
    ),
    MapLayer(
      id: '${line.id}$roadAccessIconLayerSuffix',
      type: tile_schema.TileLayerType.symbol,
      source: sourceId,
      sourceLayer: itineraryRestrictionSourceLayer,
      rank: LayerRank.itineraryPoint.rank,
      paint: const {'icon-opacity': 1},
      layout: {
        'icon-allow-overlap': false,
        'icon-ignore-placement': false,
        'icon-image': _kindMatch(roadAccessIconImageId),
        'icon-rotation-alignment': 'viewport',
        'icon-size': roadAccessIconSize,
        'symbol-placement': 'line-center',
        if (!isShown) 'visibility': 'none',
      },
      zoom: ZoomBounds(
        minZoom: points.zoom_min.toDouble(),
        maxZoom: points.zoom_max.toDouble(),
      ),
    ),
  ];
}

/// Returns the id of the image a restricted stretch of [kind] is marked
/// with: the marker sprite of its glyph on a disc of its colour,
/// `section-icon-road-access-permit-9c36b5`, which the map draws as it draws a
/// waypoint's (`map.icons.missing-image`).
String roadAccessIconImageId(RoadAccessKind kind) => markerSpriteId(
  waypointIconPrefix,
  roadAccessGlyph(kind),
  roadAccessColor(kind).hex,
);

/// A `match` on a feature's `kind` answering [answer] for each kind, most
/// severe first, and `restricted`'s for a kind the table does not name.
List<Object?> _kindMatch(String Function(RoadAccessKind kind) answer) => [
  'match',
  ['get', 'kind'],
  for (final kind in RoadAccessKind.values) ...[kind.id, answer(kind)],
  answer(RoadAccessKind.restricted),
];
