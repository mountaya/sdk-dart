// GENERATED FILE. DO NOT EDIT.
//
// Printed by `dart run tool/generate.dart` from `sdk/model.json` of
// mountaya/schemas, contract v0.10.0, model digest
// d6360371707850f03fb8482e01b3f361117a4e4785406d48a35a5c39cc6ce1eb.
// Every name is the contract's, verbatim, its casing included, but an
// enum member's, which is its words in lowerCamelCase (SPEC.md section 3):
// a wrong shape is a defect in the contract's description, fixed there and
// printed again.

// ignore_for_file: non_constant_identifier_names, unintended_html_in_doc_comment

import 'dart:core' as core;

import '../wire.dart' as wire;

/// What a directions request's `avoid` list actually achieved. Without it an
/// unchanged route is ambiguous: a caller cannot tell "there was nothing to
/// avoid" from "no route survived the constraint".
///
/// It is open: a value this build has never seen decodes as itself, and the
/// constants below are the values the contract names today. It is an extension
/// type, erased at run time, so `is` cannot tell it from a `String`: compare
/// values.
extension type const AvoidanceOutcome(core.String value)
    implements core.String {
  /// The request carried no `avoid` list.
  static const AvoidanceOutcome notRequested = AvoidanceOutcome(
    'NOT_REQUESTED',
  );

  /// Avoidance was requested and no stretch of the route was found on a named
  /// hazard, so nothing was re-routed. A hazard known only from the routing
  /// engine's route-level warning leaves no stretch to route around, so read
  /// the advisories as well.
  static const AvoidanceOutcome notNeeded = AvoidanceOutcome('NOT_NEEDED');

  /// The route returned was re-routed with the offending ways excluded, up to
  /// about 10 km of hazardous way in total, so a longer hazard can still be
  /// crossed. It may also carry a DIFFERENT hazard, so read the advisories
  /// rather than assuming.
  static const AvoidanceOutcome applied = AvoidanceOutcome('APPLIED');

  /// The hazards were found and excluded, but no route survived, so the route
  /// returned is the original one and still crosses them. Usually means a
  /// waypoint sits on the hazardous way itself, which no exclusion can route
  /// around. Also the outcome of a re-route that failed on Mountaya's side,
  /// which an INTERNAL_ERROR entry in `errors` then flags beside the route.
  static const AvoidanceOutcome noRoute = AvoidanceOutcome('NO_ROUTE');

  /// Reads an `AvoidanceOutcome` from its wire value, which may be one this
  /// build has never seen.
  static AvoidanceOutcome fromJson(core.Object? json) =>
      AvoidanceOutcome(wire.string(json));
}
