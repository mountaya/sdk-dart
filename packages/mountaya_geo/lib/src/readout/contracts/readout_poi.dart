import 'package:meta/meta.dart';

/// The topmost point of interest a map draws where its readout opened
/// (`geo.readout.rows`): its [name] and the [category] its tile states, as
/// OpenMapTiles spells it.
///
/// Two are equal where both members are.
@immutable
final class ReadoutPoi {
  /// The point of interest [name] of the tile category [category].
  const ReadoutPoi({required this.name, required this.category});

  /// The point's name, the empty text where it has none.
  final String name;

  /// The category its tile states, `alpine_hut`.
  final String category;

  @override
  bool operator ==(Object other) =>
      other is ReadoutPoi && other.name == name && other.category == category;

  @override
  int get hashCode => Object.hash(name, category);

  @override
  String toString() => 'ReadoutPoi(name: $name, category: $category)';
}
