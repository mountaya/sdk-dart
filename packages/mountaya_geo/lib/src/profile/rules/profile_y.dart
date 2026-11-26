import '../contracts/elevation_domain.dart';
import 'profile_x.dart';

/// Where an elevation stands between the floor and the ceiling of a domain
/// with no span: half way.
const double _noSpanFraction = 0.5;

/// Where a profile draws [elevation] down its square
/// (`geo.profile.plot-scale`), upside down as a screen counts: the [domain]'s
/// ceiling at [profileTopInset] from the top and its floor at
/// [profileBaseline], an elevation outside the domain held to the frame, and
/// every elevation half way between the two where the domain has no span.
///
/// The position is rounded to a thousandth of a unit, a half up, finer than
/// any screen resolves.
double profileY(double elevation, ElevationDomain domain) {
  final span = domain.max - domain.min;
  final fraction = span > 0
      ? ((elevation - domain.min) / span).clamp(0.0, 1.0)
      : _noSpanFraction;
  return plotUnit(
    profileTopInset + (1 - fraction) * (profileBaseline - profileTopInset),
  );
}
