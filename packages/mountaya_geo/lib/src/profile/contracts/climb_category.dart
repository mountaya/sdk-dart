/// The category a climb is badged with, in ascending severity, the roadbook's
/// vocabulary: Cat 4, the lightest categorized climb, through Cat 1, then hors
/// catégorie, beyond categorization (`geo.profile.climbs`).
///
/// Each is spelled by its contract id and reached at [minimumScore], a
/// climb's length in meters times its average grade in percent. The set is the
/// contract's own and closed.
enum ClimbCategory {
  /// Cat 4, from a score of 8,000: 2 km at 4 %.
  category4('4', 8000),

  /// Cat 3, from 16,000: 4 km at 4 %.
  category3('3', 16000),

  /// Cat 2, from 32,000: 4 km at 8 %.
  category2('2', 32000),

  /// Cat 1, from 64,000: 6.4 km at 10 %.
  category1('1', 64000),

  /// Hors catégorie, from 80,000: 8 km at 10 %.
  horsCategorie('hc', 80000);

  const ClimbCategory(this.id, this.minimumScore);

  /// The category as `geo/climbs.json` spells it, `4` to `1`, then `hc`.
  final String id;

  /// The least score of the category.
  final double minimumScore;
}
