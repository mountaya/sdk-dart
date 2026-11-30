// GENERATED FILE. DO NOT EDIT.
//
// Printed by `dart run tool/generate.dart` from `sdk/model.json` of
// mountaya/schemas, contract v0.10.0, model digest
// 744f3d240ba3e214356b9940d4f1f2adb529efc333273dbdb36819f1f469eb40.
// Every name is the contract's, verbatim, its casing included, but an
// enum member's, which is its words in lowerCamelCase (SPEC.md section 3):
// a wrong shape is a defect in the contract's description, fixed there and
// printed again.

// ignore_for_file: non_constant_identifier_names, unintended_html_in_doc_comment

import 'dart:core' as core;

import '../wire.dart' as wire;

/// An access restriction tagged in OpenStreetMap on a way a segment follows,
/// for the itinerary activity's mode of travel. A way can carry several at
/// once. `permissive`, `agricultural` and `forestry` are reported as
/// information and are not hazards; every other member restricts who may pass.
///
/// It is open: a value this build has never seen decodes as itself, and the
/// constants below are the values the contract names today. It is an extension
/// type, erased at run time, so `is` cannot tell it from a `String`: compare
/// values.
extension type const RoadAccessRestrictionType(core.String value)
    implements core.String {
  /// Access is forbidden (`access=no`).
  static const RoadAccessRestrictionType no = RoadAccessRestrictionType('no');

  /// Access is limited to customers of the adjoining premises
  /// (`access=customers`).
  static const RoadAccessRestrictionType customers = RoadAccessRestrictionType(
    'customers',
  );

  /// Access is limited to reaching a destination on the way itself, not passing
  /// through (`access=destination`).
  static const RoadAccessRestrictionType destination =
      RoadAccessRestrictionType('destination');

  /// Access is limited to deliveries (`access=delivery`).
  static const RoadAccessRestrictionType delivery = RoadAccessRestrictionType(
    'delivery',
  );

  /// Access is limited to the owner and their guests (`access=private`).
  static const RoadAccessRestrictionType private = RoadAccessRestrictionType(
    'private',
  );

  /// The owner tolerates passage and may withdraw it at any time
  /// (`access=permissive`). This grants access rather than restricting it, so
  /// it is reported but is not treated as a hazard.
  static const RoadAccessRestrictionType permissive = RoadAccessRestrictionType(
    'permissive',
  );

  /// Access requires an individual permit (`access=permit`).
  static const RoadAccessRestrictionType permit = RoadAccessRestrictionType(
    'permit',
  );

  /// Access is restricted without the tagging saying to whom
  /// (`access=restricted`). Treated as a genuine restriction.
  static const RoadAccessRestrictionType restricted = RoadAccessRestrictionType(
    'restricted',
  );

  /// The way carries an access restriction whose nature is not recorded
  /// (`access=unknown`). Treated as a genuine restriction, because an
  /// unrecorded restriction is not an absent one.
  static const RoadAccessRestrictionType unknown = RoadAccessRestrictionType(
    'unknown',
  );

  /// Access is limited to vehicles servicing the way or the premises on it
  /// (`access=service`).
  static const RoadAccessRestrictionType service = RoadAccessRestrictionType(
    'service',
  );

  /// Access is limited to agricultural traffic (`access=agricultural`).
  /// Reported so a route over a farm track is never a surprise, but NOT treated
  /// as a hazard: farm tracks are ordinary terrain on foot.
  static const RoadAccessRestrictionType agricultural =
      RoadAccessRestrictionType('agricultural');

  /// Access is limited to forestry traffic (`access=forestry`). Reported but,
  /// like agricultural, not treated as a hazard.
  static const RoadAccessRestrictionType forestry = RoadAccessRestrictionType(
    'forestry',
  );

  /// Reads a `RoadAccessRestrictionType` from its wire value, which may be one
  /// this build has never seen.
  static RoadAccessRestrictionType fromJson(core.Object? json) =>
      RoadAccessRestrictionType(wire.string(json));
}
