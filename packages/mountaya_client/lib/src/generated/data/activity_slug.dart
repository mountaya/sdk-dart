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

/// Activity identifier. Each activity uses a different routing profile
/// optimized for its terrain and movement style.
///
/// The REST surfaces spell these values the way they spell every shared enum:
/// lowercased, with each underscore turned into a hyphen, so `HIKING_AND_TRAIL`
/// here is `hiking-and-trail` there.
///
/// It is open: a value this build has never seen decodes as itself, and the
/// constants below are the values the contract names today. It is an extension
/// type, erased at run time, so `is` cannot tell it from a `String`: compare
/// values.
extension type const ActivitySlug(core.String value) implements core.String {
  /// Hiking and trail running on footpaths. Balanced routing that favors
  /// trails, paths, and quieter, greener ways; waypoints must lie within about
  /// 400 m of a routable path. Default speed: ~4.5 km/h.
  static const ActivitySlug hikingAndTrail = ActivitySlug('HIKING_AND_TRAIL');

  /// Expert trail routing on the same trail network as HIKING_AND_TRAIL, tuned
  /// for maximum reach: most-direct routing, no scenic bias, and unlimited
  /// waypoint snapping, so routes can start or end far off-network and follow
  /// very unconventional lines (only ferries are excluded). Also supports
  /// freehand line editing. Default speed: ~8 km/h.
  static const ActivitySlug professionalTrail = ActivitySlug(
    'PROFESSIONAL_TRAIL',
  );

  /// Road and path running. Fastest-preference routing that favors runnable
  /// surfaces; waypoints must lie within about 400 m of a routable way. For
  /// trail running, use HIKING_AND_TRAIL. Default speed: ~10 km/h.
  static const ActivitySlug running = ActivitySlug('RUNNING');

  /// Road cycling on paved roads and cycleways. Routes on the paved network
  /// with surface analysis. Default speed: ~25 km/h.
  static const ActivitySlug roadCycling = ActivitySlug('ROAD_CYCLING');

  /// Gravel biking on mixed-surface roads and tracks. Unavailable: the activity
  /// catalog does not list it, and a request naming it is refused, for routing,
  /// freehand line editing and analysis alike. Default speed: ~20 km/h.
  static const ActivitySlug gravelBike = ActivitySlug('GRAVEL_BIKE');

  /// Mountain biking on off-road trails and singletrack. Unavailable: the
  /// activity catalog does not list it, and a request naming it is refused, for
  /// routing, freehand line editing and analysis alike. Default speed: ~15
  /// km/h.
  static const ActivitySlug mountainBike = ActivitySlug('MOUNTAIN_BIKE');

  /// Backcountry (off-piste) skiing. Freehand line editing only; turn-by-turn
  /// directions are not available, so you draw the route yourself. Default
  /// speed: ~4 km/h.
  static const ActivitySlug backcountrySkiing = ActivitySlug(
    'BACKCOUNTRY_SKIING',
  );

  /// Ski touring, ascending and descending off-piste. Routes on the trail
  /// network with unlimited waypoint snapping, so high-alpine points far from
  /// mapped trails still route; also supports freehand line editing. Default
  /// speed: ~4 km/h.
  static const ActivitySlug skiTouring = ActivitySlug('SKI_TOURING');

  /// Cross-country (nordic) skiing on groomed trails. Balanced routing that
  /// favors designated tracks; waypoints must lie within about 400 m of a
  /// routable way. Default speed: ~8 km/h.
  static const ActivitySlug crossCountrySkiing = ActivitySlug(
    'CROSS_COUNTRY_SKIING',
  );

  /// Snowshoe walking on snow-covered terrain. Routes on the trail network with
  /// relaxed waypoint snapping (up to a few km) for off-trail backcountry
  /// points; also supports freehand line editing. Default speed: ~3.5 km/h.
  static const ActivitySlug snowshoeWalking = ActivitySlug('SNOWSHOE_WALKING');

  /// Reads an `ActivitySlug` from its wire value, which may be one this build
  /// has never seen.
  static ActivitySlug fromJson(core.Object? json) =>
      ActivitySlug(wire.string(json));
}
