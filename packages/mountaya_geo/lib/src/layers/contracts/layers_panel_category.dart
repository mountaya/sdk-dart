import 'package:meta/meta.dart';

/// One classic category a layers picker's overlays are shown under, one at a
/// time, behind a switch naming each (`geo.layers.picker-rows`): its slug,
/// which the reader's pick names, and its name in the reader's language.
///
/// Two are equal where both members are.
@immutable
final class LayersPanelCategory {
  /// The category [slug], named [name].
  const LayersPanelCategory({required this.slug, required this.name});

  /// The category's slug, as the catalogue spells it.
  final String slug;

  /// The category's name in the reader's language, else in English, else its
  /// slug.
  final String name;

  @override
  bool operator ==(Object other) =>
      other is LayersPanelCategory && other.slug == slug && other.name == name;

  @override
  int get hashCode => Object.hash(slug, name);

  @override
  String toString() => 'LayersPanelCategory(slug: $slug, name: $name)';
}
