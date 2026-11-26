import 'package:mountaya_client/mountaya_client.dart';
import 'package:mountaya_tool/conformance.dart';
import 'package:mountaya_tool/transport_testing.dart';
import 'package:test/test.dart';

/// `transport.errors.request-id`: where the id the API names each answer by reaches the caller, off
/// the error a call raised and the reports the `onResponse` hook was told.
///
/// A `rest` case is a REST read declared idempotent, a `data` case a Data API operation, and a
/// `stream` case the open of an organization's collaboration feed, whose failure ends it.
void main() {
  conformance('transport.errors.request-id', (c) {
    final input = c.inputMap;
    final surface = input['surface'] as String;
    final answers = [
      for (final item in input['answers'] as List<Object?>)
        item as Map<String, Object?>,
    ];
    final answer = onFakeTime((async) {
      final reports = <ResponseReport>[];
      final http = ScriptedClient([
        for (final answer in answers)
          if (answer['status'] == null)
            const Drop()
          else
            Answer(
              (answer['status'] as num).toInt(),
              headers: {
                if (answer['requestId'] case final String id)
                  'X-Request-Id': id,
              },
              body: switch (answer['code']) {
                final String code when surface == 'data' => jsonBody({
                  'data': null,
                  'errors': [
                    {
                      'message': 'scripted',
                      'extensions': {'code': code},
                    },
                  ],
                }),
                final String code => errorBody(code),
                _ when surface == 'data' => jsonBody({
                  'data': {'directions': <String, Object?>{}},
                }),
                _ => emptySuccess,
              },
            ),
      ]);
      final client = scriptedMountaya(
        http,
        credential: withSession,
        retry: twoQuickRetries,
        onResponse: reports.add,
      );
      Object? error;
      switch (surface) {
        case 'rest':
          error = follow(
            async,
            client.send(aRead, decodeData: keep, decodeMetadata: keep),
          ).error;
        case 'data':
          error = follow(
            async,
            client.query(
              modelDataOperation('directions'),
              input: const {},
              decodeResult: keep,
            ),
          ).error;
        case 'stream':
          error = follow(
            async,
            client
                .events(
                  modelOperation('getOrganizationEvents'),
                  pathParameters: {'organization_id': 'org'},
                )
                .drain<void>(),
          ).error;
        default:
          fail('no surface is called `$surface`');
      }
      return {
        'error': switch (error) {
          null => null,
          final ApiException failure => {
            'class': failure.name,
            'requestId': failure.requestId,
          },
          final MountayaException failure => {
            'class': failure.name,
            'requestId': null,
          },
          _ => fail('the call settled with $error'),
        },
        'reported': [
          for (final report in reports)
            {
              'attempt': report.attempt,
              'requestId': report.requestId,
              'status': report.status,
            },
        ],
      };
    });
    expectAgrees(answer, c.expect);
  });
}
