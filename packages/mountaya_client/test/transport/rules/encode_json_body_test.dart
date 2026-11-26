import 'dart:convert';

import 'package:mountaya_client/data_schema.dart' as data_schema;
import 'package:mountaya_client/rest_schema.dart' as rest_schema;
import 'package:mountaya_client/src/transport/rules/encode_json_body.dart';
import 'package:test/test.dart';

/// How the transport wrote a body before it wrote it in one pass: the text, then its UTF-8.
List<int> _twoPasses(Object? json) => utf8.encode(jsonEncode(json));

/// A value that is not JSON itself and says what it is through `toJson`.
final class _Place {
  const _Place();

  Map<String, Object?> toJson() => {'name': 'Zermatt', 'altitude': 1608};
}

void main() {
  group('a JSON body is the bytes the text and its UTF-8 made, for', () {
    final bodies = <String, Object?>{
      'a printed write that clears a field': (rest_schema.ItineraryUpdateParams(
        name: 'Tour du Mont Blanc — étape 1',
      )..description = null).toJson(),
      'a printed Data API input': data_schema.GeocodeInput(
        query: 'Genève, Zürich, 東京',
      ).toJson(),
      'a Data API request with its digest': {
        'query':
            r'query Geocode($input: GeocodeInput!) {'
            '\n  geocode(input: \$input) { places { name } }\n}',
        'variables': {
          'input': {'query': 'Chamonix-Mont-Blanc'},
        },
        'extensions': {
          'persistedQuery': {'version': 1, 'sha256Hash': 'ab' * 32},
        },
      },
      'text outside ASCII and outside the Basic Multilingual Plane': {
        'name': 'Refuge du Goûter → 🏔️, 山小屋, Ελλάδα',
      },
      'a surrogate pair, and a lead and a trail standing alone': {
        'pair': '\u{1F600}',
        'lead': 'a${String.fromCharCode(0xD83D)}b',
        'trail': '${String.fromCharCode(0xDE00)}z',
      },
      'controls, quotes, backslashes and line separators': {
        'text': '\u0000\u0001\b\t\n\f\r\u001f"\\/\u007f\u0085  ',
      },
      'numbers': [0, -0.0, 1, -1, 0.1, 1.5e-7, 1e21, 4294967296, -1234.5678],
      'empty and absent values': {
        'list': <Object?>[],
        'map': <String, Object?>{},
        'none': null,
        'yes': true,
        'no': false,
        'text': '',
      },
      'a value written through its toJson': [const _Place()],
      'a string alone': 'é',
    };
    for (final MapEntry(key: name, value: body) in bodies.entries) {
      test(name, () => expect(encodeJsonBody(body), _twoPasses(body)));
    }
  });

  test('refuses a value JSON cannot hold, as jsonEncode does', () {
    final value = {'at': Object()};
    final expected = isA<JsonUnsupportedObjectError>().having(
      (error) => error.toString(),
      'message',
      'Converting object to an encodable object failed: Instance of '
          "'Object'",
    );
    expect(() => jsonEncode(value), throwsA(expected));
    expect(() => encodeJsonBody(value), throwsA(expected));
  });
}
