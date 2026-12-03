// GENERATED FILE. DO NOT EDIT.
//
// Printed by `dart run tool/generate.dart` from `sdk/model.json` of
// mountaya/schemas, contract v0.10.0, model digest
// ae129dc290be0275335dd1a351710770ffb5d7d931ad1a311dd6679195a2a401.
// Every name is the contract's, verbatim, its casing included, but an
// enum member's, which is its words in lowerCamelCase (SPEC.md section 3):
// a wrong shape is a defect in the contract's description, fixed there and
// printed again.

// ignore_for_file: implementation_imports, non_constant_identifier_names, unintended_html_in_doc_comment

import 'dart:core' as core;

import 'package:mountaya_client/src/generated/wire.dart' as wire;

/// What a Data API usage figure counts. `requests` is recorded for every call
/// that gets past the credential check, whatever it asked for; the rest are the
/// work one kind of call did, so a metric only appears beside the resource type
/// that can emit it, and each member below names the resource types that do. A
/// refused request records `requests` alone, because the work the other metrics
/// count never happened.
///
/// It is open: a value this build has never seen decodes as itself, and the
/// constants below are the values the contract names today. It is an extension
/// type, erased at run time, so `is` cannot tell it from a `String`: compare
/// values.
extension type const UsageMetric(core.String value) implements core.String {
  /// Calls made, one per root field a request asks, so a request asking two
  /// records two. Every resource type records it.
  static const UsageMetric requests = UsageMetric('requests');

  /// Results handed back to the caller, recorded by `search`, `geocode`,
  /// `reverse-geocode` and `pois`.
  static const UsageMetric resultsReturned = UsageMetric('results-returned');

  /// Search targets that ran, which is fewer than the targets asked for when an
  /// earlier one already answered. Recorded by `search` alone.
  static const UsageMetric targetsExecuted = UsageMetric('targets-executed');

  /// Routes computed, recorded by `directions` and `suggestions`.
  static const UsageMetric routes = UsageMetric('routes');

  /// Waypoints supplied to a `directions` call, recorded by `directions` alone.
  static const UsageMetric waypoints = UsageMetric('waypoints');

  /// Coordinates supplied to a geometry analysis, recorded by
  /// `analyze-geometry`. It is also accepted beside `directions`, where it
  /// reports the coordinates recorded under that resource type.
  static const UsageMetric coordinates = UsageMetric('coordinates');

  /// Matrix cells computed, recorded by `matrix` alone.
  static const UsageMetric elements = UsageMetric('elements');

  /// Isochrone polygons computed, recorded by `isochrones` alone.
  static const UsageMetric polygons = UsageMetric('polygons');

  /// Elevation readings taken, which measures the work a terrain query did
  /// rather than the one request that asked for them; reported, not counted,
  /// since the Data API is counted and invoiced per call, the `requests`
  /// metric. Recorded by `terrain-samples`, `terrain-profile` and
  /// `terrain-grid`.
  static const UsageMetric samples = UsageMetric('samples');

  /// Reads a `UsageMetric` from its wire value, which may be one this build has
  /// never seen.
  static UsageMetric fromJson(core.Object? json) =>
      UsageMetric(wire.string(json));
}
