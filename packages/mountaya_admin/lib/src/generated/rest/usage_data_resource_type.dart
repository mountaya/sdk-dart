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

/// Which Data API operation a usage figure belongs to, as the usage report
/// groups it. Each value is the Data API field it counts, spelled in kebab case
/// as every enum published here is: lowercase, with a hyphen before each
/// capital, so the field `reverseGeocode` is reported as `reverse-geocode` and
/// `terrainProfile` as `terrain-profile`.
///
/// Every figure names the operation its request asked for, a request refused or
/// failed before any operation ran included: such a request is counted once
/// under each root field its document names, at most four, the most one
/// operation can carry, as a `requests` figure. A root field its document
/// leaves out with `@skip(if: true)` or `@include(if: false)` written as a
/// literal names nothing; one whose condition is a variable is counted. The
/// refusals so counted are three. A refusal in the checks that run before any
/// operation, on the products the organization holds, the key's scope, a
/// missing payment method or the rate limit, and a refusal of a document that
/// does not validate against the schema are named from the body as it was sent,
/// when it is at most 16 KiB and its document at most 1,000 tokens: a longer
/// one is not cut short and named, it names nothing. A refusal by the GraphQL
/// protocol of an operation the server parsed and validated is named from that
/// operation, whatever its size: variables that do not match what the operation
/// declares, an operation over the complexity ceiling or nested deeper than the
/// server admits, and an enum value spelled in another case. The variables
/// refusal is a `422`, or a `400` under `application/graphql-response+json`;
/// the others arrive in a `200` and are counted as a `4xx`, since nothing was
/// served. A request that names no operation is counted nowhere: a body over 32
/// MiB, the `413`; a request asking to upgrade its connection, a body not sent
/// as `application/json` or one that does not decode as a JSON object, the
/// `400`; and, for the first two refusals above, a body over 16 KiB, a document
/// that does not parse or holds more than 1,000 tokens, one sent as a hash that
/// is not a SHA-256 or that the server does not hold, one whose operation
/// cannot be selected (an `operationName` it does not hold, or several
/// operations and none named), or one whose root fields are no Data API
/// operation. A persisted-query miss, `PERSISTED_QUERY_NOT_FOUND`, is not
/// counted either: the client sends the document straight after it, and that
/// request is the one counted. Nor is a request refused for its key, its
/// session token or its calling page.
///
/// It is open: a value this build has never seen decodes as itself, and the
/// constants below are the values the contract names today. It is an extension
/// type, erased at run time, so `is` cannot tell it from a `String`: compare
/// values.
extension type const UsageDataResourceType(core.String value)
    implements core.String {
  /// Unified search across several targets at once.
  static const UsageDataResourceType search = UsageDataResourceType('search');

  /// Forward geocoding, from a place name to coordinates.
  static const UsageDataResourceType geocode = UsageDataResourceType('geocode');

  /// Reverse geocoding, from coordinates to a place name.
  static const UsageDataResourceType reverseGeocode = UsageDataResourceType(
    'reverse-geocode',
  );

  /// Points of interest.
  static const UsageDataResourceType pois = UsageDataResourceType('pois');

  /// Directions between waypoints.
  static const UsageDataResourceType directions = UsageDataResourceType(
    'directions',
  );

  /// Route suggestions.
  static const UsageDataResourceType suggestions = UsageDataResourceType(
    'suggestions',
  );

  /// Time-distance matrix.
  static const UsageDataResourceType matrix = UsageDataResourceType('matrix');

  /// Isochrones, the polygons reachable within a budget.
  static const UsageDataResourceType isochrones = UsageDataResourceType(
    'isochrones',
  );

  /// Geometry analysis, which reads an elevation and surface profile off a line
  /// you supply.
  static const UsageDataResourceType analyzeGeometry = UsageDataResourceType(
    'analyze-geometry',
  );

  /// Elevation read at the points you name.
  static const UsageDataResourceType terrainSamples = UsageDataResourceType(
    'terrain-samples',
  );

  /// Elevation sampled along a line, as a profile.
  static const UsageDataResourceType terrainProfile = UsageDataResourceType(
    'terrain-profile',
  );

  /// Elevation sampled over a bounding box, as a grid.
  static const UsageDataResourceType terrainGrid = UsageDataResourceType(
    'terrain-grid',
  );

  /// One itinerary read in full.
  static const UsageDataResourceType itinerary = UsageDataResourceType(
    'itinerary',
  );

  /// One itinerary rendered into a file format.
  static const UsageDataResourceType exportItinerary = UsageDataResourceType(
    'export-itinerary',
  );

  /// Reads a `UsageDataResourceType` from its wire value, which may be one this
  /// build has never seen.
  static UsageDataResourceType fromJson(core.Object? json) =>
      UsageDataResourceType(wire.string(json));
}
