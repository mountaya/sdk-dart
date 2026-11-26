import 'package:mountaya_client/mountaya_client.dart';

import '../../corridor/rules/meters_to_route.dart';

/// The distance from the route past which a traveller is off it, in meters
/// (`geo.navigation.off-route`).
///
/// One number for every activity and every SDK, never a setting, so two apps
/// following one route agree on where a traveller left it. Fifty meters is
/// about twice the error a phone's position routinely carries under trees or
/// between valley walls: far enough that the noise of an ordinary position
/// never reroutes a traveller, and near enough that a walker who takes a
/// wrong fork at a right angle is told within a minute.
const double offRouteMeters = 50;

/// Whether a traveller [meters] from the route, as `metersToRoute` measures
/// it, is off it: past [offRouteMeters], and on it at the threshold and
/// within it (`geo.navigation.off-route`).
///
/// A distance that is no number is past no threshold.
bool isOffRoute(double meters) => meters > offRouteMeters;

/// Whether a traveller at [position] is off the route [lines] draw, measured
/// as `metersToRoute` measures a point to a line: in the local plane on the
/// mean sphere, each segment kept in one piece the short way round the
/// antimeridian (`geo.navigation.off-route`).
///
/// A route of one vertex has no segment to be near, and is infinitely far, so
/// a traveller is off it everywhere. A position's reported accuracy, speed
/// and heading are not read, so one position is judged the same wherever it
/// is judged. It is the rule every engine reads a position by, the
/// route-following machine measuring the same distance in the pass that reads
/// the traveller's progress.
bool isOffRouteAt(List<double> position, List<GeoJsonLineString> lines) =>
    isOffRoute(metersToRoute(position, lines));
