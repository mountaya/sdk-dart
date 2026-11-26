import 'package:mountaya_client/rest_schema.dart' show Language;
import 'package:mountaya_geo/mountaya_geo.dart';
import 'package:test/test.dart';

/// `geo.i18n.counted-words` proves English and French; these hold the forms
/// `CONTRACT-GAPS.md` answers for a language the words table does not hold and
/// for a count below zero, as the native SDKs answer them.
void main() {
  const word = {'one': 'the one form', 'other': 'the other form'};

  test('a language the words table does not hold takes the one form for one '
      'alone', () {
    expect(countedText(word, 1, Language('de')), 'the one form');
    expect(countedText(word, 0, Language('de')), 'the other form');
    expect(countedText(word, 2, Language('ja')), 'the other form');
    // CLDR's Portuguese rule takes `one` for zero too; English's rule does not.
    expect(countedText(word, 0, Language('pt')), 'the other form');
  });

  test('French takes the one form for zero and one exactly, so a count below '
      'zero takes the other form', () {
    expect(countedText(word, 0, Language('fr')), 'the one form');
    expect(countedText(word, 1, Language('fr')), 'the one form');
    expect(countedText(word, -1, Language('fr')), 'the other form');
  });

  test('a count below zero takes the other form in English', () {
    expect(countedText(word, -1, Language('en')), 'the other form');
  });

  test('a form fills its first `{count}`, a placeholder of another name '
      'passed over', () {
    expect(
      countedText({'other': '{n} of {count}, {count}'}, 2, Language('en')),
      '{n} of 2, {count}',
    );
  });
}
