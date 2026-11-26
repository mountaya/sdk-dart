/// One figure a section chip under a profile can state about its leg
/// (`geo.profile.section-chips`), each spelled by its contract [id].
enum SectionChipStat {
  /// The leg's own length.
  distance('distance'),

  /// The meters the leg climbs.
  ascent('ascent'),

  /// The meters the leg loses.
  descent('descent'),

  /// The leg's average grade, its climb less its loss over its length, in
  /// degrees.
  grade('grade');

  const SectionChipStat(this.id);

  /// The figure as `geo/profile-section-chips.json` spells it.
  final String id;
}
