import 'package:flutter_test/flutter_test.dart';
import 'package:mountaya_elements_flutter/src/renderer/rules/credit_text.dart';

void main() {
  test('a credit reads as the text its markup shows', () {
    expect(
      creditText(
        '<a href="https://www.openstreetmap.org/copyright" target="_blank">'
        '&copy; OpenStreetMap contributors</a>',
      ),
      '© OpenStreetMap contributors',
    );
    expect(
      creditText('Imagery &amp; data &#169; &#xA9;'),
      'Imagery & data © ©',
    );
  });

  test('a reference naming no character is kept as it was written', () {
    expect(
      creditText('&#xD800; &#1114112; &unknown;'),
      '&#xD800; &#1114112; &unknown;',
    );
  });

  test('a credit opens its first link only where that is a web address', () {
    expect(
      creditLink(
        '<a href=\'https://mountaya.com/\'>&copy; Mountaya</a> '
        '<a href="https://example.com/">second</a>',
      ),
      'https://mountaya.com/',
    );
    expect(creditLink('<a href="javascript:alert(1)">x</a>'), isNull);
    expect(creditLink('&copy; Nobody'), isNull);
  });
}
