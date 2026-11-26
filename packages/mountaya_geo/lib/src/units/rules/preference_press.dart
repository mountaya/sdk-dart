import '../contracts/preference_field.dart';
import '../contracts/preference_press.dart';
import '../contracts/preference_value.dart';
import '../contracts/unit_length.dart';
import '../contracts/unit_pace.dart';
import '../contracts/unit_preferences.dart';
import '../contracts/unit_slope.dart';
import '../contracts/unit_temperature.dart';
import '../../style/rules/label_language.dart';

/// What a press on the option [value] of a preferences picker made over
/// [preferences] asks for (`geo.units.preference-choices`).
///
/// It is the whole set, the pressed preference changed and every other as it
/// was, and, for a language, the language the map relabels in, read as a
/// label language, since a language is a concern of the map's labels as well.
/// The set is reported rather than kept: units are an app's own concern, read
/// by surfaces a picker cannot see, so a picker holds no set of its own. A
/// press on the option the set holds reports the set as it stands.
PreferencePress preferencePress(
  UnitPreferences preferences,
  PreferenceValue value,
) => switch (value.field) {
  PreferenceField.length => PreferencePress(
    next: preferences.copyWith(length: UnitLength(value.id)),
  ),
  PreferenceField.pace => PreferencePress(
    next: preferences.copyWith(pace: UnitPace(value.id)),
  ),
  PreferenceField.slope => PreferencePress(
    next: preferences.copyWith(slope: UnitSlope(value.id)),
  ),
  PreferenceField.temperature => PreferencePress(
    next: preferences.copyWith(temperature: UnitTemperature(value.id)),
  ),
  PreferenceField.language => PreferencePress(
    next: preferences.copyWith(language: value.id),
    relabel: labelLanguage(value.id),
  ),
};
