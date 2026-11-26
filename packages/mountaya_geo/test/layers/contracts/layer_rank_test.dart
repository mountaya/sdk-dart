import 'package:mountaya_geo/mountaya_geo.dart';
import 'package:test/test.dart';

/// `geo.layers.order` declares the twelve bands, `layerRankBands`, which its conformance runner
/// holds; these hold their spacing and the source-layer table against them.
void main() {
  test(
    'twelve bands, ten apart from 10 to 100 but for the focus at 52 and the restricted '
    'stretches at 55',
    () {
      expect(
        [for (final band in LayerRank.values) band.rank],
        [10, 20, 30, 40, 50, 52, 55, 60, 70, 80, 90, 100],
      );
      expect(LayerRank.hillshade.rank, 10);
      expect(LayerRank.overlay.rank, 20);
      expect(LayerRank.itineraryFocus.rank, 52);
      expect(LayerRank.itineraryRestriction.rank, 55);
    },
  );

  test('every rank of the source-layer table is the number of one band', () {
    for (final MapEntry(:key, :value) in tileSourceLayerRanks.entries) {
      expect(
        [
          for (final band in LayerRank.values)
            if (band.rank == value) band,
        ],
        hasLength(1),
        reason: key,
      );
    }
  });
}
