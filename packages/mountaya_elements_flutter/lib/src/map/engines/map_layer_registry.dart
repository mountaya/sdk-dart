import '../contracts/map_layer.dart';
import '../contracts/placed_layer.dart';

/// The one registry every layer a map draws above its base map goes through,
/// which is what makes a layer's place the contract's rank and never the
/// order code happened to add it in.
///
/// It holds the layers bottom to top: a layer of a greater rank above one of
/// a lesser, two of one rank in the order they were placed, the later above
/// (`map.layers.rank-insertion`). A layer placed again under an id in use at
/// the rank it holds keeps its place and takes the new definition there, and
/// one placed again at another rank moves to the top of its new band. An id
/// is matched exactly.
///
/// It also holds the order the layers were placed in, which a point query
/// asks the renderer about them in (`map.query.layers`). The renderer reads
/// [layers] once a frame and sends that frame's changes together, rather
/// than a round trip per layer.
final class MapLayerRegistry {
  /// A registry holding no layer.
  MapLayerRegistry();

  final List<MapLayer> _held = [];

  /// The id of every layer held, in the order the layers were placed.
  final List<String> _placed = [];

  /// Every layer held, bottom to top.
  List<MapLayer> get layers => List.unmodifiable(_held);

  /// Every layer held, its id and its rank, in the order the layers were
  /// placed.
  List<PlacedLayer> get placement => [
    for (final id in _placed)
      if (layer(id) case final held?) PlacedLayer(id, held.rank),
  ];

  /// Places [layer] above every layer of its rank or a lesser one and below
  /// every layer of a greater rank, or, where a layer of its id is held at its
  /// rank, in that layer's place.
  void add(MapLayer layer) {
    final index = _held.indexWhere((held) => held.id == layer.id);
    if (index >= 0 && _held[index].rank == layer.rank) {
      _held[index] = layer;
      return;
    }
    _placed
      ..remove(layer.id)
      ..add(layer.id);
    _held.removeWhere((held) => held.id == layer.id);
    final place = _held.indexWhere((held) => held.rank > layer.rank);
    _held.insert(place < 0 ? _held.length : place, layer);
  }

  /// The layer held under [id], or `null` where none is.
  MapLayer? layer(String id) {
    for (final held in _held) {
      if (held.id == id) return held;
    }
    return null;
  }

  /// Changes the layer held under [id] in its place, keeping its rank, and
  /// tells whether one was held.
  bool replace(String id, MapLayer layer) {
    final place = _held.indexWhere((held) => held.id == id);
    if (place < 0) return false;
    _held[place] = layer;
    return true;
  }

  /// Takes the layer held under [id] off, and tells whether one was held.
  bool remove(String id) {
    _placed.remove(id);
    final before = _held.length;
    _held.removeWhere((held) => held.id == id);
    return _held.length != before;
  }

  /// Takes off every layer drawing from the source of id [source].
  void removeLayers(String source) {
    final drawing = {
      for (final held in _held)
        if (held.source == source) held.id,
    };
    _held.removeWhere((held) => held.source == source);
    _placed.removeWhere(drawing.contains);
  }
}
