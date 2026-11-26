import 'package:flutter_test/flutter_test.dart';
import 'package:mountaya_client/tile_schema.dart' as tile_schema;
import 'package:mountaya_elements_flutter/mountaya_elements_flutter.dart';

/// A filter's value whose comparisons are counted, the same as any other of
/// its kind.
final class _Counted {
  int comparisons = 0;

  @override
  bool operator ==(Object other) {
    comparisons += 1;
    return other is _Counted;
  }

  @override
  int get hashCode => 0;
}

MapLayer _layer(Object filter) => MapLayer(
  id: 'zone-fills',
  type: tile_schema.TileLayerType.fill,
  source: 'zones',
  rank: 300,
  paint: const {'fill-color': '#1c7ed6'},
  filter: ['==', 'kind', filter],
);

void main() {
  test('a layer compared with itself, as the renderer compares the layer it '
      'drew each frame, reads none of its members', () {
    final counted = _Counted();
    final layer = _layer(counted);
    expect(layer == layer, isTrue);
    expect(counted.comparisons, 0);
  });

  test('two layers stating the same are equal, member by member', () {
    final first = _Counted();
    final second = _Counted();
    expect(_layer(first) == _layer(second), isTrue);
    expect(first.comparisons + second.comparisons, 1);
  });
}
