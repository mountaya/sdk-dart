import 'package:flutter_test/flutter_test.dart';
import 'package:mountaya_client/tile_schema.dart' as tile_schema;
import 'package:mountaya_elements_flutter/src/map/contracts/map_layer.dart';
import 'package:mountaya_elements_flutter/src/map/engines/map_layer_registry.dart';

MapLayer _layer(String id, int rank, {String color = '#000000'}) => MapLayer(
  id: id,
  type: tile_schema.TileLayerType.line,
  source: 'trail',
  rank: rank,
  paint: {'line-color': color},
);

void main() {
  test('a layer placed again at the rank it holds keeps its place, and at '
      'another is placed anew, last', () {
    final registry = MapLayerRegistry()
      ..add(_layer('a', 10))
      ..add(_layer('b', 10))
      ..add(_layer('c', 20));
    List<String> placed() => [for (final layer in registry.placement) layer.id];
    List<String> drawn() => [for (final layer in registry.layers) layer.id];

    registry.add(_layer('a', 10, color: '#ff0000'));
    expect(placed(), ['a', 'b', 'c']);
    expect(drawn(), ['a', 'b', 'c']);
    expect(registry.layer('a')?.paint, {'line-color': '#ff0000'});

    registry.add(_layer('a', 20));
    // The order a point query asks the renderer in, and the order drawn.
    expect(placed(), ['b', 'c', 'a']);
    expect(drawn(), ['b', 'c', 'a']);
    expect([for (final layer in registry.placement) layer.rank], [10, 20, 20]);
  });
}
