import '../contracts/climb_category.dart';

/// The average grade under which a stretch is never a categorized climb
/// whatever its length, the `minGradePercent` `geo/climbs.json` declares: a
/// 2 % false flat scores no category even over 50 km.
const double minClimbGradePercent = 3;

/// The category of a climb [lengthMeters] long at an average grade of
/// [avgGradePercent] (`geo.profile.climbs`): the hardest whose
/// [ClimbCategory.minimumScore] the score, the length times the grade, reaches.
///
/// 4 km at 4 % scores 16,000, Cat 3, and 8 km at 10 % 80,000, hors catégorie.
///
/// `null` under a [minClimbGradePercent] grade, never categorized, under the
/// Cat 4 score, too easy to badge, and where either figure is no finite
/// number.
ClimbCategory? climbCategoryFor(double lengthMeters, double avgGradePercent) {
  if (!lengthMeters.isFinite || !avgGradePercent.isFinite) return null;
  if (avgGradePercent < minClimbGradePercent) return null;
  final score = lengthMeters * avgGradePercent;
  ClimbCategory? reached;
  for (final category in ClimbCategory.values) {
    if (score >= category.minimumScore) reached = category;
  }
  return reached;
}
