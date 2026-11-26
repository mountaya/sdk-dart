import 'package:meta/meta.dart';

/// One source of the selected classic overlay asked again for an instant
/// (`geo.layers.tile-timestamp`): its id and its tile addresses, each
/// carrying the instant as its `timestamp` parameter.
///
/// Two are equal where both members are, the addresses compared in order.
@immutable
final class TimestampedSource {
  /// The source [sourceId], asked for through [tiles], which it holds as
  /// given.
  TimestampedSource({required this.sourceId, required List<String> tiles})
    : tiles = List.unmodifiable(tiles);

  /// The id of the overlay's source, as the catalogue spells it.
  final String sourceId;

  /// The source's tile address templates, in its order, each stamped with
  /// the instant, or kept as it is where it states no scheme.
  final List<String> tiles;

  @override
  bool operator ==(Object other) {
    if (other is! TimestampedSource ||
        other.sourceId != sourceId ||
        other.tiles.length != tiles.length) {
      return false;
    }
    for (var index = 0; index < tiles.length; index++) {
      if (other.tiles[index] != tiles[index]) return false;
    }
    return true;
  }

  @override
  int get hashCode => Object.hash(sourceId, Object.hashAll(tiles));

  @override
  String toString() => 'TimestampedSource($sourceId, tiles: $tiles)';
}
