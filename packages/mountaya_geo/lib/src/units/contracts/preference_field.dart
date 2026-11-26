/// A preference a preferences picker offers (`geo.units.preference-choices`):
/// a member of `UnitPreferences`, carrying the contract's spelling, which is
/// also the key of the word heading it in the elements' `preferences` section.
enum PreferenceField {
  /// The measurement system lengths are stated in.
  length('length'),

  /// The form a travel rate takes.
  pace('pace'),

  /// The notation a slope is stated in.
  slope('slope'),

  /// The scale a temperature is stated in.
  temperature('temperature'),

  /// The language the reader reads, which the map labels in too.
  language('language');

  const PreferenceField(this.id);

  /// The preference as `geo/preference-choices.json` spells it.
  final String id;
}
