import 'package:meta/meta.dart';

/// One curated concept a points-of-interest picker offers as one row
/// (`geo.layers.poi-rows`), drawn by however many of the layers catalogue's
/// keys it takes: water is a spring, a drinking tap and a fountain.
///
/// A group is the app's data, not a published taxonomy: the label is the
/// app's own words and the keys are the catalogue's. Two are equal where every
/// member is, the keys compared in order.
@immutable
final class PoiPanelGroup {
  /// The group [id], labelled [label], drawn by [keys], which it holds as
  /// given.
  PoiPanelGroup({
    required this.id,
    required this.label,
    required List<String> keys,
    this.glyph,
  }) : keys = List.unmodifiable(keys);

  /// How the group is named to the app's own handler and among the groups it
  /// holds on.
  final String id;

  /// The group's own label.
  final String label;

  /// The catalogue's keys the concept is drawn by.
  ///
  /// A row stands where any is drawn.
  final List<String> keys;

  /// The role of a glyph of the control set drawn beside the label, or `null`
  /// for none.
  final String? glyph;

  @override
  bool operator ==(Object other) =>
      other is PoiPanelGroup &&
      other.id == id &&
      other.label == label &&
      _sameTexts(other.keys, keys) &&
      other.glyph == glyph;

  @override
  int get hashCode => Object.hash(id, label, Object.hashAll(keys), glyph);

  @override
  String toString() =>
      'PoiPanelGroup(id: $id, label: $label, keys: $keys, glyph: $glyph)';
}

bool _sameTexts(List<String> a, List<String> b) {
  if (a.length != b.length) return false;
  for (var index = 0; index < a.length; index++) {
    if (a[index] != b[index]) return false;
  }
  return true;
}
