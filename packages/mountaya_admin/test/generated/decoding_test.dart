import 'package:mountaya_admin/admin_schema.dart' as admin_schema;
import 'package:mountaya_admin/mountaya_admin.dart';
import 'package:mountaya_admin/src/generated/facts.dart';
import 'package:mountaya_tool/conformance.dart';
import 'package:mountaya_tool/transport_testing.dart'
    show ModelInstances, decodedJson, readContractModel;
import 'package:test/test.dart';

/// The admin unit's printed types read the JSON the contract describes and write it back
/// unchanged: one instance of every component of the unit, built from `sdk/model.json`,
/// round-trips, and every webhook event type reads as its typed event (SPEC.md section 3).
void main() {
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

  final rest = ModelInstances.openApi(_map(model['rest']));
  group('rest round trips', () {
    for (final schema in rest.schemas.values) {
      final name = schema['name'] as String;
      if (schema['role'] == 'envelope' || schema['unit'] != 'admin') continue;
      test(name, () {
        final roundTrip = restRoundTrips[name];
        if (roundTrip == null) fail('no printed reading of $name');
        final json = rest.ofComponent(name);
        expectAgrees(roundTrip(decodedJson(json)), json);
      });
    }
  });

  test('the unit prints no type of the core, which the core declares', () {
    final core = [
      for (final schema in _list(_map(model['rest'])['schemas']).map(_map))
        if (schema['unit'] == 'core') schema['name'] as String,
    ];
    expect([
      for (final name in core)
        if (restRoundTrips.containsKey(name)) name,
    ], isEmpty);
  });

  group('webhooks', () {
    for (final webhook in _list(_map(model['rest'])['webhooks']).map(_map)) {
      final type = webhook['type'] as String;
      test('$type reads as its typed event', () {
        final json = decodedJson(
          rest.webhook(type, rest.ofComponent(webhook['object'] as String)),
        );
        final event = WebhookEvent.fromJson(json);
        expect(event.runtimeType, webhookEventTypes[type]);
        expect(event.type, type);
        expectAgrees(event.toJson(), json);
      });
    }

    test(
      'a type this build does not know reads as unknown, holding the envelope',
      () {
        final json = decodedJson(
          rest.webhook('organization.renamed', {
            'object': 'organization',
            'id': 'o',
          }),
        );
        final event = WebhookEvent.fromJson(json);
        expect(event, isA<UnknownWebhookEvent>());
        expect(event.type, 'organization.renamed');
        expect(
          event.envelope.data.object,
          isA<admin_schema.UnknownWebhookEventObject>(),
        );
      },
    );

    test('an object of another kind than its type names reads as unknown', () {
      final member = _list(_map(model['rest'])['webhooks']).map(_map).first;
      final json = decodedJson(
        rest.webhook(
          member['type'] as String,
          rest.ofComponent('ZoneEventObject'),
        ),
      );
      expect(WebhookEvent.fromJson(json), isA<UnknownWebhookEvent>());
    });

    test('a body that holds no envelope throws', () {
      expect(
        () => WebhookEvent.fromJson({'id': 'only'}),
        throwsFormatException,
      );
    });
  });
}

Map<String, Object?> _map(Object? json) => json as Map<String, Object?>;

List<Object?> _list(Object? json) => (json as List<Object?>?) ?? const [];
