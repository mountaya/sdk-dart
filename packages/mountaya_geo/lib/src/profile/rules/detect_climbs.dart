import '../../units/contracts/proportion_unit.dart';
import '../../units/rules/convert_proportion.dart';
import '../contracts/climb.dart';
import '../contracts/route_profile_point.dart';
import 'climb_category_for.dart';

/// The run a climb's opening grade is measured over, the `openWindowKm`
/// `geo/climbs.json` declares: the grade from the last sample at least this
/// far back.
const double climbOpenWindowKm = 0.3;

/// The grade over the open window at which a climb opens, the
/// `openGradePercent` `geo/climbs.json` declares.
const double climbOpenGradePercent = 3;

/// The grade under which a climb has levelled off, the `closeGradePercent`
/// `geo/climbs.json` declares: lower than the opening grade, so a brief easing
/// does not split one ascent in two.
const double climbCloseGradePercent = 1;

/// How far the grade must stay under [climbCloseGradePercent] before a climb
/// closes at its summit, the `closeWindowKm` `geo/climbs.json` declares.
const double climbCloseWindowKm = 0.5;

/// The shortest climb kept, foot to summit, the `minClimbLengthKm`
/// `geo/climbs.json` declares: a badge on a bump reads as noise.
const double minClimbLengthKm = 0.5;

/// The meters in a kilometer.
const double _metersPerKilometer = 1000;

/// The categorized climbs on [points], ascending by distance, in order of
/// their start (`geo.profile.climbs`).
///
/// A climb opens where the grade from the last sample at least
/// [climbOpenWindowKm] back reaches [climbOpenGradePercent], its foot at that
/// sample, and tracks its summit, the highest sample so far. It closes once
/// that grade has stayed under [climbCloseGradePercent] for
/// [climbCloseWindowKm], or at the end of the series, and the span is cut at
/// its summit, not at the flat that followed. A span shorter than
/// [minClimbLengthKm], or one `climbCategoryFor` gives no category, is
/// dropped.
///
/// Every window is read in kilometers as the samples carry them, the run a
/// difference of two distances, so 1.2 - 0.9, a hair under 0.3, is short of
/// the open window.
List<Climb> detectClimbs(List<RouteProfilePoint> points) {
  final climbs = <Climb>[];
  if (points.length < 2) return climbs;
  _OpenClimb? open;
  double? easingSinceKm;
  for (var index = 1; index < points.length; index++) {
    final point = points[index];
    final grade = _rollingGradePercent(points, index);
    if (grade == null) continue;
    final climb = open;
    if (climb == null) {
      if (grade >= climbOpenGradePercent) {
        final foot = _footOf(points, index);
        open = _OpenClimb(
          foot.distanceKm,
          foot.elevation,
          point.distanceKm,
          point.elevation,
        );
      }
      continue;
    }
    if (point.elevation > climb.peakElevation) {
      climb
        ..peakElevation = point.elevation
        ..peakKm = point.distanceKm;
      easingSinceKm = null;
    }
    if (grade < climbCloseGradePercent) {
      final since = easingSinceKm ?? point.distanceKm;
      easingSinceKm = since;
      if (point.distanceKm - since >= climbCloseWindowKm) {
        if (climb.closedAtSummit() case final closed?) climbs.add(closed);
        open = null;
        easingSinceKm = null;
      }
    } else {
      easingSinceKm = null;
    }
  }
  if (open?.closedAtSummit() case final closed?) climbs.add(closed);
  return climbs;
}

/// A climb while it is open: its foot, and the summit it has reached so far.
final class _OpenClimb {
  _OpenClimb(
    this.startKm,
    this.startElevation,
    this.peakKm,
    this.peakElevation,
  );

  final double startKm;
  final double startElevation;
  double peakKm;
  double peakElevation;

  /// The climb cut at its summit, or `null` where it is too short or too easy
  /// to keep.
  Climb? closedAtSummit() {
    final lengthKm = peakKm - startKm;
    final lengthMeters = lengthKm * _metersPerKilometer;
    final rise = peakElevation - startElevation;
    final ratio = lengthKm > 0 ? rise / lengthMeters : 0.0;
    final avgGradePercent = convertProportion(
      ratio,
      ProportionUnit.ratio,
      ProportionUnit.percent,
    );
    final category = climbCategoryFor(lengthMeters, avgGradePercent);
    if (category == null) return null;
    if (!(lengthKm >= minClimbLengthKm)) return null;
    return Climb(
      startKm: startKm,
      endKm: peakKm,
      peakElevation: peakElevation,
      avgGradePercent: avgGradePercent,
      category: category,
    );
  }
}

/// The grade, in percent, from the last sample at least [climbOpenWindowKm]
/// before the sample at [index] to it, or `null` while the series has not
/// covered a full window.
double? _rollingGradePercent(List<RouteProfilePoint> points, int index) {
  final end = points[index];
  for (var back = index - 1; back >= 0; back--) {
    final start = points[back];
    final runKm = end.distanceKm - start.distanceKm;
    if (runKm >= climbOpenWindowKm) {
      return convertProportion(
        (end.elevation - start.elevation) / (runKm * _metersPerKilometer),
        ProportionUnit.ratio,
        ProportionUnit.percent,
      );
    }
  }
  return null;
}

/// The foot of a climb opening at the sample at [index]: the last sample at
/// least the open window back.
RouteProfilePoint _footOf(List<RouteProfilePoint> points, int index) {
  final point = points[index];
  for (var back = index - 1; back >= 0; back--) {
    if (point.distanceKm - points[back].distanceKm >= climbOpenWindowKm) {
      return points[back];
    }
  }
  return point;
}
