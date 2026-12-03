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

/// An access restriction tagged on a way in OpenStreetMap (the `access` key and
/// its mode-specific variants such as `foot`), resolved for the activity's mode
/// of travel.
///
/// A stretch carries a LIST of these rather than a single value: a way can be
/// tagged with several restrictions at once, and every one found is reported.
/// An unrestricted stretch, the common case, is not reported at all.
///
/// PERMISSIVE, AGRICULTURAL and FORESTRY are told apart from a genuine
/// restriction only where the routing engine returns per-stretch access data.
/// Where it returns none, the route-level warning that stands in for that data
/// is raised by any access tag, those three included (see RouteAdvisories).
///
/// It is open: a value this build has never seen decodes as itself, and the
/// constants below are the values the contract names today. It is an extension
/// type, erased at run time, so `is` cannot tell it from a `String`: compare
/// values.
extension type const RoadAccessRestrictionType(core.String value)
    implements core.String {
  /// Access is forbidden (`access=no`).
  static const RoadAccessRestrictionType no = RoadAccessRestrictionType('NO');

  /// Access is limited to customers of the adjoining premises
  /// (`access=customers`).
  static const RoadAccessRestrictionType customers = RoadAccessRestrictionType(
    'CUSTOMERS',
  );

  /// Access is limited to reaching a destination on the way itself, not passing
  /// through (`access=destination`).
  static const RoadAccessRestrictionType destination =
      RoadAccessRestrictionType('DESTINATION');

  /// Access is limited to deliveries (`access=delivery`).
  static const RoadAccessRestrictionType delivery = RoadAccessRestrictionType(
    'DELIVERY',
  );

  /// Access is limited to the owner and their guests (`access=private`).
  static const RoadAccessRestrictionType private = RoadAccessRestrictionType(
    'PRIVATE',
  );

  /// The owner tolerates passage and may withdraw it at any time
  /// (`access=permissive`). This grants access rather than restricting it, so
  /// it is reported but is not treated as a hazard.
  static const RoadAccessRestrictionType permissive = RoadAccessRestrictionType(
    'PERMISSIVE',
  );

  /// Access requires an individual permit (`access=permit`).
  static const RoadAccessRestrictionType permit = RoadAccessRestrictionType(
    'PERMIT',
  );

  /// Access is restricted without the tagging saying to whom
  /// (`access=restricted`). Treated as a genuine restriction.
  static const RoadAccessRestrictionType restricted = RoadAccessRestrictionType(
    'RESTRICTED',
  );

  /// The way carries an access restriction whose nature is not recorded
  /// (`access=unknown`). Treated as a genuine restriction, because an
  /// unrecorded restriction is not an absent one.
  static const RoadAccessRestrictionType unknown = RoadAccessRestrictionType(
    'UNKNOWN',
  );

  /// Access is limited to vehicles servicing the way or the premises on it
  /// (`access=service`).
  static const RoadAccessRestrictionType service = RoadAccessRestrictionType(
    'SERVICE',
  );

  /// Access is limited to agricultural traffic (`access=agricultural`).
  /// Reported so a route over a farm track is never a surprise, but NOT treated
  /// as a hazard: farm tracks are ordinary terrain on foot.
  static const RoadAccessRestrictionType agricultural =
      RoadAccessRestrictionType('AGRICULTURAL');

  /// Access is limited to forestry traffic (`access=forestry`). Reported but,
  /// like AGRICULTURAL, not treated as a hazard.
  static const RoadAccessRestrictionType forestry = RoadAccessRestrictionType(
    'FORESTRY',
  );

  /// Reads a `RoadAccessRestrictionType` from its wire value, which may be one
  /// this build has never seen.
  static RoadAccessRestrictionType fromJson(core.Object? json) =>
      RoadAccessRestrictionType(wire.string(json));
}
