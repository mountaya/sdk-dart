import 'package:mountaya_client/data_schema.dart' as data_schema;

/// Which part of a search's results a reader asks to see, in the order a
/// surface offers them (`geo.search.filters`): everything, then one filter per
/// kind of thing a reader looks for.
///
/// Each narrowing filter shows the sections its reader means by it, and every
/// section is under exactly one of them.
enum SearchFilter {
  /// Every section.
  all('all', {
    data_schema.SearchTarget.places,
    data_schema.SearchTarget.pois,
    data_schema.SearchTarget.ways,
    data_schema.SearchTarget.itineraries,
    data_schema.SearchTarget.collections,
    data_schema.SearchTarget.zones,
  }),

  /// The itineraries and the collections, a collection being a set of
  /// itineraries.
  itineraries('itineraries', {
    data_schema.SearchTarget.itineraries,
    data_schema.SearchTarget.collections,
  }),

  /// The places, the points of interest and the named ways, one idea of a
  /// place.
  places('places', {
    data_schema.SearchTarget.places,
    data_schema.SearchTarget.pois,
    data_schema.SearchTarget.ways,
  }),

  /// The zones alone, the areas a map marks out.
  zones('zones', {data_schema.SearchTarget.zones});

  const SearchFilter(this.id, this.targets);

  /// The filter's id, as a surface and the contract name it.
  final String id;

  /// The search targets whose sections the filter shows.
  final Set<data_schema.SearchTarget> targets;
}
