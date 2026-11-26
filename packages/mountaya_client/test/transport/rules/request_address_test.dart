import 'package:mountaya_client/mountaya_client.dart';
import 'package:mountaya_client/src/transport/rules/request_address.dart';
import 'package:test/test.dart';

void main() {
  final origin = Uri.parse('https://api.mountaya.com/');

  test('fills every parameter a template names, each one path segment', () {
    expect(
      requestAddress(
        origin,
        '/v1/organizations/{organization_id}/members/{user_id}',
        pathParameters: const {'organization_id': 'org 1', 'user_id': 'a/b'},
      ).toString(),
      'https://api.mountaya.com/v1/organizations/org%201/members/a%2Fb',
    );
  });

  test('reads each template on its own, call after call', () {
    final first = requestAddress(
      origin,
      '/v1/zones/{zone_id}',
      pathParameters: const {'zone_id': 'z1'},
    );
    final second = requestAddress(
      origin,
      '/v1/itineraries/{itinerary_id}/segments/{segment_id}',
      pathParameters: const {'itinerary_id': 'i1', 'segment_id': 's2'},
    );
    expect(first.path, '/v1/zones/z1');
    expect(second.path, '/v1/itineraries/i1/segments/s2');
  });

  test('refuses a parameter the template names and the call does not give', () {
    expect(
      () => requestAddress(
        origin,
        '/v1/zones/{zone_id}',
        pathParameters: const {'other': 'x'},
      ),
      throwsA(isA<ConfigurationException>()),
    );
  });

  // `CONTRACT-GAPS.md`, `getItineraryPace` (`speed`): a number in a query is the platform's
  // shortest text that reads back as the same number, which on the Dart VM and in an ahead-of-time
  // build is `double.toString`'s, an exponent only below a millionth and from 10^21 up.
  test('writes a number as its shortest text that reads back as itself', () {
    String written(num speed) =>
        requestAddress(origin, '/v1/x', query: {'speed': speed}).query;
    expect(written(5.0), 'speed=5.0');
    expect(written(5), 'speed=5');
    expect(written(4.5), 'speed=4.5');
    expect(written(0.00001), 'speed=0.00001');
    expect(written(12345678.9), 'speed=12345678.9');
    expect(written(1e-7), 'speed=1e-7');
    expect(written(1e21), 'speed=1e%2B21');
  });

  // `CONTRACT-GAPS.md`, array and object parameters: a list is OpenAPI's default exploded form.
  test('writes a list as one pair per item', () {
    expect(
      requestAddress(
        origin,
        '/v1/x',
        query: const {
          'tags': ['a', 'b'],
          'none': <String>[],
        },
      ).query,
      'tags=a&tags=b',
    );
  });
}
