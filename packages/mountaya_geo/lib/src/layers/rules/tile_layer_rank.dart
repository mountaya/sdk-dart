import 'package:mountaya_client/tile_schema.dart' as tile_schema;

import '../contracts/layer_rank.dart';
import '../contracts/tile_layer.dart';

/// The source layers of the base map's vector tiles that carry points of
/// interest, `road` among them for its parking aisles.
///
/// A query of the features under a pointer names the same set the ranks name,
/// so it is published rather than restated.
const List<String> poiSourceLayers = [
  'parking',
  'poi_accommodation',
  'poi_food',
  'poi_healthcare',
  'poi_tourism',
  'road',
  'street_furniture',
];

/// The band each source layer Mountaya draws from takes
/// (`geo.layers.order`): an itinerary's lines, points and restricted
/// stretches, the zones' fills, and every point-of-interest source layer.
///
/// It is a table a consumer patches rather than one fixed here: an app whose
/// own tiles draw above the points of interest and beneath an itinerary's
/// waypoints hands [tileLayerRank] `{...tileSourceLayerRanks, 'my_overlay':
/// LayerRank.poi.rank + 2}`, and `MapPaint` holds it as `layerRanks`, patched
/// the same way. The table itself cannot be changed in place, so one
/// consumer's patch never reaches another's map.
final Map<String, int> tileSourceLayerRanks = Map.unmodifiable({
  'itinerary_lines': LayerRank.itineraryLine.rank,
  'itinerary_points': LayerRank.itineraryPoint.rank,
  'itinerary_restrictions': LayerRank.itineraryRestriction.rank,
  'fills': LayerRank.zone.rank,
  for (final layer in poiSourceLayers) layer: LayerRank.poi.rank,
});

/// The rank [layer] of a tile specification draws at (`geo.layers.order`): a
/// hillshade at [LayerRank.hillshade] whatever source layer its tiles ride in,
/// since it shades the terrain, and any other the rank [ranks] gives its
/// `source_layer`, [LayerRank.overlay] for one the table does not know.
///
/// [ranks] is [tileSourceLayerRanks] where none is given. The source layer is
/// matched exactly, letter case included.
int tileLayerRank(TileLayer layer, {Map<String, int>? ranks}) {
  if (layer.type == tile_schema.TileLayerType.hillshade) {
    return LayerRank.hillshade.rank;
  }
  return (ranks ?? tileSourceLayerRanks)[layer.source_layer] ??
      LayerRank.overlay.rank;
}
