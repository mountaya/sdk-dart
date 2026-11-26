import 'package:mountaya_client/mountaya_client.dart';

import '../contracts/curve_cutoff.dart';
import '../contracts/curve_divider.dart';
import '../contracts/curve_pin.dart';
import '../contracts/curve_placement.dart';
import '../contracts/elevation_domain.dart';
import '../contracts/elevation_series.dart';
import '../contracts/profile_place.dart';
import '../contracts/profile_range.dart';
import 'elevation_at.dart';
import 'profile_x.dart';
import 'profile_y.dart';
import 'resolve_waypoints.dart';

/// An itinerary's [places] placed on its profile, once for the pins, the
/// names and the drop lines (`geo.profile.curve-placement`).
///
/// Each pass of a place, as [resolveWaypoints] places it on [geometry], that
/// stands within [window], its two ends included, stands at the x [profileX]
/// draws its distance at. It is a pin on the curve, at the curve's altitude at
/// its distance read on the line between the two samples either side, unless
/// the place is not pinned or [series] has no sample; a name under the axis
/// where the place divides the itinerary ([ProfilePlace.dividesRoute]), the
/// curve's height under it, `null` with no sample; and a cut-off where the
/// place publishes one, elevation or not. A pass outside the window is left
/// out rather than clipped, since a pin and a name are read aloud.
CurvePlacement placeOnCurve(
  ElevationSeries series,
  GeoJsonGeometry? geometry,
  ElevationDomain domain,
  ProfileRange window,
  List<ProfilePlace> places,
) {
  final pins = <CurvePin>[];
  final dividers = <CurveDivider>[];
  final cutoffs = <CurveCutoff>[];
  final passes = waypointPasses(geometry, [
    for (final place in places) place.placement,
  ]);
  for (final pass in passes) {
    final distance = pass.distance;
    if (!(distance >= window.from && distance <= window.to)) continue;
    final place = places[pass.listed];
    final x = profileX(distance, series.totalDistance, window);
    final altitude = elevationAt(series.points, distance);
    if (place.isPinned && altitude != null) {
      pins.add(
        CurvePin(
          key: pass.key,
          place: place,
          distance: distance,
          x: x,
          y: profileY(altitude, domain),
          altitude: altitude,
        ),
      );
    }
    if (place.dividesRoute) {
      dividers.add(
        CurveDivider(
          key: pass.key,
          place: place,
          distance: distance,
          x: x,
          y: altitude == null ? null : profileY(altitude, domain),
        ),
      );
    }
    if (place.cutoffAt case final cutoffAt?) {
      cutoffs.add(
        CurveCutoff(
          key: pass.key,
          place: place,
          distance: distance,
          x: x,
          cutoffAt: cutoffAt,
        ),
      );
    }
  }
  return CurvePlacement(pins: pins, dividers: dividers, cutoffs: cutoffs);
}
