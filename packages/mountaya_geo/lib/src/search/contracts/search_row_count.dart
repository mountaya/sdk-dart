import 'search_row_secondary.dart';

/// A second line that is a collection's count of itineraries, `null` where the
/// search answered none, for the surface to pluralise in its language.
final class SearchRowCount extends SearchRowSecondary {
  /// A line counting [itineraries], `null` where the search answered none.
  const SearchRowCount(this.itineraries);

  /// How many itineraries the collection holds.
  final int? itineraries;

  @override
  bool operator ==(Object other) =>
      other is SearchRowCount && other.itineraries == itineraries;

  @override
  int get hashCode => Object.hash('count', itineraries);

  @override
  String toString() => 'SearchRowCount($itineraries)';
}
