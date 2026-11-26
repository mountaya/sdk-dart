import 'package:meta/meta.dart';
import 'package:mountaya_client/data_schema.dart' as data_schema;

import '../../geodesy/rules/geo_equals.dart';
import 'search_fetch.dart';
import 'search_limit.dart';
import 'search_wording.dart';

/// The order a search asks its branches in and renders their sections in,
/// whatever order they answer in (`geo.search.section-order`).
///
/// The itineraries, the reader's own answers to where to go, then the places,
/// which a query most often names, and the ways after them, the road to a
/// summit being the second reading of its name, then the points of interest,
/// the zones, and the collections last, a collection being a set of
/// itineraries rather than a destination.
const List<data_schema.SearchTarget> searchSectionOrder = [
  data_schema.SearchTarget.itineraries,
  data_schema.SearchTarget.places,
  data_schema.SearchTarget.ways,
  data_schema.SearchTarget.pois,
  data_schema.SearchTarget.zones,
  data_schema.SearchTarget.collections,
];

/// What a search asks its rounds with: how a request reaches the Data API,
/// the language and the cap a round asks with, the branches it asks, how a row
/// is worded, and who hears a failed branch.
///
/// A round asks one request per branch of [targets], in their order, each
/// enabling its branch alone, and renders the sections in that order
/// (`geo.search.section-order`); a branch listed twice is asked once, and one
/// this build cannot enable is asked none. A change of the language, the cap,
/// the branches, whether there is a fetch, or the language or the length
/// system of the wording's units asks a fresh round (`geo.search.live-round`);
/// a replaced fetch, word resolver or handler asks nothing, its words read as a
/// branch lands.
///
/// Two are equal where they hold the same fetch and handler, each by `==`, the
/// identity of a closure, and the same everything else.
@immutable
final class SearchConfiguration {
  /// A configuration asking through [fetch], each member named.
  const SearchConfiguration({
    this.fetch,
    this.language,
    this.limit,
    this.targets = searchSectionOrder,
    this.wording = const SearchWording(),
    this.onError,
  });

  /// How a request reaches the Data API, or `null` for a search that asks
  /// nothing and shows every section settled with nothing.
  final SearchFetch? fetch;

  /// The language a round asks the Data API to answer in, or `null` for the
  /// API's own default.
  final data_schema.Language? language;

  /// The cap a round asks each branch for, or `null` for the API's own
  /// default.
  final SearchLimit? limit;

  /// The branches a round asks, in the order their sections render.
  final List<data_schema.SearchTarget> targets;

  /// How a row's title and second line are worded for the reader.
  final SearchWording wording;

  /// Called with each failure the fetch fails with for a branch of the live
  /// round, after its section reads it, or `null` for none.
  ///
  /// A branch the Data API answers as failed is no failure of the fetch, and
  /// its section alone reads it.
  final void Function(Object error)? onError;

  @override
  bool operator ==(Object other) =>
      other is SearchConfiguration &&
      other.fetch == fetch &&
      other.language == language &&
      other.limit == limit &&
      geoEquals(other.targets, targets) &&
      other.wording == wording &&
      other.onError == onError;

  @override
  int get hashCode =>
      Object.hash(fetch, language, limit, geoHash(targets), wording, onError);

  @override
  String toString() =>
      'SearchConfiguration(fetch: ${fetch != null}, language: $language, '
      'limit: $limit, targets: $targets, wording: $wording, '
      'onError: ${onError != null})';
}
