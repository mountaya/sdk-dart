import 'package:mountaya_client/mountaya_client.dart';
import 'package:mountaya_tool/conformance.dart';
import 'package:mountaya_tool/transport_testing.dart';
import 'package:test/test.dart';

/// `transport.timeout.budget`: the time from sending an attempt that is never answered to the
/// `ConnectionError` it settles as, for a client with the case's budget, an operation declaring
/// the case's own and a call naming the case's, the fixture's default and margin held to the
/// client's; or `{ refused }` with the class a budget of zero or less is refused with where it is
/// given, as the client is built or as the call is made, before any request.
void main() {
  conformance('transport.timeout.budget', (c) {
    expect(c.fixture.defaults?['clientTimeoutMs'], 30000);
    expect(c.fixture.constants?['marginMs'], 5000);
    final input = c.inputMap;
    Duration? ms(String key) => switch (input[key]) {
      final num value => Duration(milliseconds: value.toInt()),
      _ => null,
    };
    final elapsed = onFakeTime<Object>((async) {
      final http = ScriptedClient(const [Never()]);
      final Mountaya client;
      try {
        client = scriptedMountaya(
          http,
          retry: noRetries,
          timeout: ms('clientTimeoutMs') ?? const Duration(seconds: 30),
        );
      } on MountayaException catch (refusal) {
        return {'refused': refusal.name};
      }
      final declaration = OperationDeclaration(
        surface: Surface.rest,
        operationId: 'readThing',
        method: 'GET',
        path: '/v1/things',
        idempotent: true,
        timeout: ms('serverBudgetMs'),
        credentials: noCredentialFacts,
      );
      final settled = follow(
        async,
        client.send(
          declaration,
          decodeData: keep,
          decodeMetadata: keep,
          options: RequestOptions(timeout: ms('callTimeoutMs')),
        ),
      );
      final error = settled.error;
      if (error is ConfigurationException) {
        expect(http.sent, isEmpty, reason: 'a refused budget sent a request');
        return {'refused': error.name};
      }
      if (error is! ConnectionException) fail('the call settled with $error');
      final sentAt = http.sent.single.at;
      final at = settled.at;
      if (at == null) fail('the call never settled');
      return millisecondsOf(at - sentAt);
    });
    expectAgrees(elapsed, c.expect);
  });
}
