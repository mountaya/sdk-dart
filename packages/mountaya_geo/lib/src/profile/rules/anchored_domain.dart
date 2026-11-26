import '../contracts/elevation_domain.dart';
import '../contracts/elevation_series.dart';
import '../contracts/profile_anchor.dart';
import '../contracts/profile_range.dart';
import 'profile_domain.dart';

/// The elevation range a chart is drawn against, by what its scale is
/// anchored on (`geo.profile.domain`).
///
/// [ProfileAnchor.route] frames the whole itinerary whatever the window, so a
/// zoomed curve keeps the height it had; [ProfileAnchor.window] frames the
/// stretch [window] holds, as `profileDomain` reads one, so a zoomed section
/// rescales to its own relief; and [ProfileAnchor.seaLevel] moves only the
/// floor of the route's frame to zero, its ceiling kept, so a sea-level scale
/// is the itinerary's own scale extended downward rather than a second
/// rounding.
ElevationDomain anchoredDomain(
  ElevationSeries series,
  ProfileAnchor anchor, [
  ProfileRange? window,
]) => switch (anchor) {
  ProfileAnchor.route => profileDomain(series),
  ProfileAnchor.window => profileDomain(series, window),
  ProfileAnchor.seaLevel => ElevationDomain(
    min: 0,
    max: profileDomain(series).max,
  ),
};
