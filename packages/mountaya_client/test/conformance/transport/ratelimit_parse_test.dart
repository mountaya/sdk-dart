import 'package:mountaya_client/mountaya_client.dart';
import 'package:mountaya_tool/conformance.dart';
import 'package:mountaya_tool/transport_testing.dart';
import 'package:test/test.dart';

import 'errors_envelope_test.dart' show rateLimitJson;

/// `transport.ratelimit.parse`: the state the case's headers describe where the case asks for it,
/// off the `onResponse` hook for a 200, or off the error an answer of the case's status raises,
/// which the hook must have been told alike.
void main() {
  conformance('transport.ratelimit.parse', (c) {
    final input = c.inputMap;
    final ask = input['ask'] as String;
    final status = switch (ask) {
      'response' => 200,
      'error' => (input['status'] as num).toInt(),
      _ => fail('no ask is called `$ask`'),
    };
    final state = onFakeTime((async) {
      final reports = <ResponseReport>[];
      final http = ScriptedClient([
        Answer(
          status,
          headers: headersOf(input),
          body: status == 200 ? emptySuccess : errorBody('TOO_MANY_REQUESTS'),
        ),
      ]);
      final client = scriptedMountaya(
        http,
        retry: noRetries,
        onResponse: reports.add,
      );
      final settled = follow(
        async,
        client.send(aRead, decodeData: keep, decodeMetadata: keep),
      );
      final reported = reports.single.rateLimit;
      if (ask == 'response') {
        if (settled.error case final error?) fail('the call raised $error');
        return reported;
      }
      final error = settled.error;
      if (error is! ApiException) fail('the call raised $error');
      expect(
        reported,
        error.rateLimit,
        reason: 'the hook and the error disagree',
      );
      return error.rateLimit;
    });
    expectAgrees(rateLimitJson(state), c.expect);
  });
}
