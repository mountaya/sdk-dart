// GENERATED FILE. DO NOT EDIT.
//
// Printed by `dart run tool/generate.dart` from `sdk/model.json` of
// mountaya/schemas, contract v0.10.0, model digest
// ae129dc290be0275335dd1a351710770ffb5d7d931ad1a311dd6679195a2a401.
// Every name is the contract's, verbatim, its casing included, but an
// enum member's, which is its words in lowerCamelCase (SPEC.md section 3):
// a wrong shape is a defect in the contract's description, fixed there and
// printed again.

// ignore_for_file: non_constant_identifier_names, unintended_html_in_doc_comment

import 'dart:core' as core;

import '../wire.dart' as wire;
import 'collections_result.dart';
import 'geocode_result.dart';
import 'itineraries_result.dart';
import 'language.dart';
import 'pois_result.dart';
import 'search_target_error.dart';
import 'search_targets.dart';
import 'ways_result.dart';
import 'zones_result.dart';

/// Result of the unified search query. Each target's section is non-null only
/// when that target was enabled and its branch succeeded; failed branches leave
/// their section null and surface an entry in errors[].
///
/// That includes `query` and `limit`, which each target checks against its own
/// rules, so a value one target refuses surfaces as its VALIDATION_FAILED entry
/// instead of failing the request. A request whose every enabled target failed
/// is answered no result and one error rather than a result holding nothing but
/// its `errors`: where every target refused the request, the refusal of the
/// first target in the order the sections are listed (VALIDATION_FAILED at the
/// field it names, or its own code), and INTERNAL_ERROR as soon as a target
/// failed on Mountaya's side. Such a request counts toward neither the monthly
/// allowance nor an invoice. A feature two targets found is returned in one
/// section only, as `search` states, so a section can hold fewer entries than
/// its target alone would return.
///
/// The one exception to a failed branch leaving its section null is the ways
/// target asked to verify (`verifyWays`) whose verification failed on
/// Mountaya's side for some way: it keeps its section, each activity it could
/// not check kept as `verifyWays` keeps an unchecked one, and surfaces an
/// INTERNAL_ERROR entry in errors[] beside it. A request one of whose targets
/// failed on Mountaya's side, or answered only in part because of a failure on
/// Mountaya's side, keeps every section that answered and is recorded as a
/// failure (5xx), so it counts toward neither the monthly allowance nor an
/// invoice.
///
/// Every property may be null: a field the caller did not select is absent from
/// the answer, and Dart cannot compute a result type from a selection.
final class SearchResult {
  /// Creates a `SearchResult` from the properties it is given.
  const SearchResult({
    this.query,
    this.language,
    this.targets,
    this.places,
    this.pois,
    this.ways,
    this.itineraries,
    this.collections,
    this.zones,
    this.errors,
  });

  /// Echo of the input query.
  final core.String? query;

  /// Language the place, POI and way names were returned in: the requested
  /// language when it is EN or FR, and EN otherwise, including when none was
  /// given.
  final Language? language;

  /// Echo of the per-target enable flags carried by the input.
  final SearchTargets? targets;

  /// Geocoded places section. Null when the places target was disabled or its
  /// branch errored.
  final GeocodeResult? places;

  /// Points-of-interest section. Null when the pois target was disabled or its
  /// branch errored.
  final PoisResult? pois;

  /// Named-ways section. Null when the ways target was disabled or its branch
  /// errored.
  final WaysResult? ways;

  /// Itineraries section. Null when the itineraries target was disabled or its
  /// branch errored.
  final ItinerariesResult? itineraries;

  /// Collections section. Null when the collections target was disabled or its
  /// branch errored.
  final CollectionsResult? collections;

  /// Zones section. Null when the zones target was disabled or its branch
  /// errored.
  final ZonesResult? zones;

  /// Graceful-degradation entries: one per target whose branch failed, or
  /// answered only in part because of a failure on Mountaya's side. Empty when
  /// every enabled branch succeeded.
  final core.List<SearchTargetError>? errors;

  /// Reads a `SearchResult` from the JSON object the contract describes,
  /// ignoring every key it does not declare.
  static SearchResult fromJson(core.Object? json) {
    final map = wire.object(json);
    return SearchResult(
      query: wire.fieldOrNull(map, 'query', wire.string),
      language: wire.fieldOrNull(map, 'language', Language.fromJson),
      targets: wire.fieldOrNull(map, 'targets', SearchTargets.fromJson),
      places: wire.fieldOrNull(map, 'places', GeocodeResult.fromJson),
      pois: wire.fieldOrNull(map, 'pois', PoisResult.fromJson),
      ways: wire.fieldOrNull(map, 'ways', WaysResult.fromJson),
      itineraries: wire.fieldOrNull(
        map,
        'itineraries',
        ItinerariesResult.fromJson,
      ),
      collections: wire.fieldOrNull(
        map,
        'collections',
        CollectionsResult.fromJson,
      ),
      zones: wire.fieldOrNull(map, 'zones', ZonesResult.fromJson),
      errors: wire.fieldOrNull(
        map,
        'errors',
        wire.listOf(SearchTargetError.fromJson),
      ),
    );
  }

  /// The JSON object the contract describes.
  core.Map<core.String, core.Object?> toJson() => {
    'query': ?query,
    'language': ?language,
    'targets': ?targets?.toJson(),
    'places': ?places?.toJson(),
    'pois': ?pois?.toJson(),
    'ways': ?ways?.toJson(),
    'itineraries': ?itineraries?.toJson(),
    'collections': ?collections?.toJson(),
    'zones': ?zones?.toJson(),
    'errors': ?wire.orNull(errors, (v0) => [for (final e0 in v0) e0.toJson()]),
  };

  @core.override
  core.bool operator ==(core.Object other) =>
      core.identical(this, other) ||
      (other is SearchResult &&
          other.query == query &&
          other.language == language &&
          other.targets == targets &&
          other.places == places &&
          other.pois == pois &&
          other.ways == ways &&
          other.itineraries == itineraries &&
          other.collections == collections &&
          other.zones == zones &&
          wire.same(other.errors, errors));

  @core.override
  core.int get hashCode => core.Object.hashAll([
    query,
    language,
    targets,
    places,
    pois,
    ways,
    itineraries,
    collections,
    zones,
    wire.hashOf(errors),
  ]);
}
