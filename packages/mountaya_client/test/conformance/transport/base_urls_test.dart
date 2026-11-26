import 'package:mountaya_client/mountaya_client.dart';
import 'package:mountaya_tool/conformance.dart';
import 'package:mountaya_tool/transport_testing.dart';
import 'package:test/test.dart';

/// `transport.base-urls`: the origin a request on the case's surface goes to, from a client built
/// with the case's `overrides`, each moving its own surface and no other, read off the request the
/// client sent, or `{ refused }` with the class a client with no page refuses an override with no
/// scheme with as it is built.
void main() {
  conformance('transport.base-urls', (c) {
    final input = c.inputMap;
    final overrides = (input['overrides'] as Map<String, Object?>?) ?? const {};
    Uri? moved(String surface) => switch (overrides[surface]) {
      final String origin => Uri.parse(origin),
      null => null,
      final other => fail('the override for `$surface` is no URL: $other'),
    };
    for (final surface in overrides.keys) {
      if (!{'rest', 'tiles', 'data'}.contains(surface)) {
        fail('no surface is called `$surface`');
      }
    }
    final surface = Surface.values.byName(input['surface'] as String);
    final BaseUrls origins;
    try {
      origins = BaseUrls(
        rest: moved('rest'),
        tiles: moved('tiles'),
        data: moved('data'),
      );
    } on MountayaException catch (refusal) {
      expectAgrees({'refused': refusal.name}, c.expect);
      return;
    }
    final origin = onFakeTime((async) {
      final http = ScriptedClient([Answer(200, body: emptySuccess)]);
      final client = scriptedMountaya(
        http,
        credential: withSession,
        baseUrls: origins,
      );
      final declaration = OperationDeclaration(
        surface: surface,
        operationId: 'readThing',
        method: 'GET',
        path: '/v1/things',
        idempotent: true,
        timeout: const Duration(seconds: 30),
        credentials: noCredentialFacts,
      );
      follow(
        async,
        client.send(declaration, decodeData: keep, decodeMetadata: keep),
      );
      final url = http.sent.single.request.url;
      return url.replace(path: '').toString();
    });
    expectAgrees(origin, c.expect);
  });
}
