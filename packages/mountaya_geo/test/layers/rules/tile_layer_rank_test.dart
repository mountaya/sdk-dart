import 'package:mountaya_client/tile_schema.dart' as tile_schema;
import 'package:mountaya_geo/mountaya_geo.dart';
import 'package:test/test.dart';

void main() {
  tile_schema.TileLayer layer(String sourceLayer, {String type = 'fill'}) =>
      tile_schema.TileLayer(
        id: 'layer',
        key: '',
        layout: null,
        paint: null,
        source_layer: sourceLayer,
        type: tile_schema.TileLayerType(type),
        zoom_max: 22,
        zoom_min: 0,
      );

  test('reads a patched table, its own bands and the shipped ones', () {
    final ranks = {
      ...tileSourceLayerRanks,
      'acme_avalanche': LayerRank.poi.rank + 2,
    };
    expect(tileLayerRank(layer('acme_avalanche'), ranks: ranks), 82);
    expect(tileLayerRank(layer('itinerary_lines'), ranks: ranks), 50);
    expect(tileLayerRank(layer('acme_avalanche')), LayerRank.overlay.rank);
  });

  test('ranks a hillshade as the terrain whatever the table says', () {
    expect(
      tileLayerRank(
        layer('acme_relief', type: 'hillshade'),
        ranks: {'acme_relief': 95},
      ),
      LayerRank.hillshade.rank,
    );
  });

  test('matches a source layer exactly, letter case included', () {
    expect(tileLayerRank(layer('Itinerary_Lines')), LayerRank.overlay.rank);
  });

  // `CONTRACT-GAPS.md`: two spellings of one text under canonical equivalence
  // are two texts, a Dart string comparing what was written.
  test('a source layer canonically equivalent to one the table names is not '
      'it', () {
    final ranks = {...tileSourceLayerRanks, 'caf\u00e9': 42};
    expect(tileLayerRank(layer('caf\u00e9'), ranks: ranks), 42);
    expect(
      tileLayerRank(layer('cafe\u0301'), ranks: ranks),
      LayerRank.overlay.rank,
    );
  });

  test('keeps the shipped table from being changed in place', () {
    expect(() => tileSourceLayerRanks['fills'] = 1, throwsUnsupportedError);
    expect(MapPaint.standard.layerRanks, tileSourceLayerRanks);
  });

  test('declares the source layers the ranks name as points of interest', () {
    for (final layer in poiSourceLayers) {
      expect(tileSourceLayerRanks[layer], LayerRank.poi.rank);
    }
  });
}
