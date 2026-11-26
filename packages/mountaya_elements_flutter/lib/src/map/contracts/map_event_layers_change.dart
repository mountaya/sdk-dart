part of 'map_event.dart';

/// The layers catalogue the map holds changing (`map.layers.manifest`): a
/// read that landed, carrying the catalogue it holds after it, or a move of
/// the studio scope that dropped the one held, carrying `null`.
final class MapEventLayersChange extends MapEvent {
  /// The catalogue [layers] the map holds after the change.
  const MapEventLayersChange(this.layers) : super._();

  /// The catalogue the map holds after the change, or `null` where the change
  /// dropped it.
  final tile_schema.Layers? layers;

  @override
  bool operator ==(Object other) =>
      other is MapEventLayersChange && identical(other.layers, layers);

  @override
  int get hashCode => identityHashCode(layers);

  @override
  String toString() => 'LayersChanged($layers)';
}
