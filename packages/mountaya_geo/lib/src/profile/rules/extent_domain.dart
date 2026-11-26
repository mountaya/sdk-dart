import 'dart:math' as math;

import '../contracts/domain_rounding_step.dart';
import '../contracts/elevation_domain.dart';

/// The narrowest elevation range a profile is drawn against, the
/// `minSpanMeters` `geo/profile-domain.json` declares: without it an
/// itinerary that climbs four meters over ten kilometers is drawn as a
/// mountain, its curve filling the plot with its own noise.
const double minDomainSpanMeters = 50;

/// The range a profile with no elevation is drawn against, 0 to 50 m, the
/// `emptyDomain` `geo/profile-domain.json` declares, so a frame drawn before
/// the data arrives is the frame it keeps.
const ElevationDomain emptyElevationDomain = ElevationDomain(
  min: 0,
  max: minDomainSpanMeters,
);

/// How coarsely a profile's elevation domain is rounded outward by its span,
/// the `roundingSteps` `geo/profile-domain.json` declares: by 10 m where the
/// widened span is at most 200 m, by 50 m where it is at most 1,000 m, and by
/// 100 m past that, so an alpine profile reads against hundred-meter lines and
/// a coastal one against ten-meter lines.
const List<DomainRoundingStep> domainRoundingSteps = [
  DomainRoundingStep(stepMeters: 10, uptoSpanMeters: 200),
  DomainRoundingStep(stepMeters: 50, uptoSpanMeters: 1000),
  DomainRoundingStep(stepMeters: 100, uptoSpanMeters: null),
];

/// The elevation range a stated extent is drawn against
/// (`geo.profile.domain`): widened to at least [minDomainSpanMeters] about its
/// middle and rounded outward, its floor down and its ceiling up, to a
/// multiple of the step [domainRoundingSteps] gives its widened span, so it is
/// always wider than a point.
///
/// An extent with either bound missing is [emptyElevationDomain].
ElevationDomain extentDomain(double? min, double? max) {
  if (min == null || max == null) return emptyElevationDomain;
  final measured = max - min;
  final padding = math.max(0.0, minDomainSpanMeters - measured) / 2;
  final step = _roundingStep(math.max(measured, minDomainSpanMeters));
  final floor = ((min - padding) / step).floorToDouble() * step;
  final ceiling = ((max + padding) / step).ceilToDouble() * step;
  return ElevationDomain(
    min: floor,
    max: ceiling > floor ? ceiling : floor + step,
  );
}

/// The step a widened span is rounded by: the first of [domainRoundingSteps]
/// whose ceiling it does not pass, and the last for any other.
double _roundingStep(double span) {
  for (final step in domainRoundingSteps) {
    final upto = step.uptoSpanMeters;
    if (upto == null || span <= upto) return step.stepMeters;
  }
  return domainRoundingSteps.last.stepMeters;
}
