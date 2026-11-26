import 'package:mountaya_client/data_schema.dart' as data_schema;
import 'package:mountaya_client/mountaya_client.dart';
import 'package:mountaya_client/rest_schema.dart' as rest_schema;
import 'package:mountaya_client/src/generated/facts.dart';
import 'package:mountaya_tool/conformance.dart';
import 'package:mountaya_tool/transport_testing.dart'
    show ModelInstances, decodedJson, readContractModel;
import 'package:test/test.dart';

/// The printed types read the JSON the contract describes and write it back unchanged: one
/// instance of every component of the core and every Data API type, built from `sdk/model.json`,
/// round-trips, and a handful of answers as the API writes them decode to what they say.
///
/// The admin unit's components and the webhook events are `mountaya_admin`'s, which holds them
/// the same way.
void main() {
  group('real answers', _answers);

  final model = readContractModel();
  if (model == null) {
    test(
      'decoding · contract checkout',
      () => fail('the schemas checkout is absent'),
      skip: ContractCheckout.isRequired
          ? false
          : 'the schemas checkout is absent',
    );
    return;
  }

  for (final (key, roundTrips) in [
    ('rest', restRoundTrips),
    ('tiles', tileRoundTrips),
  ]) {
    final instances = ModelInstances.openApi(_map(model[key]));
    group('$key round trips', () {
      for (final schema in instances.schemas.values) {
        final name = schema['name'] as String;
        if (schema['role'] == 'envelope' || schema['unit'] != 'core') continue;
        test(name, () {
          final roundTrip = roundTrips[name];
          if (roundTrip == null) fail('no printed reading of $name');
          final json = instances.ofComponent(name);
          expectAgrees(roundTrip(decodedJson(json)), json);
        });
      }
    });
  }

  test('the core prints no type of the admin unit', () {
    final admin = [
      for (final schema in _list(_map(model['rest'])['schemas']).map(_map))
        if (schema['unit'] == 'admin') schema['name'] as String,
    ];
    expect(admin, isNotEmpty);
    expect([
      for (final name in admin)
        if (restRoundTrips.containsKey(name)) name,
    ], isEmpty);
  });

  final data = ModelInstances.data(_map(model['data']));
  group('data round trips', () {
    for (final object in [...data.objects.values, ...data.inputs.values]) {
      final name = object['name'] as String;
      test(name, () {
        final roundTrip = dataRoundTrips[name];
        if (roundTrip == null) fail('no printed reading of $name');
        final json = data.ofDataObject(name);
        expectAgrees(roundTrip(decodedJson(json)), json);
      });
    }
  });
}

void _answers() {
  test(
    'a collection reads its instants in UTC and its numbers as JSON gives them',
    () {
      final json = {
        'count': {'itineraries': 2, 'zones': 0},
        'created_at': '2026-03-14T10:26:53.5+01:00',
        'created_by': {'id': 'u1', 'display_name': 'Ada', 'avatar_url': null},
        'description': null,
        'etag': '"7"',
        'id': 'c1',
        'is_private': false,
        'name': 'Alps',
        'organization_id': null,
        'role': 'a-role-from-a-later-contract',
        'sources': <Object?>[],
        'updated_at': '2026-03-14T09:26:53Z',
        'unknown_key': 'ignored',
      };
      final collection = rest_schema.Collection.fromJson(decodedJson(json));
      expect(collection.created_at, DateTime.utc(2026, 3, 14, 9, 26, 53, 500));
      expect(collection.created_at.isUtc, isTrue);
      expect(collection.role, 'a-role-from-a-later-contract');
      expect(collection.description, isNull);
      expect(collection.toJson()['created_at'], '2026-03-14T09:26:53.500Z');
      expect(collection.toJson().containsKey('unknown_key'), isFalse);
    },
  );

  test('a declared instant the anchor refuses fails the decode', () {
    final json = {'token': 'mst_1', 'expires_at': '2026-03-14'};
    expect(
      () => rest_schema.Session.fromJson(json),
      throwsA(
        isA<FormatException>().having(
          (error) => error.message,
          'message',
          startsWith('expires_at:'),
        ),
      ),
    );
    expect(
      rest_schema.Session.fromJson({
        'token': 'mst_1',
        'expires_at': '2026-03-14T00:00:00Z',
      }).expires_at,
      DateTime.utc(2026, 3, 14),
    );
  });

  test(
    'an integer with a fraction fails the decode, and one written as a double reads',
    () {
      expect(
        () => rest_schema.CollectionCount.fromJson({
          'itineraries': 1.5,
          'zones': 0,
        }),
        throwsFormatException,
      );
      expect(
        rest_schema.CollectionCount.fromJson({
          'itineraries': 2.0,
          'zones': 0,
        }).itineraries,
        2,
      );
    },
  );

  test(
    'a union reads the member its discriminator names, and holds one it does not know',
    () {
      final done = rest_schema.AgentRunEvent.fromJson(
        decodedJson({'type': 'done', 'reason': 'completed'}),
      );
      expect(done, isA<rest_schema.AgentDoneEvent>());
      final later = rest_schema.AgentRunEvent.fromJson({
        'type': 'thinking',
        'text': 'hm',
      });
      expect(later, isA<rest_schema.UnknownAgentRunEvent>());
      expect(later.toJson(), {'type': 'thinking', 'text': 'hm'});
    },
  );

  test(
    'a three-state property is left out, sent as a value, or sent as null',
    () {
      expect(rest_schema.ItineraryUpdateParams(name: 'Tour').toJson(), {
        'name': 'Tour',
      });
      expect(
        (rest_schema.ItineraryUpdateParams(
          name: 'Tour',
        )..description = null).toJson(),
        {'description': null, 'name': 'Tour'},
      );
      expect(
        (rest_schema.ItineraryUpdateParams()..description = 'Seven days.')
            .toJson(),
        {'description': 'Seven days.'},
      );
      final read = rest_schema.ItineraryUpdateParams.fromJson({
        'description': null,
      });
      expect(read.toJson(), {'description': null});
      expect(read, rest_schema.ItineraryUpdateParams()..description = null);
      expect(read == rest_schema.ItineraryUpdateParams(), isFalse);
    },
  );

  test(
    'a Data API result reads a geometry as the hand-written GeoJSON type',
    () {
      final result = data_schema.DirectionsResult.fromJson(
        decodedJson({
          'routes': [
            {
              'distance': 1200,
              'geometry': {
                'type': 'LineString',
                'coordinates': [
                  [6, 45],
                  [6.5, 45.5, 1200],
                ],
              },
            },
          ],
        }),
      );
      expect(result.routes?.first.distance, 1200.0);
      final geometry = result.routes?.first.geometry;
      expect(geometry, isA<GeoJsonLineString>());
      expect((geometry as GeoJsonLineString).coordinates.last, [
        6.5,
        45.5,
        1200.0,
      ]);
    },
  );

  test('a Data API field the selection left out is null', () {
    final result = data_schema.DirectionsResult.fromJson({
      'routes': <Object?>[],
    });
    expect(result.routes, isEmpty);
    expect(
      data_schema.DirectionsResult.fromJson(<String, Object?>{}).routes,
      isNull,
    );
  });
}

Map<String, Object?> _map(Object? json) => json as Map<String, Object?>;

List<Object?> _list(Object? json) => (json as List<Object?>?) ?? const [];
