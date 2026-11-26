/// A band of the steepness classification a slope overlay paints, the table
/// kept apart from the slope ramp with thresholds of its own
/// (`geo.profile.slope-ramp`).
///
/// Each is spelled by its contract id and starts at [fromDegrees], the class
/// above it starting where it ends; a slope under the first class has none.
/// The set is the contract's own and closed.
enum SteepnessClass {
  /// 25 degrees, up to 30.
  from25To30('25-30', 25),

  /// 30 degrees, up to 35.
  from30To35('30-35', 30),

  /// 35 degrees, up to 40.
  from35To40('35-40', 35),

  /// 40 degrees, up to 45.
  from40To45('40-45', 40),

  /// 45 degrees and steeper.
  from45('45+', 45);

  const SteepnessClass(this.id, this.fromDegrees);

  /// The class as `geo/slope-ramp.json` spells it, `30-35`.
  final String id;

  /// The least slope of the class, in degrees.
  final double fromDegrees;
}
