import 'package:mountaya_client/src/transport/rules/header_value.dart';
import 'package:test/test.dart';

void main() {
  test('a name is folded over ASCII letters alone', () {
    expect(headerValue({'x-mountaya-a': '1'}, 'X-MOUNTAYA-A'), '1');
    // `K` (U+212A, the Kelvin sign) folds to `k` under Unicode's rules, never under HTTP's.
    expect(headerValue({'k': '1'}, 'K'), isNull);
  });

  test('the lower-cased name is read before any other spelling', () {
    expect(headerValue({'ETag': 'a', 'etag': 'b'}, 'ETAG'), 'b');
  });
}
