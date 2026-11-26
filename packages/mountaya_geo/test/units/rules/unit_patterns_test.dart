import 'package:mountaya_geo/src/units/rules/unit_patterns.dart';
import 'package:test/test.dart';

/// CONTRACT-GAPS, `geo.profile.unit-formatting`: the fixture's cases are in
/// English and French alone; these hold how a language is read into the table,
/// and the five languages no case covers, value for value the native SDKs'.
void main() {
  test('a language is read by its primary subtag, without regard to case', () {
    final french = unitPatterns('fr');
    for (final language in ['fr-CA', 'FR_ca', 'Fr-be']) {
      expect(
        identical(unitPatterns(language), french),
        isTrue,
        reason: language,
      );
    }
    expect(identical(unitPatterns('IT'), unitPatterns('it')), isTrue);
  });

  test('a language the table holds none for, and a tag that is no language '
      'tag, write English', () {
    final english = unitPatterns('en');
    for (final language in ['frr', 'pl', 'pt-BR', '', 'fr CA', '-fr']) {
      expect(
        identical(unitPatterns(language), english),
        isTrue,
        reason: language,
      );
    }
  });

  test('English writes an hour and a minute narrow, and a rate in miles as '
      'mph', () {
    final english = unitPatterns('en');
    expect(english.hour, '{0}h');
    expect(english.minute, '{0}m');
    expect(english.milePerHour, '{0} mph');
    expect(english.minutePerMile, '{0} min/mi');
  });

  test('Spanish and Italian group from 10,000, and the five others from '
      '1,000', () {
    expect(
      {
        for (final language in ['de', 'en', 'es', 'fr', 'it', 'ja', 'zh'])
          language: unitPatterns(language).minimumGroupingDigits,
      },
      {'de': 1, 'en': 1, 'es': 2, 'fr': 1, 'it': 2, 'ja': 1, 'zh': 1},
    );
  });

  test('the five languages no case covers write CLDR 48\'s patterns', () {
    final german = unitPatterns('de');
    expect(german.percent, '{0}\u00a0%');
    expect(german.minutePerKilometer, '{0} Min./km');
    expect(german.minute, '{0} Min.');
    final spanish = unitPatterns('es');
    expect(spanish.percent, '{0}\u00a0%');
    expect(spanish.milePerHour, '{0} mi/h');
    expect(spanish.minute, '{0}min');
    final italian = unitPatterns('it');
    expect(italian.percent, '{0}%');
    expect(italian.celsius, '{0} \u00b0C');
    final japanese = unitPatterns('ja');
    expect(japanese.minutePerKilometer, '{0} \u5206/km');
    expect(japanese.milePerHour, '{0} mph');
    final chinese = unitPatterns('zh');
    expect(chinese.kilometer, '{0}\u516c\u91cc');
    expect(chinese.hour, '{0}\u5c0f\u65f6');
    expect(chinese.minutePerMile, '{0}\u5206\u949f/\u82f1\u91cc');
  });
}
