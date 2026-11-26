import 'package:meta/meta.dart';

/// One row a points-of-interest picker offers (`geo.layers.poi-rows`): a key
/// of the layers catalogue drawn at the points-of-interest rank, or a curated
/// group of them, with the drawn keys its toggle drives and whether it is on.
///
/// Two are equal where every member is, the keys compared in order.
@immutable
final class PoiPanelRow {
  /// The row [id], labelled [label], driving [keys], which it holds as given.
  PoiPanelRow({
    required this.id,
    required this.label,
    required List<String> keys,
    required this.isVisible,
    this.glyph,
  }) : keys = List.unmodifiable(keys);

  /// The catalogue's key, or the group's id.
  final String id;

  /// A group's own label, a key's from the labels handed in, else the key
  /// itself.
  final String label;

  /// The role of the glyph a group draws beside its label, or `null` for none.
  final String? glyph;

  /// The drawn keys the row's toggle drives, and none that is not drawn.
  final List<String> keys;

  /// Whether the row is on: while any key it drives is shown, or, for a group
  /// the app holds the state of, while the app holds it on.
  final bool isVisible;

  @override
  bool operator ==(Object other) {
    if (other is! PoiPanelRow ||
        other.id != id ||
        other.label != label ||
        other.glyph != glyph ||
        other.isVisible != isVisible ||
        other.keys.length != keys.length) {
      return false;
    }
    for (var index = 0; index < keys.length; index++) {
      if (other.keys[index] != keys[index]) return false;
    }
    return true;
  }

  @override
  int get hashCode =>
      Object.hash(id, label, glyph, Object.hashAll(keys), isVisible);

  @override
  String toString() =>
      'PoiPanelRow(id: $id, label: $label, glyph: $glyph, keys: $keys, '
      'isVisible: $isVisible)';
}
