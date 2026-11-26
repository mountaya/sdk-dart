import 'package:mountaya_client/mountaya_client.dart';
import 'package:test/test.dart';

void main() {
  const response = Response<Object?, Object?>(
    data: null,
    metadata: null,
    status: 200,
    headers: {'x-request-id': 'req_1', 'etag': '"v2"'},
  );

  test('a header is read by its name in any letter case', () {
    expect(response.header('X-Request-Id'), 'req_1');
    expect(response.header('x-request-id'), 'req_1');
    expect(response.header('ETAG'), '"v2"');
  });

  test('a header the answer did not send reads as null', () {
    expect(response.header('Location'), isNull);
    expect(response.header(''), isNull);
  });

  test('a stand-in written with names of another case is read the same', () {
    const standIn = Response<Object?, Object?>(
      data: null,
      metadata: null,
      status: 201,
      headers: {'Location': '/v1/itineraries/itn_1'},
    );
    expect(standIn.header('location'), '/v1/itineraries/itn_1');
    expect(standIn.header('LOCATION'), '/v1/itineraries/itn_1');
  });
}
