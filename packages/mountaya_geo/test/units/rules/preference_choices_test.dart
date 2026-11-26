import 'package:mountaya_geo/mountaya_geo.dart';
import 'package:test/test.dart';

/// `geo.units.preference-choices` checks an option the set holds; this holds a
/// unit the contract does not list, which `CONTRACT-GAPS.md` answers as the
/// native SDKs do: none of that preference's options is checked.
void main() {
  test('a unit the contract does not list checks none of its options', () {
    final choices = preferenceChoices(
      UnitPreferences(
        language: 'fr-CA',
        length: UnitLength('nautical'),
        pace: UnitPace('per-lap'),
        slope: UnitSlope('per-mille'),
        temperature: UnitTemperature('kelvin'),
      ),
    );
    expect(choices.map((choice) => choice.field), [
      PreferenceField.length,
      PreferenceField.pace,
      PreferenceField.slope,
      PreferenceField.temperature,
      PreferenceField.language,
    ]);
    for (final choice in choices.take(4)) {
      expect(
        choice.options.map((option) => option.isChecked),
        everyElement(isFalse),
        reason: '${choice.field}',
      );
    }
    // The language is read apart, by its primary subtag, and stays checked.
    expect(
      [
        for (final option in choices.last.options)
          if (option.isChecked) option.value,
      ],
      [const PreferenceValue(field: PreferenceField.language, id: 'fr')],
    );
  });
}
