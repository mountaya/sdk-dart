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

/// Icon displayed on a point-of-interest or point waypoint. `flag-start` and
/// `flag-end` are the start and end markers the itinerary's vector tiles draw
/// at the two ends of its route: they appear only in those tiles, never on a
/// waypoint read, and a write that sends either is a 400.
///
/// It is open: a value this build has never seen decodes as itself, and the
/// constants below are the values the contract names today. It is an extension
/// type, erased at run time, so `is` cannot tell it from a `String`: compare
/// values.
extension type const WaypointIcon(core.String value) implements core.String {
  /// Warning or alert.
  static const WaypointIcon circleWarning = WaypointIcon('circle-warning');

  /// Announcement or notice.
  static const WaypointIcon megaphone = WaypointIcon('megaphone');

  /// Accommodation or sleeping place.
  static const WaypointIcon bed = WaypointIcon('bed');

  /// Building or shelter.
  static const WaypointIcon apartmentBuilding = WaypointIcon(
    'apartment-building',
  );

  /// Caravan or camper parking.
  static const WaypointIcon camperVan = WaypointIcon('camper-van');

  /// Checkpoint or validation point.
  static const WaypointIcon circleCheck = WaypointIcon('circle-check');

  /// Parking area.
  static const WaypointIcon parkingSign = WaypointIcon('parking-sign');

  /// Medical or first-aid point.
  static const WaypointIcon medicalCross = WaypointIcon('medical-cross');

  /// Water source or hydration point.
  static const WaypointIcon droplet = WaypointIcon('droplet');

  /// Viewpoint or scenic overlook.
  static const WaypointIcon eye = WaypointIcon('eye');

  /// Flag marker or milestone.
  static const WaypointIcon flag = WaypointIcon('flag');

  /// Start marker of an itinerary, drawn in its vector tiles only.
  static const WaypointIcon flagStart = WaypointIcon('flag-start');

  /// End marker of an itinerary, drawn in its vector tiles only.
  static const WaypointIcon flagEnd = WaypointIcon('flag-end');

  /// Mountain hut or private accommodation.
  static const WaypointIcon hut = WaypointIcon('hut');

  /// Information point.
  static const WaypointIcon circleInfo = WaypointIcon('circle-info');

  /// Generic map pin.
  static const WaypointIcon mapPin = WaypointIcon('map-pin');

  /// Camping or tent area.
  static const WaypointIcon camping = WaypointIcon('camping');

  /// Summit or achievement point.
  static const WaypointIcon trophy = WaypointIcon('trophy');

  /// Food or restaurant.
  static const WaypointIcon cutlery = WaypointIcon('cutlery');

  /// Bus stop serving the route.
  static const WaypointIcon bus = WaypointIcon('bus');

  /// Railway station serving the route.
  static const WaypointIcon train = WaypointIcon('train');

  /// Cable car, gondola or chairlift.
  static const WaypointIcon cableCar = WaypointIcon('cable-car');

  /// Electric bike or vehicle charging point.
  static const WaypointIcon chargingStation = WaypointIcon('charging-station');

  /// Gate or barrier across the route.
  static const WaypointIcon gate = WaypointIcon('gate');

  /// Public toilets.
  static const WaypointIcon toilet = WaypointIcon('toilet');

  /// Showers or washing facilities.
  static const WaypointIcon shower = WaypointIcon('shower');

  /// Waste disposal point.
  static const WaypointIcon trash = WaypointIcon('trash');

  /// Shop or resupply point.
  static const WaypointIcon shop = WaypointIcon('shop');

  /// Picnic or rest area.
  static const WaypointIcon picnic = WaypointIcon('picnic');

  /// Helicopter landing or evacuation zone.
  static const WaypointIcon helicopter = WaypointIcon('helicopter');

  /// Emergency call point or mobile coverage note.
  static const WaypointIcon signal = WaypointIcon('signal');

  /// Climbing or roped technical section.
  static const WaypointIcon climbing = WaypointIcon('climbing');

  /// Fixed ladder, cable or via ferrata section.
  static const WaypointIcon ladder = WaypointIcon('ladder');

  /// Reads a `WaypointIcon` from its wire value, which may be one this build
  /// has never seen.
  static WaypointIcon fromJson(core.Object? json) =>
      WaypointIcon(wire.string(json));
}
