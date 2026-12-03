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

/// Why an import preview recommends `linestring` rather than `directions` for a
/// proposed segment. None of them is an error: the linestring candidate always
/// reproduces the file, and each value says why routing it would not.
///
/// It is open: a value this build has never seen decodes as itself, and the
/// constants below are the values the contract names today. It is an extension
/// type, erased at run time, so `is` cannot tell it from a `String`: compare
/// values.
extension type const ImportRecommendationReason(core.String value)
    implements core.String {
  /// No route could be computed along this part of the track, in whole or in
  /// part, because the routing engine found none or because it failed on
  /// Mountaya's side. A failure is recorded against the organization as a
  /// failed `directions` request on the surface the preview was made from,
  /// never billed, and a preview sent again once routing recovers may route the
  /// part. A preview none of whose parts could be routed because routing failed
  /// on Mountaya's side is not answered with this reason but with a `500`.
  static const ImportRecommendationReason routeFailed =
      ImportRecommendationReason('route-failed');

  /// The itinerary's activity is not routed, so a linestring is the only
  /// faithful form and no directions candidate is offered.
  static const ImportRecommendationReason directionsUnsupported =
      ImportRecommendationReason('directions-unsupported');

  /// A route was computed, and it strays too far from the recorded track or
  /// differs too much from it in length.
  static const ImportRecommendationReason routeDeviates =
      ImportRecommendationReason('route-deviates');

  /// The recorded track leaves the routable network for too much of its length,
  /// or for too long a stretch at once.
  static const ImportRecommendationReason offTrail = ImportRecommendationReason(
    'off-trail',
  );

  /// Reads an `ImportRecommendationReason` from its wire value, which may be
  /// one this build has never seen.
  static ImportRecommendationReason fromJson(core.Object? json) =>
      ImportRecommendationReason(wire.string(json));
}
