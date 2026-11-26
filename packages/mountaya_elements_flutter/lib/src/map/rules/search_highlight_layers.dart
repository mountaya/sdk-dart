import 'package:mountaya_client/mountaya_client.dart'
    show GeoJsonLineString, GeoJsonPoint, GeoJsonPolygon;
import 'package:mountaya_client/tile_schema.dart' as tile_schema;
import 'package:mountaya_geo/mountaya_geo.dart'
    show
        GeoJsonFeature,
        GeoJsonFeatureCollection,
        HexColor,
        LayerRank,
        SearchHighlight,
        SearchPlaceHighlight,
        SearchPoiHighlight,
        SearchWayHighlight,
        poiStyleOf;

import '../contracts/map_layer.dart';
import 'read_marker_image_id.dart';

/// The source a map draws a picked search result from, and the stem of its
/// layers' ids, each the source's followed by its role.
const String searchHighlightSourceId = 'mountaya-search-highlight';

/// The glyph a place's pin carries.
const String searchHighlightPlaceGlyph = 'point';

/// The glyph a place's pin carries under a glyph set that holds no point.
const String searchHighlightFallbackGlyph = 'map-pin';

/// The size a pin's sprite is drawn at, the size the tiles draw a point of
/// interest at, so the two overlap where both are drawn.
const double searchHighlightPinSize = 0.7;

/// The blur of the halo under a way's line, a soft wash of the accent that
/// lifts it off whatever it runs over, in pixels.
const double searchHighlightHaloBlur = 6;

/// The opacity of the halo under a way's line.
const double searchHighlightHaloOpacity = 0.25;

/// The width of the halo under a way's line, in pixels.
const double searchHighlightHaloWidth = 16;

/// The colour of the white casing that parts a way's line from the tiles' own
/// lines.
const String searchHighlightCasingColor = '#ffffff';

/// The width of the casing under a way's line, in pixels.
const double searchHighlightCasingWidth = 8;

/// The width of a way's line, in the accent, in pixels.
const double searchHighlightLineWidth = 5;

/// The radius of the dot at each end of a way's line, in pixels.
const double searchHighlightEndRadius = 5;

/// The width of the white ring around the dot at each end of a way's line, in
/// pixels.
const double searchHighlightEndStrokeWidth = 2;

/// The dash a way's extent is outlined with, a faint wash of the accent
/// outlined dashed and thinner than a line, so it reads as an approximate
/// extent rather than the way itself.
const List<double> searchHighlightExtentDash = [2, 2];

/// The opacity of the wash over a way's extent.
const double searchHighlightExtentFillOpacity = 0.08;

/// The width of the dashed outline of a way's extent, in pixels.
const double searchHighlightExtentWidth = 2;

/// A turn, in degrees: a box across the antimeridian is traced with its east
/// edge a turn further east.
const double _turnDegrees = 360;

/// Returns what a map draws for [highlight], the result a reader picked from
/// a search, in [accent] (`map.search.result-highlight`): the features of its
/// one source, and its layers in the order they stack, every one at the
/// chrome band, `LayerRank.chrome`, above every content band.
///
/// - A place is a pin, the marker sprite of [searchHighlightPlaceGlyph] in the
///   accent, or of [searchHighlightFallbackGlyph] where the map's glyph set
///   holds no point, [hasPointGlyph], named as `poi-icon-` followed by the
///   glyph, a hyphen and the colour's six small hexadecimal digits, drawn
///   whatever it overlaps (`map.icons.marker-sprite`).
/// - A point of interest is the pin of its category's own glyph in its
///   category's own colour (`poiStyleOf`), its feature carrying its
///   `category`; one of no category the table styles is pinned as a place.
/// - A way with a line of two positions or more is that line under a halo in
///   the accent and a white casing, with a dot at each of its two ends, which
///   read the collection's points alone, since a circle is drawn at every
///   position of whatever it reads; else its extent, a rectangle washed in the
///   accent and outlined dashed, traced with its east edge a turn further east
///   where its west edge lies east of its east one, so it runs the short way
///   across the antimeridian; else, where the extent has an edge at no finite
///   coordinate, no height, or no width once traced, a place's pin at its
///   anchor.
(GeoJsonFeatureCollection, List<MapLayer>) searchHighlightLayers(
  SearchHighlight highlight,
  HexColor accent, {
  required bool hasPointGlyph,
}) {
  (GeoJsonFeatureCollection, List<MapLayer>) placePin(List<double> point) =>
      _pin(
        'place',
        point,
        hasPointGlyph
            ? searchHighlightPlaceGlyph
            : searchHighlightFallbackGlyph,
        accent.hex,
        const {},
      );
  switch (highlight) {
    case SearchPoiHighlight(:final point, :final category?):
      final style = poiStyleOf(category);
      if (style == null) return placePin(point);
      return _pin('poi', point, style.glyph, style.color.hex, {
        'category': category.value,
      });
    case SearchPoiHighlight(:final point):
      return placePin(point);
    case SearchWayHighlight(:final anchor, :final coordinates, :final bounds):
      if (coordinates != null && coordinates.length >= 2) {
        return _wayLine(coordinates, accent.hex);
      }
      final extent = _tracedExtent(bounds);
      if (extent != null) return _wayExtent(extent, accent.hex);
      return placePin(anchor);
    case SearchPlaceHighlight(:final point):
      return placePin(point);
    default:
      // A kind of highlight a later Geo adds draws nothing here until this
      // rule learns it.
      return (GeoJsonFeatureCollection(const []), const []);
  }
}

