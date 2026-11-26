import '../contracts/steepness_class.dart';

/// The slug of the overlay the steepness classes paint, the
/// `steepnessOverlaySlug` `geo/slope-ramp.json` declares.
const String steepnessOverlaySlug = 'steepness';

/// The steepness class a slope of [degrees] falls in
/// (`geo.profile.slope-ramp`): the last class whose
/// [SteepnessClass.fromDegrees] it reaches, so 30 degrees is `30-35` and 45 or
/// more `45+`.
///
/// `null` under 25 degrees, where no class begins, and for a slope that is no
/// number. A descent is read as written, so it falls in none.
SteepnessClass? classifySteepness(double degrees) {
  SteepnessClass? reached;
  for (final steepness in SteepnessClass.values) {
    if (degrees >= steepness.fromDegrees) reached = steepness;
  }
  return reached;
}
