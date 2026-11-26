import 'package:mountaya_client/data_schema.dart' as data_schema;
import 'package:mountaya_geo/mountaya_geo.dart';
import 'package:test/test.dart';

void main() {
  test('a tag asks in the language the map labels in for it, in capitals', () {
    expect(dataLanguageFor('fr-CH'), data_schema.Language.fr);
    expect(dataLanguageFor('de_AT'), data_schema.Language.de);
    expect(dataLanguageFor('zh-Hant-TW'), data_schema.Language.zh);
    expect(dataLanguageFor('JA'), data_schema.Language.ja);
    expect(dataLanguageFor('es'), data_schema.Language.es);
    expect(dataLanguageFor('it'), data_schema.Language.it);
  });

  test('a tag naming none of the map\'s languages, or none, asks in EN', () {
    expect(dataLanguageFor('pt-BR'), data_schema.Language.en);
    expect(dataLanguageFor('frr'), data_schema.Language.en);
    expect(dataLanguageFor(''), data_schema.Language.en);
    expect(dataLanguageFor(null), data_schema.Language.en);
    expect(dataLanguageFor(' fr'), data_schema.Language.en);
  });
}
