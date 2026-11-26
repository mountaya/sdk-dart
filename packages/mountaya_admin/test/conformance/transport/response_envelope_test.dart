import 'dart:convert';

import 'package:mountaya_admin/admin_schema.dart' as admin_schema;
import 'package:mountaya_admin/mountaya_admin.dart';
import 'package:mountaya_client/mountaya_client.dart';
import 'package:mountaya_tool/conformance.dart';
import 'package:mountaya_tool/transport_testing.dart';
import 'package:test/test.dart';

/// `transport.response.envelope`: what a method returns from the case's 200.
///
/// On `rest` the envelope is written back from what the call returned, `data` and
/// `extensions.metadata`; on `data` the operation's own field, or the class the answer is refused
/// with.
///
/// A `rest` case naming an `operation` calls that operation's printed method, which decodes the
/// answer through its printed types, the caller's `request` built into its printed body type from
/// the JSON the case writes; the envelope is written back through the printed types' own
/// `toJson`, and each JSON Pointer of the case's `reads` is answered from it. Every operation the
/// fixture names is the admin unit's, so the runner is the unit's (SPEC.md section 9), and calls it
/// as an application does, through `client.admin` once the unit is imported.
void main() {
  conformance('transport.response.envelope', (c) {
    final input = c.inputMap;
    final answer = onFakeTime((async) {
      final http = ScriptedClient([Answer(200, body: jsonBody(input['body']))]);
      final client = scriptedMountaya(
        http,
        credential: withSession,
        retry: noRetries,
      );
      switch (input['surface']) {
        case 'rest' when input['operation'] is String:
          final operation = input['operation'] as String;
          final request = input['request'];
          final settled = follow(async, _called(client, operation, request));
          switch (settled.error) {
            case null:
              final written = settled.value;
              if (written == null) fail('the call settled with nothing');
              if (request != null &&
                  jsonEncode(http.sent.single.json) != jsonEncode(request)) {
                fail('the call sent ${http.sent.single.json}, not $request');
              }
              final pointers = switch (c.expect) {
                {'reads': final Map<String, Object?> reads} => reads.keys,
                _ => const <String>[],
              };
              return {
                'reads': {
                  for (final pointer in pointers)
                    pointer: _at(written, pointer),
                },
                'refused': null,
              };
            case final MountayaException error:
              if (http.sent.isNotEmpty) {
                fail('the call was refused and sent ${http.sent.length}');
              }
              return {'reads': null, 'refused': error.name};
            case final error:
              fail('the call raised $error');
          }
        case 'rest':
          final settled = follow(
            async,
            client.send(aRead, decodeData: keep, decodeMetadata: keep),
          );
          final response = settled.value;
          if (response == null) fail('the call raised ${settled.error}');
          return {
            'refused': null,
            'returned': {
              'data': response.data,
              if (response.metadata != null)
                'extensions': {'metadata': response.metadata},
            },
          };
        case 'data':
          final operation = input['operation'] as String;
          final settled = follow(
            async,
            client.query(
              modelDataOperation(operation),
              input: const {},
              decodeResult: keep,
            ),
          );
          return switch (settled.error) {
            null => {'refused': null, 'returned': settled.value},
            final MountayaException error => {
              'refused': error.name,
              'returned': null,
            },
            final error => fail('the call raised $error'),
          };
        default:
          fail('no surface is called `${input['surface']}`');
      }
    });
    expectAgrees(answer, c.expect);
  });
}

/// Calls [operation]'s printed method, its body built from [request] where it takes one, and
/// answers the envelope it returned, written back through the printed types.
Future<Map<String, Object?>> _called(
  Mountaya client,
  String operation,
  Object? request,
) async {
  final organizations = client.admin.organizations;
  switch (operation) {
    case 'getOrganizationAiProviderConfig':
      final response = await organizations.getOrganizationAiProviderConfig(
        organization_id: 'org',
      );
      return _envelope(response.data?.toJson(), response.metadata);
    case 'patchOrganizationAiProviderConfig':
      final response = await organizations.patchOrganizationAiProviderConfig(
        organization_id: 'org',
        body: admin_schema.AiProviderConfigUpdateParams.fromJson(request),
      );
      return _envelope(response.data.toJson(), response.metadata);
    case 'getOrganizationWebhookEvent':
      final response = await client.admin.webhooks.getOrganizationWebhookEvent(
        organization_id: 'org',
        event_id: 'event',
      );
      return _envelope(response.data.toJson(), response.metadata);
    default:
      fail('the runner calls no operation `$operation`');
  }
}

Map<String, Object?> _envelope(Object? data, Object? metadata) => {
  'data': data,
  if (metadata != null) 'extensions': {'metadata': metadata},
};

/// The value at the JSON Pointer [pointer] in [json], which must hold one.
Object? _at(Object? json, String pointer) {
  if (pointer.isEmpty) return json;
  if (!pointer.startsWith('/')) fail('`$pointer` is no JSON Pointer');
  var at = json;
  for (final escaped in pointer.substring(1).split('/')) {
    final token = escaped.replaceAll('~1', '/').replaceAll('~0', '~');
    final index = int.tryParse(token);
    at = switch (at) {
      final Map<String, Object?> map when map.containsKey(token) => map[token],
      final List<Object?> list
          when index != null && index >= 0 && index < list.length =>
        list[index],
      _ => fail('the envelope holds nothing at `$pointer`'),
    };
  }
  return at;
}
