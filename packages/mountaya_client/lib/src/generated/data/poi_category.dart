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

/// Point-of-interest category. Classifies POIs surfaced by search and on the
/// map by their primary outdoor function.
///
/// Six members (VIEWPOINT, PARKING, TOILETS, SHELTER, CABLE_CAR and
/// ACCOMMODATION) are spelled the same as members of WaypointAmenity, and the
/// two are not interchangeable. This enum says what a place *is*;
/// WaypointAmenity says what a waypoint *offers*. A hut POI is HUT here and may
/// offer ACCOMMODATION there. Do not map one enum onto the other by name.
///
/// It is open: a value this build has never seen decodes as itself, and the
/// constants below are the values the contract names today. It is an extension
/// type, erased at run time, so `is` cannot tell it from a `String`: compare
/// values.
extension type const POICategory(core.String value) implements core.String {
  /// Mountain hut or refuge providing shelter and meals.
  static const POICategory hut = POICategory('HUT');

  /// Mountain summit or peak.
  static const POICategory peak = POICategory('PEAK');

  /// Mountain pass or col between valleys.
  static const POICategory pass = POICategory('PASS');

  /// Scenic viewpoint or panorama spot.
  static const POICategory viewpoint = POICategory('VIEWPOINT');

  /// Parking area for vehicles, often at a trailhead.
  static const POICategory parking = POICategory('PARKING');

  /// Drinkable water source such as a spring or fountain.
  static const POICategory waterSource = POICategory('WATER_SOURCE');

  /// Cafe or coffee shop.
  static const POICategory cafe = POICategory('CAFE');

  /// Restaurant serving meals.
  static const POICategory restaurant = POICategory('RESTAURANT');

  /// Supermarket or grocery store.
  static const POICategory supermarket = POICategory('SUPERMARKET');

  /// Pharmacy or chemist.
  static const POICategory pharmacy = POICategory('PHARMACY');

  /// Public toilets.
  static const POICategory toilets = POICategory('TOILETS');

  /// Campsite or camping pitch.
  static const POICategory campsite = POICategory('CAMPSITE');

  /// Bivouac shelter or emergency refuge with no staff.
  static const POICategory shelter = POICategory('SHELTER');

  /// Cable car, gondola, or chairlift station.
  static const POICategory cableCar = POICategory('CABLE_CAR');

  /// Bus station or major bus stop.
  static const POICategory busStation = POICategory('BUS_STATION');

  /// Train station.
  static const POICategory trainStation = POICategory('TRAIN_STATION');

  /// Airport or airfield.
  static const POICategory airport = POICategory('AIRPORT');

  /// Hotel, hostel, guest house, or chalet.
  static const POICategory accommodation = POICategory('ACCOMMODATION');

  /// Caravan or camper site.
  static const POICategory caravanSite = POICategory('CARAVAN_SITE');

  /// Hospital.
  static const POICategory hospital = POICategory('HOSPITAL');

  /// Reads a `POICategory` from its wire value, which may be one this build has
  /// never seen.
  static POICategory fromJson(core.Object? json) =>
      POICategory(wire.string(json));
}
