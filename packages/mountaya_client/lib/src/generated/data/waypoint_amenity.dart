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

/// A service or facility available at a waypoint. An amenity is a fact about
/// the place, independent of the icon its author chose to draw it with: a
/// waypoint drawn as a hut may offer WATER, HOT_MEAL and ACCOMMODATION, and the
/// two vocabularies never substitute for one another.
///
/// Six members (VIEWPOINT, PARKING, TOILETS, SHELTER, CABLE_CAR and
/// ACCOMMODATION) are also POICategory members. That enum classifies what a
/// place is; this one lists what a waypoint offers. Matching names do not mean
/// matching meanings, so do not map one onto the other.
///
/// It is open: a value this build has never seen decodes as itself, and the
/// constants below are the values the contract names today. It is an extension
/// type, erased at run time, so `is` cannot tell it from a `String`: compare
/// values.
extension type const WaypointAmenity(core.String value) implements core.String {
  /// Drinking water available, from a tap, spring or refill point.
  static const WaypointAmenity water = WaypointAmenity('WATER');

  /// Non-water drinks served, such as tea, coffee or soft drinks.
  static const WaypointAmenity drinks = WaypointAmenity('DRINKS');

  /// Solid food available, without implying a cooked meal.
  static const WaypointAmenity food = WaypointAmenity('FOOD');

  /// A cooked, hot meal is served.
  static const WaypointAmenity hotMeal = WaypointAmenity('HOT_MEAL');

  /// Light snacks, bars or fruit available.
  static const WaypointAmenity snacks = WaypointAmenity('SNACKS');

  /// Staffed medical post with qualified personnel.
  static const WaypointAmenity medical = WaypointAmenity('MEDICAL');

  /// First-aid kit or basic care available, not necessarily staffed.
  static const WaypointAmenity firstAid = WaypointAmenity('FIRST_AID');

  /// Public toilets.
  static const WaypointAmenity toilets = WaypointAmenity('TOILETS');

  /// Showers or washing facilities.
  static const WaypointAmenity showers = WaypointAmenity('SHOWERS');

  /// Drop bags may be deposited or collected here.
  static const WaypointAmenity dropBag = WaypointAmenity('DROP_BAG');

  /// Luggage may be left in storage, beyond race drop bags.
  static const WaypointAmenity luggageStorage = WaypointAmenity(
    'LUGGAGE_STORAGE',
  );

  /// Personal assistance or a support crew is permitted here.
  static const WaypointAmenity assistance = WaypointAmenity('ASSISTANCE');

  /// A dedicated area to sit and recover.
  static const WaypointAmenity restArea = WaypointAmenity('REST_AREA');

  /// Beds or overnight accommodation available.
  static const WaypointAmenity accommodation = WaypointAmenity('ACCOMMODATION');

  /// Unstaffed shelter from weather, such as a bothy or refuge.
  static const WaypointAmenity shelter = WaypointAmenity('SHELTER');

  /// Tents may be pitched here.
  static const WaypointAmenity camping = WaypointAmenity('CAMPING');

  /// Picnic tables or an outdoor eating area.
  static const WaypointAmenity picnic = WaypointAmenity('PICNIC');

  /// A shop where supplies can be bought.
  static const WaypointAmenity shop = WaypointAmenity('SHOP');

  /// Vehicle parking available.
  static const WaypointAmenity parking = WaypointAmenity('PARKING');

  /// A shuttle service serves this point.
  static const WaypointAmenity shuttle = WaypointAmenity('SHUTTLE');

  /// Public transport, such as a bus or train, serves this point.
  static const WaypointAmenity publicTransport = WaypointAmenity(
    'PUBLIC_TRANSPORT',
  );

  /// A cable car, gondola or chairlift serves this point.
  static const WaypointAmenity cableCar = WaypointAmenity('CABLE_CAR');

  /// Electric bike or vehicle charging available.
  static const WaypointAmenity powerCharging = WaypointAmenity(
    'POWER_CHARGING',
  );

  /// Wireless internet access available.
  static const WaypointAmenity wifi = WaypointAmenity('WIFI');

  /// Reliable mobile network coverage at this point.
  static const WaypointAmenity mobileSignal = WaypointAmenity('MOBILE_SIGNAL');

  /// Waste and recycling disposal available.
  static const WaypointAmenity waste = WaypointAmenity('WASTE');

  /// Dogs or other pets are allowed here.
  static const WaypointAmenity petFriendly = WaypointAmenity('PET_FRIENDLY');

  /// Reachable and usable by wheelchair.
  static const WaypointAmenity wheelchairAccess = WaypointAmenity(
    'WHEELCHAIR_ACCESS',
  );

  /// A notable view or scenic overlook.
  static const WaypointAmenity viewpoint = WaypointAmenity('VIEWPOINT');

  /// Timing is recorded here, such as a chip mat or manual check-in.
  static const WaypointAmenity timingCheckpoint = WaypointAmenity(
    'TIMING_CHECKPOINT',
  );

  /// Reads a `WaypointAmenity` from its wire value, which may be one this build
  /// has never seen.
  static WaypointAmenity fromJson(core.Object? json) =>
      WaypointAmenity(wire.string(json));
}
