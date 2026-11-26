import 'package:mountaya_client/mountaya_client.dart';
import 'package:mountaya_tool/conformance.dart';
import 'package:mountaya_tool/transport_testing.dart';

/// `transport.events.method-refusal`: a buffered call by its declaration with the case's
/// `Accept`, answered with the refusal it met and whether anything was sent.
void main() {
  conformance('transport.events.method-refusal', (c) {
    final answer = onFakeTime((async) {
      final http = ScriptedClient([Answer(200, body: emptySuccess)]);
      final settled = follow(
        async,
        scriptedMountaya(http).send(
          aRead,
          decodeData: keep,
          decodeMetadata: keep,
          headers: {'Accept': c.inputMap['accept'] as String},
        ),
      );
      final error = settled.error;
      return {
        'refused': error is MountayaException ? error.name : null,
        'sent': http.sent.isNotEmpty,
      };
    });
    expectAgrees(answer, c.expect);
  });
}
