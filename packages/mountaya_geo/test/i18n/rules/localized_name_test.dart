import 'package:mountaya_client/rest_schema.dart' show Language;
import 'package:mountaya_geo/mountaya_geo.dart';
import 'package:test/test.dart';

/// `geo.i18n.localized-name` lets an empty name fall through; this holds the
/// edge `CONTRACT-GAPS.md` answers past it, as both native SDKs read it.
void main() {
  test('a name of white space is a name', () {
    for (final name in [' ', '\u00a0', '\n', '\u3000']) {
      expect(
        localizedName(
          {Language.en: 'Snow depth', Language.fr: name},
          'snow-depth',
          'fr',
        ),
        name,
        reason: name.codeUnits.toString(),
      );
      expect(
        localizedName({Language.en: name}, 'snow-depth', 'de'),
        name,
        reason: name.codeUnits.toString(),
      );
    }
  });
}
