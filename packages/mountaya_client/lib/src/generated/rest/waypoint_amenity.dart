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

/// A service or facility available at a waypoint. An amenity is a fact about
/// the place, independent of the `icon` the author chose to draw it with: a
/// waypoint drawn with a `hut` icon may offer `water`, `hot-meal` and
/// `accommodation`, and the two vocabularies never substitute for one another.
///
/// It is open: a value this build has never seen decodes as itself, and the
/// constants below are the values the contract names today. It is an extension
/// type, erased at run time, so `is` cannot tell it from a `String`: compare
/// values.
extension type const WaypointAmenity(core.String value) implements core.String {
  /// Drinking water available, from a tap, spring or refill point.
  static const WaypointAmenity water = WaypointAmenity('water');

  /// Non-water drinks served, such as tea, coffee or soft drinks.
  static const WaypointAmenity drinks = WaypointAmenity('drinks');

  /// Solid food available, without implying a cooked meal.
  static const WaypointAmenity food = WaypointAmenity('food');

  /// A cooked, hot meal is served.
  static const WaypointAmenity hotMeal = WaypointAmenity('hot-meal');

  /// Light snacks, bars or fruit available.
  static const WaypointAmenity snacks = WaypointAmenity('snacks');

  /// Staffed medical post with qualified personnel.
  static const WaypointAmenity medical = WaypointAmenity('medical');

  /// First-aid kit or basic care available, not necessarily staffed.
  static const WaypointAmenity firstAid = WaypointAmenity('first-aid');

  /// Public toilets.
  static const WaypointAmenity toilets = WaypointAmenity('toilets');

  /// Showers or washing facilities.
  static const WaypointAmenity showers = WaypointAmenity('showers');

  /// Drop bags may be deposited or collected here.
  static const WaypointAmenity dropBag = WaypointAmenity('drop-bag');

  /// Luggage may be left in storage, beyond race drop bags.
  static const WaypointAmenity luggageStorage = WaypointAmenity(
    'luggage-storage',
  );

  /// Personal assistance or a support crew is permitted here.
  static const WaypointAmenity assistance = WaypointAmenity('assistance');

  /// A dedicated area to sit and recover.
  static const WaypointAmenity restArea = WaypointAmenity('rest-area');

  /// Beds or overnight accommodation available.
  static const WaypointAmenity accommodation = WaypointAmenity('accommodation');

  /// Unstaffed shelter from weather, such as a bothy or refuge.
  static const WaypointAmenity shelter = WaypointAmenity('shelter');

  /// Tents may be pitched here.
  static const WaypointAmenity camping = WaypointAmenity('camping');

  /// Picnic tables or an outdoor eating area.
  static const WaypointAmenity picnic = WaypointAmenity('picnic');

  /// A shop where supplies can be bought.
  static const WaypointAmenity shop = WaypointAmenity('shop');

  /// Vehicle parking available.
  static const WaypointAmenity parking = WaypointAmenity('parking');

  /// A shuttle service serves this point.
  static const WaypointAmenity shuttle = WaypointAmenity('shuttle');

  /// Public transport, such as a bus or train, serves this point.
  static const WaypointAmenity publicTransport = WaypointAmenity(
    'public-transport',
  );

  /// A cable car, gondola or chairlift serves this point.
  static const WaypointAmenity cableCar = WaypointAmenity('cable-car');

  /// Electric bike or vehicle charging available.
  static const WaypointAmenity powerCharging = WaypointAmenity(
    'power-charging',
  );

  /// Wireless internet access available.
  static const WaypointAmenity wifi = WaypointAmenity('wifi');

  /// Reliable mobile network coverage at this point.
  static const WaypointAmenity mobileSignal = WaypointAmenity('mobile-signal');

  /// Waste and recycling disposal available.
  static const WaypointAmenity waste = WaypointAmenity('waste');

  /// Dogs or other pets are allowed here.
  static const WaypointAmenity petFriendly = WaypointAmenity('pet-friendly');

  /// Reachable and usable by wheelchair.
  static const WaypointAmenity wheelchairAccess = WaypointAmenity(
    'wheelchair-access',
  );

  /// A notable view or scenic overlook.
  static const WaypointAmenity viewpoint = WaypointAmenity('viewpoint');

  /// Timing is recorded here, such as a chip mat or manual check-in.
  static const WaypointAmenity timingCheckpoint = WaypointAmenity(
    'timing-checkpoint',
  );

  /// Reads a `WaypointAmenity` from its wire value, which may be one this build
  /// has never seen.
  static WaypointAmenity fromJson(core.Object? json) =>
      WaypointAmenity(wire.string(json));
}
