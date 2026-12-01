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
import 'suggestion_route.dart';

/// Result of a suggestions query, containing multiple route candidates.
///
/// Every property may be null: a field the caller did not select is absent from
/// the answer, and Dart cannot compute a result type from a selection.
final class SuggestionsResult {
  /// Creates a `SuggestionsResult` from the properties it is given.
  const SuggestionsResult({this.routes});

  /// Suggested route candidates: pinned seeds first, in the order given, then
  /// fresh candidates nearest the target distance first, or nearest the
  /// distance and ascent targets combined when `ascent` is positive. Can hold
  /// fewer routes than `candidates`.
  ///
  /// A candidate crossing a hazard is dropped. For SKI_TOURING,
  /// CROSS_COUNTRY_SKIING and SNOWSHOE_WALKING the hazard check reads the
  /// routing engine's route-level warning, as there is no per-stretch data for
  /// those three (see RouteAdvisories). That warning is raised by any access
  /// tag, so a candidate crossing a PERMISSIVE, AGRICULTURAL or FORESTRY way is
  /// dropped as well.
  ///
  /// When fewer candidates than `candidates` survive because one failed on
  /// Mountaya's side, or a seed `seeds.include` names failed there (whether
  /// asked for once more or not, as `start` states), the field keeps the
  /// candidates that survived and carries an INTERNAL_ERROR entry in `errors`
  /// beside them, and the request is recorded as a failure (5xx), so it counts
  /// toward neither the monthly allowance nor an invoice. An answer holding
  /// every candidate asked for is served whichever extra candidate failed, and
  /// a candidate the routing engine found no routable point or no route for is
  /// no such failure.
  final core.List<SuggestionRoute>? routes;

  /// Reads a `SuggestionsResult` from the JSON object the contract describes,
  /// ignoring every key it does not declare.
  static SuggestionsResult fromJson(core.Object? json) {
    final map = wire.object(json);
    return SuggestionsResult(
      routes: wire.fieldOrNull(
        map,
        'routes',
        wire.listOf(SuggestionRoute.fromJson),
      ),
    );
  }

  /// The JSON object the contract describes.
  core.Map<core.String, core.Object?> toJson() => {
    'routes': ?wire.orNull(routes, (v0) => [for (final e0 in v0) e0.toJson()]),
  };

  @core.override
  core.bool operator ==(core.Object other) =>
      core.identical(this, other) ||
      (other is SuggestionsResult && wire.same(other.routes, routes));

  @core.override
  core.int get hashCode => core.Object.hashAll([wire.hashOf(routes)]);
}