/// A pin of [glyph] on a disc of [color] at [point], its feature carrying
/// [properties], as the layer of [role].
(GeoJsonFeatureCollection, List<MapLayer>) _pin(
  String role,
  List<double> point,
  String glyph,
  String color,
  Map<String, Object?> properties,
) => (
  GeoJsonFeatureCollection([
    GeoJsonFeature(geometry: GeoJsonPoint(point), properties: properties),
  ]),
  [
    _layer(
      role,
      tile_schema.TileLayerType.symbol,
      layout: {
        'icon-allow-overlap': true,
        'icon-ignore-placement': true,
        'icon-image': poiIconImageId(glyph, color),
        'icon-size': searchHighlightPinSize,
      },
    ),
  ],
);

/// A way's line, haloed and cased, with a dot at each of its two ends, the
/// dots reading the collection's points alone.
(GeoJsonFeatureCollection, List<MapLayer>) _wayLine(
  List<List<double>> coordinates,
  String accent,
) {
  const rounded = {'line-cap': 'round', 'line-join': 'round'};
  return (
    GeoJsonFeatureCollection([
      GeoJsonFeature(
        geometry: GeoJsonLineString(coordinates),
        properties: const {},
      ),
      GeoJsonFeature(
        geometry: GeoJsonPoint(coordinates.first),
        properties: const {},
      ),
      GeoJsonFeature(
        geometry: GeoJsonPoint(coordinates.last),
        properties: const {},
      ),
    ]),
    [
      _layer(
        'halo',
        tile_schema.TileLayerType.line,
        paint: {
          'line-blur': searchHighlightHaloBlur,
          'line-color': accent,
          'line-opacity': searchHighlightHaloOpacity,
          'line-width': searchHighlightHaloWidth,
        },
        layout: rounded,
      ),
      _layer(
        'casing',
        tile_schema.TileLayerType.line,
        paint: const {
          'line-color': searchHighlightCasingColor,
          'line-width': searchHighlightCasingWidth,
        },
        layout: rounded,
      ),
      _layer(
        'line',
        tile_schema.TileLayerType.line,
        paint: {'line-color': accent, 'line-width': searchHighlightLineWidth},
        layout: rounded,
      ),
      _layer(
        'endpoints',
        tile_schema.TileLayerType.circle,
        paint: {
          'circle-color': accent,
          'circle-radius': searchHighlightEndRadius,
          'circle-stroke-color': searchHighlightCasingColor,
          'circle-stroke-width': searchHighlightEndStrokeWidth,
        },
        filter: const [
          '==',
          ['geometry-type'],
          'Point',
        ],
      ),
    ],
  );
}

/// A way's extent as traced, `[west, south, east, north]`, washed in the
/// accent and outlined dashed.
(GeoJsonFeatureCollection, List<MapLayer>) _wayExtent(
  List<double> extent,
  String accent,
) {
  final [west, south, east, north] = extent;
  final ring = [
    [west, south],
    [east, south],
    [east, north],
    [west, north],
    [west, south],
  ];
  return (
    GeoJsonFeatureCollection([
      GeoJsonFeature(geometry: GeoJsonPolygon([ring]), properties: const {}),
    ]),
    [
      _layer(
        'bounds-fill',
        tile_schema.TileLayerType.fill,
        paint: {
          'fill-color': accent,
          'fill-opacity': searchHighlightExtentFillOpacity,
        },
      ),
      _layer(
        'bounds',
        tile_schema.TileLayerType.line,
        paint: {
          'line-color': accent,
          'line-dasharray': searchHighlightExtentDash,
          'line-width': searchHighlightExtentWidth,
        },
      ),
    ],
  );
}

/// A layer of the highlight's source at the chrome band, as the layer of
/// [role].
MapLayer _layer(
  String role,
  tile_schema.TileLayerType type, {
  Map<String, Object?> paint = const {},
  Map<String, Object?> layout = const {},
  Object? filter,
}) => MapLayer(
  id: '$searchHighlightSourceId-$role',
  type: type,
  source: searchHighlightSourceId,
  rank: LayerRank.chrome.rank,
  paint: paint,
  layout: layout,
  filter: filter,
);

/// A way's extent, [bounds], as the rectangle the highlight traces, or `null`
/// where it traces none and the way is pinned at its anchor.
///
/// A box whose west edge lies east of its east edge crosses the antimeridian,
/// as GeoJSON writes one, and is traced with its east edge a turn further
/// east, past 180, so the ring runs the short way over the line. A box that is
/// not four finite numbers, a south edge not south of its north edge, or an
/// east edge as traced not east of its west edge is none: the last holds two
/// meridians that are one however they are written, an outline nobody sees.
List<double>? _tracedExtent(List<double>? bounds) {
  if (bounds case [
    final west,
    final south,
    final east,
    final north,
  ] when bounds.every((edge) => edge.isFinite)) {
    final tracedEast = west > east ? east + _turnDegrees : east;
    if (south >= north || tracedEast <= west) return null;
    return [west, south, tracedEast, north];
  }
  return null;
}
