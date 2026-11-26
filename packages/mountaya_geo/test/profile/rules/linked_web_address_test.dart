import 'package:mountaya_geo/mountaya_geo.dart';
import 'package:test/test.dart';

/// `geo.profile.web-address` links a stored address read past "the white space at its ends";
/// `CONTRACT-GAPS.md` answers which white space that is: the set ECMAScript's trim removes, as
/// both native SDKs read it.
void main() {
  test("the white space ECMAScript's trim removes is read past", () {
    expect(
      linkedWebAddress('\ufeff\u3000https://refuge.example/topo\u2029'),
      'https://refuge.example/topo',
    );
    expect(
      linkedWebAddress('\u00a0\t https://refuge.example/\u000b\u2000'),
      'https://refuge.example/',
    );
  });

  test('a next line and a Mongolian vowel separator are no white space', () {
    expect(linkedWebAddress('\u0085https://refuge.example/'), isNull);
    expect(linkedWebAddress('\u180ehttps://refuge.example/'), isNull);
  });
}
