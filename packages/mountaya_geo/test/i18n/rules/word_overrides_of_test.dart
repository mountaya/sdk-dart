import 'package:mountaya_client/rest_schema.dart' show Language;
import 'package:mountaya_geo/mountaya_geo.dart';
import 'package:test/test.dart';

/// `geo.i18n.bundle-resolution` keys overrides by languages spelled as the wire
/// spells them; these hold the edges `CONTRACT-GAPS.md` answers past its cases.
void main() {
  test('a language whose words are not an object is left out', () {
    expect(
      wordOverridesOf({
        'de': 'Karte',
        'fr': {'title': 'Plan'},
        'it': ['Mappa'],
      }),
      const WordOverrides.byLanguage({
        Language.fr: {'title': 'Plan'},
      }),
    );
  });

  test(
    'a key spelled otherwise than the wire spells a language is a section',
    () {
      for (final key in ['FR', 'fr-CA', 'fr_CA', 'Fr']) {
        expect(
          wordOverridesOf({
            key: {'title': 'Plan'},
          }),
          WordOverrides.bySection({
            key: {'title': 'Plan'},
          }),
          reason: key,
        );
      }
    },
  );
}
