import '../contracts/preference_choice.dart';
import '../contracts/preference_field.dart';
import '../contracts/preference_label.dart';
import '../contracts/preference_option.dart';
import '../contracts/preference_value.dart';
import '../contracts/unit_length.dart';
import '../contracts/unit_pace.dart';
import '../contracts/unit_preferences.dart';
import '../contracts/unit_slope.dart';
import '../contracts/unit_temperature.dart';
import '../../i18n/rules/language_endonyms.dart';
import '../../style/rules/label_language.dart';

/// The measurement systems in the order the contract lists them, each with
/// the key of its word.
const List<(String, String)> _lengthOptions = [
  (UnitLength.metric, 'metric'),
  (UnitLength.imperial, 'imperial'),
];

/// The forms a travel rate takes in the order the contract lists them, each
/// with the key of its word.
const List<(String, String)> _paceOptions = [
  (UnitPace.perTime, 'perTime'),
  (UnitPace.perDistance, 'perDistance'),
];

/// The slope notations in the order the contract lists them, each with the
/// key of its word.
const List<(String, String)> _slopeOptions = [
  (UnitSlope.degrees, 'degrees'),
  (UnitSlope.percentage, 'percentage'),
];

/// The temperature scales in the order the contract lists them, each with the
/// key of its word.
const List<(String, String)> _temperatureOptions = [
  (UnitTemperature.celsius, 'celsius'),
  (UnitTemperature.fahrenheit, 'fahrenheit'),
];

/// What a preferences picker offers over [preferences]
/// (`geo.units.preference-choices`).
///
/// It offers the length system, the form a travel rate takes, the slope
/// notation, the temperature scale and the label language, in that order,
/// each option in the order the contract lists it, a unit labelled by its word
/// of the elements' `preferences` section and a language by its own name. An
/// option is checked where the set holds it, a unit spelled the same, and a
/// language as the map reads one, by its primary subtag: a set holding `fr-CA`
/// checks French, and one holding a tag the map labels in no language of,
/// `pt-BR`, checks English. A unit the set holds that the contract does not
/// list checks none of its options.
List<PreferenceChoice> preferenceChoices(UnitPreferences preferences) {
  final language = labelLanguage(preferences.language);
  return [
    _unitChoice(PreferenceField.length, _lengthOptions, preferences.length),
    _unitChoice(PreferenceField.pace, _paceOptions, preferences.pace),
    _unitChoice(PreferenceField.slope, _slopeOptions, preferences.slope),
    _unitChoice(
      PreferenceField.temperature,
      _temperatureOptions,
      preferences.temperature,
    ),
    PreferenceChoice(
      field: PreferenceField.language,
      options: [
        for (final value in labelLanguages)
          PreferenceOption(
            value: PreferenceValue(field: PreferenceField.language, id: value),
            label: PreferenceLabel.name(languageEndonyms[value] ?? value),
            isChecked: value == language,
          ),
      ],
    ),
  ];
}

/// The choice of the unit preference [field] among [options], checked where
/// [held] spells the option's value.
PreferenceChoice _unitChoice(
  PreferenceField field,
  List<(String, String)> options,
  String held,
) => PreferenceChoice(
  field: field,
  options: [
    for (final (value, word) in options)
      PreferenceOption(
        value: PreferenceValue(field: field, id: value),
        label: PreferenceLabel.word(word),
        isChecked: value == held,
      ),
  ],
);
