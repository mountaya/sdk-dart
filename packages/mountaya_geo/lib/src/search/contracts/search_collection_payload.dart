import 'search_row_payload.dart';

/// What picking a collection hands back: its id, which opens it, and the
/// fields an editor over it shows at once.
///
/// A collection is a set of itineraries with no place of its own, so picking
/// it moves no camera.
final class SearchCollectionPayload extends SearchRowPayload {
  /// The collection [collectionId], with its [name], [description] and
  /// [isPrivate] as the search answered them.
  const SearchCollectionPayload({
    required this.collectionId,
    this.name,
    this.description,
    this.isPrivate,
  });

  /// The id the picked collection is opened by, as the Map Studio API names it.
  final String collectionId;

  /// Its name, or `null` where the search answered none.
  final String? name;

  /// Its description, `null` for one that has none, as the API sends it.
  final String? description;

  /// Whether it is private, or `null` where the search answered nothing.
  final bool? isPrivate;

  @override
  bool operator ==(Object other) =>
      other is SearchCollectionPayload &&
      other.collectionId == collectionId &&
      other.name == name &&
      other.description == description &&
      other.isPrivate == isPrivate;

  @override
  int get hashCode =>
      Object.hash('collection', collectionId, name, description, isPrivate);

  @override
  String toString() =>
      'SearchCollectionPayload(collectionId: $collectionId, name: $name)';
}
