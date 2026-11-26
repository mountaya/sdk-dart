import 'dart:convert';
import 'dart:math';
import 'dart:typed_data';

import 'package:mountaya_client/src/transport/contracts/transport_answer.dart';
import 'package:mountaya_client/src/transport/rules/decode_json_body.dart';
import 'package:test/test.dart';

/// Whether this is the isolate the tests run on, set once they start; any other isolate starts
/// with a copy of its own holding `false`: what a reader returns to say where it ran.
bool _onTestIsolate = false;

bool _whereRead(Object? json) => _onTestIsolate;

Object? _keep(Object? json) => json;

Object? _firstOfList(Object? json) => (json as List<Object?>).first;

/// An answer whose body is [bytes], cut into chunks of [size] bytes as a socket hands them over, or
/// in one chunk where it names none.
TransportAnswer _answer(List<int> bytes, {int? size}) {
  final step = max(size ?? bytes.length, 1);
  return TransportAnswer(200, const {}, [
    for (var start = 0; start < bytes.length; start += step)
      Uint8List.fromList(bytes.sublist(start, min(start + step, bytes.length))),
  ]);
}

/// What a decode failed with.
Future<Object> _failure(Future<Object?> decoding) async {
  try {
    await decoding;
  } on Object catch (error) {
    return error;
  }
  fail('the decode succeeded');
}

void main() {
  setUpAll(() => _onTestIsolate = true);

  // Text outside ASCII, so a chunk of seven bytes splits characters between two chunks.
  final value = <String, Object?>{
    'data': {
      'name': 'Col du Galibier — étape 3, 🚴',
      'coordinates': [
        for (var i = 0; i < 200; i++) [6.4 + i / 1000, 45.06, 2642.5],
      ],
      'tags': ['été', '山', null, true, 1e21, -0.5],
    },
  };
  final bytes = utf8.encode(jsonEncode(value));

  group('a body', () {
    test('of many chunks reads whole as one list', () {
      final answer = _answer(bytes, size: 7);
      expect(answer.chunks.length, greaterThan(1));
      expect(answer.length, bytes.length);
      expect(answer.body, bytes);
    });

    test('of one chunk is read as that chunk, and of none as no bytes', () {
      final answer = _answer(bytes);
      expect(answer.body, same(answer.chunks.single));
      expect(TransportAnswer(200, const {}, const []).body, isEmpty);
    });

    test(
      'above the threshold is decoded off the calling isolate, and one at it on it',
      () async {
        expect(
          await decodeJsonBody(
            _answer(bytes),
            _whereRead,
            offIsolateAbove: bytes.length,
          ),
          isTrue,
        );
        expect(
          await decodeJsonBody(
            _answer(bytes, size: 7),
            _whereRead,
            offIsolateAbove: bytes.length - 1,
          ),
          isFalse,
        );
      },
    );

    test(
      'above the threshold decodes from its chunks as it does on the calling isolate',
      () async {
        final here = await decodeJsonBody(
          _answer(bytes),
          _keep,
          offIsolateAbove: bytes.length,
        );
        final elsewhere = await decodeJsonBody(
          _answer(bytes, size: 7),
          _keep,
          offIsolateAbove: 0,
        );
        expect(here, value);
        expect(elsewhere, here);
      },
    );

    test(
      'above the threshold that is no JSON fails as it does on the calling isolate',
      () async {
        final broken = utf8.encode('{"data": [1, 2, "é", ');
        final here = await _failure(
          decodeJsonBody(
            _answer(broken),
            _keep,
            offIsolateAbove: broken.length,
          ),
        );
        final elsewhere = await _failure(
          decodeJsonBody(_answer(broken, size: 3), _keep, offIsolateAbove: 0),
        );
        expect(here, isA<FormatException>());
        here as FormatException;
        expect(
          elsewhere,
          isA<FormatException>()
              .having((error) => error.message, 'message', here.message)
              .having((error) => error.offset, 'offset', here.offset),
        );
      },
    );

    test(
      'above the threshold whose reader throws fails with what it threw',
      () async {
        expect(
          await _failure(
            decodeJsonBody(_answer(bytes), _firstOfList, offIsolateAbove: 0),
          ),
          isA<TypeError>(),
        );
      },
    );
  });
}
