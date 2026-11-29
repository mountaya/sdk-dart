/// The barrel reaches the secret key through its conditional export, which the VM resolves to the
/// server library; this workspace's analysis sees `dart:ui` through Flutter's `sky_engine` and
/// resolves it to the stub, so the analyzer is shown the server library by name.
library;

import 'dart:convert';

import 'package:mountaya_client/mountaya_client.dart';
import 'package:mountaya_client/src/generated/package_version.dart';
import 'package:mountaya_tool/conformance.dart';
import 'package:mountaya_tool/transport_testing.dart';
import 'package:test/test.dart';

/// `transport.client-header`: the case's requests of one kind made on fake time, each answered with
/// the next status the case lists, answered with the values every request carried under
/// `X-Mountaya-Client`, this SDK's own written as the fixture writes it, or with the class a call
/// refused before any request is refused with.
///
/// The version a request names is `packageVersion`, printed from this package's pubspec, which the
/// release writes, held to the fixture's form before the case runs. A `rest` case calls its
/// operation by its declaration, a read sent with `GET` declared idempotent, a `tiles` case the
/// model's `getTileLayers`, a `data` case the model's `directions`, a stream case the model's
/// stream's open, and a `map` case asks the client for the headers `Mountaya.mapRequestHeaders`
/// gives a map's own request. What a call returns or raises once a request left is the server's
/// answer, which no case asks about.
void main() {
  conformance('transport.client-header', (c) {
    final constants = c.fixture.constants ?? const {};
    const language = 'dart';
    const identity = 'mountaya-$language/$packageVersion';
    expect(constants['languages'], contains(language));
    expect(
      RegExp(constants['versionPattern'] as String).hasMatch(packageVersion),
      isTrue,
      reason:
          'the package\'s version $packageVersion is not the form the API reads',
    );
    expect(
      utf8.encode(identity).length,
      lessThanOrEqualTo(constants['maxValueBytes'] as num),
    );
    // The values a request's headers carry under the header, its name read in any letter case.
    final header = (constants['header'] as String).toLowerCase();
    List<String> valuesOf(Map<String, String> headers) => [
      for (final MapEntry(:key, :value) in headers.entries)
        if (key.toLowerCase() == header)
          value == identity ? 'mountaya-{language}/{version}' : value,
    ];

    final input = c.inputMap;
    final request = input['request'] as String;
    const codes = {403: 'FORBIDDEN', 503: 'SERVICE_UNAVAILABLE'};
    final success = request == 'data'
        ? jsonBody({
            'data': {'directions': <String, Object?>{}},
          })
        : emptySuccess;
    final replies = [
      for (final status in (input['answers'] as List<Object?>?) ?? const [])
        switch ((status as num).toInt()) {
          200 => Answer(200, body: success),
          final other => Answer(
            other,
            body: errorBody(
              codes[other] ?? fail('no code is written for the status $other'),
            ),
          ),
        },
    ];
    final Credential credential = switch (input['credential'] ??
        'publishable') {
      'publishable' => withSession,
      'secret' => SecretCredential('sk_test_abc'),
      final other => fail('no credential is called `$other`'),
    };

    final answer = onFakeTime((async) {
      // An attempt the script did not foresee is answered with a 404, which nothing repeats and
      // which ends either stream, so it is listed with the rest rather than waited on.
      final http = ScriptedClient(
        replies,
        exhausted: Answer(404, body: errorBody('NOT_FOUND')),
      );
      final client = scriptedMountaya(
        http,
        credential: credential,
        retry: twoQuickRetries,
      );
      if (request == 'map') {
        final url = Uri.parse(input['url'] as String);
        return {
          'refused': null,
          'requests': [valuesOf(client.mapRequestHeaders(url) ?? const {})],
        };
      }
      final method = input['method'] as String?;
      final call = Future<Object?>.sync(
        () => switch (request) {
          'rest' => client.send(
            OperationDeclaration(
              surface: Surface.rest,
              operationId: 'callThing',
              method: method ?? fail('a `rest` case names its `method`'),
              path: '/v1/things',
              idempotent: method == 'GET',
              timeout: const Duration(seconds: 30),
              credentials: CredentialDeclaration(
                actingUser: ActingUser.none,
                acceptsShareToken: false,
                requiresSession: false,
                requiresSecretKey: flagOf(input, 'requiresSecretKey'),
                takesNoCredential: flagOf(input, 'takesNoCredential'),
                pendingInvitee: false,
              ),
            ),
            headers: headersOf(input),
            decodeData: keep,
            decodeMetadata: keep,
          ),
          'tiles' => client.send(
            modelOperation('getTileLayers'),
            decodeData: keep,
            decodeMetadata: keep,
          ),
          'data' => client.query(
            modelDataOperation('directions'),
            input: const {},
            decodeResult: keep,
          ),
          'agent' =>
            client
                .events(
                  modelOperation('getAgentRunEvents'),
                  pathParameters: const {'run_id': 'ru'},
                )
                .drain<void>(),
          'collaboration' =>
            client
                .events(
                  modelOperation('getItineraryEvents'),
                  pathParameters: const {'itinerary_id': 'it'},
                )
                .drain<void>(),
          _ => fail('no request is called `$request`'),
        },
      );
      final settled = follow(async, call);
      // A failure before any request is a refusal; one after is the server's answer.
      if (settled.error case final Object error when http.sent.isEmpty) {
        return {'refused': nameOf(error), 'requests': const <Object?>[]};
      }
      return {
        'refused': null,
        'requests': [
          for (final sent in http.sent) valuesOf(sent.request.headers),
        ],
      };
    });
    expectAgrees(answer, c.expect);
  });
}
