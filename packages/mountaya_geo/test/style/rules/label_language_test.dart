import 'package:mountaya_geo/mountaya_geo.dart';
import 'package:test/test.dart';

/// `geo.style.label-language` reads well-formed tags; these hold the edges
/// `CONTRACT-GAPS.md` answers for a malformed one, as both native SDKs read it.
void main() {
  test('a tag ending in a separator reads its primary subtag', () {
    expect(labelLanguage('fr-'), 'fr');
    expect(labelLanguage('fr_'), 'fr');
    expect(labelLanguage('DE-'), 'de');
  });

  test('a tag parted by a space is one run, which labels in English', () {
    expect(labelLanguage('fr CA'), 'en');
    expect(labelLanguage(' fr'), 'en');
  });

  test('only the ASCII capitals fold', () {
    expect(labelLanguage('IT'), 'it');
    // A dotted capital I and fullwidth letters are no ASCII capitals.
    expect(labelLanguage('\u0130t'), 'en');
    expect(labelLanguage('\uff26\uff32'), 'en');
  });
}
