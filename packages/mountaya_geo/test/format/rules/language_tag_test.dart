import 'package:mountaya_geo/src/format/rules/language_tag.dart';
import 'package:mountaya_geo/src/format/rules/primary_language.dart';
import 'package:test/test.dart';

/// `CONTRACT-GAPS.md` reads a tag that is no BCP 47 tag as English in the unit
/// patterns and the locale services, where a map's label language reads its
/// primary subtag; these hold the first reading.
void main() {
  test('a tag that is no language tag reads as English', () {
    for (final tag in ['fr-', 'fr CA', '\u0130t', '\uff26\uff32', '']) {
      expect(languageTag(tag), 'en', reason: tag);
      expect(primaryLanguage(tag), 'en', reason: tag);
    }
  });

  test('an underscore parts subtags as a hyphen does', () {
    expect(languageTag('fr_CA'), 'fr-CA');
    expect(primaryLanguage('FR_ca'), 'fr');
  });
}
