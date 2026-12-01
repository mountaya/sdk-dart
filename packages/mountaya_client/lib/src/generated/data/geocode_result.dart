// GENERATED FILE. DO NOT EDIT.
//
// Printed by `dart run tool/generate.dart` from `sdk/model.json` of
// mountaya/schemas, contract v0.10.0, model digest
// 4a5cea2609a33c4733e809e1cef3bc6ad90461551fbd4841d58989109c2890c2.
// Every name is the contract's, verbatim, its casing included, but an
// enum member's, which is its words in lowerCamelCase (SPEC.md section 3):
// a wrong shape is a defect in the contract's description, fixed there and
// printed again.

// ignore_for_file: non_constant_identifier_names, unintended_html_in_doc_comment

import 'dart:core' as core;

import '../wire.dart' as wire;
import 'place.dart';

/// Result of a forward geocoding query.
///
/// Every property may be null: a field the caller did not select is absent from
/// the answer, and Dart cannot compute a result type from a selection.
final class GeocodeResult {
  /// Creates a `GeocodeResult` from the properties it is given.
  const GeocodeResult({this.count, this.places});

  /// Number of places returned: the length of `places`, at most `limit`.
  final core.int? count;

  /// List of named places ordered by relevance.
  final core.List<Place>? places;

  /// Reads a `GeocodeResult` from the JSON object the contract describes,
  /// ignoring every key it does not declare.
  static GeocodeResult fromJson(core.Object? json) {
    final map = wire.object(json);
    return GeocodeResult(
      count: wire.fieldOrNull(map, 'count', wire.integer),
      places: wire.fieldOrNull(map, 'places', wire.listOf(Place.fromJson)),
    );
  }

  /// The JSON object the contract describes.
  core.Map<core.String, core.Object?> toJson() => {
    'count': ?count,
    'places': ?wire.orNull(places, (v0) => [for (final e0 in v0) e0.toJson()]),
  };

  @core.override
  core.bool operator ==(core.Object other) =>
      core.identical(this, other) ||
      (other is GeocodeResult &&
          other.count == count &&
          wire.same(other.places, places));

  @core.override
  core.int get hashCode => core.Object.hashAll([count, wire.hashOf(places)]);
}
