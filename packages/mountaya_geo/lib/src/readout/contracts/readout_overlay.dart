import 'package:meta/meta.dart';

/// The classic overlay a map draws where its readout opened
/// (`geo.readout.rows`): its [slug], its [name] in the reader's language, and
/// whether it is [vector], whose features state a band.
///
/// Two are equal where every member is.
@immutable
final class ReadoutOverlay {
  /// The overlay [slug] named [name].
  const ReadoutOverlay({
    required this.slug,
    required this.name,
    required this.vector,
  });

  /// The overlay's slug, as the catalogue spells it.
  final String slug;

  /// The overlay's name in the reader's language.
  final String name;

  /// Whether the overlay is drawn from vector tiles, whose features state the
  /// band they draw.
  final bool vector;

  @override
  bool operator ==(Object other) =>
      other is ReadoutOverlay &&
      other.slug == slug &&
      other.name == name &&
      other.vector == vector;

  @override
  int get hashCode => Object.hash(slug, name, vector);

  @override
  String toString() =>
      'ReadoutOverlay(slug: $slug, name: $name, vector: $vector)';
}
