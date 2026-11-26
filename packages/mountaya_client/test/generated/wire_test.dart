import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:mountaya_client/data_schema.dart' as data_schema;
import 'package:mountaya_client/mountaya_client.dart';
import 'package:mountaya_client/rest_schema.dart' as rest_schema;
import 'package:test/test.dart';

const _read = OperationDeclaration(
  surface: Surface.rest,
  operationId: 'readLink',
  method: 'GET',
  path: '/v1/links/{link_id}',
  idempotent: true,
  timeout: Duration(seconds: 30),
  credentials: CredentialDeclaration(
    actingUser: ActingUser.none,
    acceptsShareToken: false,
    requiresSession: false,
    requiresSecretKey: false,
    takesNoCredential: false,
    pendingInvitee: false,
  ),
);

Object? _keep(Object? json) => json;

http.Response _answer(Object? data) => http.Response(
  jsonEncode({'data': data}),
  200,
  headers: {'content-type': 'application/json', 'x-request-id': 'r1'},
);

/// A `format: uri` value is a web address held as its text: an answer's is kept as the wire sent
/// it, whatever it holds, and one a caller builds is held to a scheme as its request is written
/// (`transport.response.envelope`).
void main() {
  group('a URL in an answer', () {
    test('reads as the text the wire sent', () {
      final link = rest_schema.WaypointLink.fromJson({
        'label': 'Refuge',
        'url': 'https://refuge.example/booking',
      });
      expect(link.url, Url('https://refuge.example/booking'));
      expect(link.url.text, 'https://refuge.example/booking');
      final data = data_schema.WaypointLink.fromJson({
        'url': 'mailto:refuge@example.com',
      });
      expect(data.url, 'mailto:refuge@example.com');
    });

    test('is kept as written where Uri would write it otherwise', () {
      for (final text in [
        'HTTPS://REFUGE.example:443/a/../b',
        'https://refuge.example/sale-50%-off',
        'https://réservation.example/chambres',
        'https://refuge.example/caf%C3%A9',
      ]) {
        expect(
          rest_schema.WaypointLink.fromJson({
            'label': 'Refuge',
            'url': text,
          }).url,
          text,
          reason: text,
        );
      }
    });

    test('with no scheme is kept as sent, and fails nothing', () {
      for (final text in ['www.example.com', '/v1/x', 'https:']) {
        expect(
          rest_schema.WaypointLink.fromJson({
            'label': 'Refuge',
            'url': text,
          }).url,
          text,
          reason: text,
        );
        expect(
          data_schema.WaypointLink.fromJson({'url': text}).url,
          text,
          reason: text,
        );
      }
    });

    test(
      'that is no string fails the decode as the base ApiException',
      () async {
        final client = Mountaya(
          credential: Credential.publishable(key: 'pk_test_abc'),
          httpClient: MockClient(
            (_) async => _answer({'label': 'Refuge', 'url': 42}),
          ),
        );
        await expectLater(
          client.send(
            _read,
            decodeData: rest_schema.WaypointLink.fromJson,
            decodeMetadata: _keep,
            pathParameters: const {'link_id': 'l1'},
          ),
          throwsA(
            isA<ApiException>()
                .having((error) => error.name, 'name', 'ApiError')
                .having((error) => error.status, 'status', 200)
                .having((error) => error.requestId, 'requestId', 'r1')
                .having(
                  (error) => error.cause,
                  'cause',
                  isA<FormatException>(),
                ),
          ),
        );
        await client.close();
      },
    );
  });

  group('a URL a caller builds', () {
    test('with a scheme is written as its text', () {
      final link = rest_schema.WaypointLink(
        label: 'Refuge',
        url: const Url('https://refuge.example/booking'),
      );
      expect(link.toJson(), {
        'label': 'Refuge',
        'url': 'https://refuge.example/booking',
      });
    });

    test('with no scheme is refused with ConfigurationException', () {
      for (final url in const [
        Url('www.example.com'),
        Url('/v1/x'),
        Url('https:'),
      ]) {
        expect(
          () => rest_schema.WaypointLink(label: 'Refuge', url: url).toJson(),
          throwsA(isA<ConfigurationException>()),
          reason: '$url',
        );
      }
      final contact = rest_schema.WaypointContact()
        ..website = const Url('refuge.example');
      expect(contact.toJson, throwsA(isA<ConfigurationException>()));
    });

    test('with no scheme is refused before any request', () async {
      final sent = <http.BaseRequest>[];
      final client = Mountaya(
        credential: Credential.publishable(
          key: 'pk_test_abc',
          sessionToken: const SessionToken.value('sess_abc'),
        ),
        httpClient: MockClient((request) async {
          sent.add(request);
          return _answer(null);
        }),
      );
      await expectLater(
        () => client.studio.itineraries.patchItineraryWaypoint(
          itinerary_id: 'itn',
          waypoint_id: 'wpt',
          body: rest_schema.WaypointUpdateParams()
            ..contact = (rest_schema.WaypointContact()
              ..website = const Url('refuge.example/booking')),
        ),
        throwsA(isA<ConfigurationException>()),
      );
      expect(sent, isEmpty);
      await client.close();
    });
  });
}
