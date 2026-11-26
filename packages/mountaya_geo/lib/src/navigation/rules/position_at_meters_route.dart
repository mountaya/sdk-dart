import '../../camera/rules/position_along.dart';
import '../contracts/followed_route.dart';

/// The position [meters] along the line [route] follows, `[longitude,
/// latitude]` in degrees, the very one `positionAtMeters` places on that line
/// (`geo.camera.route-geometry`), to the last digit, read off the measurement
/// the route keeps from when it was followed rather than the line measured
/// again.
///
/// It is what a walk along a route reads at every tick, a replay's or a camera
/// following the traveller: `positionAtMeters` measures the line at each
/// call, a haversine per vertex of the whole route, where this is a binary
/// search over the distances the route holds (`replay-measure` in the
/// contract's `sdk/hot-paths.yaml`). The two answer the same number, since the
/// distance the route holds at a vertex is the one a measurement of the
/// vertices that name a place answers there. A distance at or under 0 is the
/// line's first vertex, one at or past its length the last, and a distance
/// that is `NaN`, or a line with no vertex that names a place, answers `[NaN,
/// NaN]`, a position that names no place.
///
/// `sdk-swift` and `sdk-kotlin` publish it as a second `positionAtMeters`, on
/// a route; Dart has no overloading, so it takes a name of its own (SPEC.md
/// section 5).
List<double> positionAtMetersRoute(FollowedRoute route, double meters) =>
    positionAlong(route.placed, meters);
