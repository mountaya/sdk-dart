import 'package:meta/meta.dart';

/// A layer a map placed in its rank bands, as a point query reads it: its id
/// and the rank it was placed at (`map.query.layers`).
@immutable
final class PlacedLayer {
  /// The layer [id], placed at [rank].
  const PlacedLayer(this.id, this.rank);

  /// The layer's id.
  final String id;

  /// The rank the layer was placed at.
  final int rank;

  @override
  bool operator ==(Object other) =>
      other is PlacedLayer && other.id == id && other.rank == rank;

  @override
  int get hashCode => Object.hash(id, rank);

  @override
  String toString() => 'PlacedLayer($id, $rank)';
}
