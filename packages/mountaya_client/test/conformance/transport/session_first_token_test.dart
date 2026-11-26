import 'dart:async';

import 'package:mountaya_client/mountaya_client.dart';
import 'package:mountaya_tool/conformance.dart';
import 'package:mountaya_tool/transport_testing.dart';
import 'package:test/test.dart';

/// `transport.session.first-token`: a request whose session token is read per request, from a
/// source of the runner's own that moves through the case's states on fake time, or from a
/// function, answered with whether and when the request went out, under which token, or how it was
/// refused.
///
/// The call repeats nothing, so a budget the wait spends is the one attempt it ends.
void main() {
  conformance('transport.session.first-token', (c) {
    final input = c.inputMap;
    final timeout = Duration(milliseconds: (input['timeoutMs'] as num).toInt());
    final answer = onFakeTime((async) {
      final source = _ScriptedSource(
        _snapshot((input['initial'] as Map<String, Object?>?) ?? const {}),
      );
      final answers = input['answers'] as String?;
      final token = switch (input['session']) {
        'source' => SessionToken.source(source),
        'function' => SessionToken.function(() => answers),
        final other => fail('no session is called `$other`'),
      };
      final http = ScriptedClient([Answer(200, body: emptySuccess)]);
      final client = scriptedMountaya(
        http,
        credential: Credential.publishable(
          key: 'pk_test_abc',
          sessionToken: token,
        ),
        retry: noRetries,
      );
      for (final item in (input['steps'] as List<Object?>?) ?? const []) {
        final step = item as Map<String, Object?>;
        async.run((_) {
          Timer(
            Duration(milliseconds: (step['atMs'] as num).toInt()),
            () => source.move(_snapshot(step)),
          );
        });
      }
      final settled = follow(
        async,
        client.send(
          OperationDeclaration(
            surface: Surface.rest,
            operationId: 'readThing',
            method: 'GET',
            path: '/v1/things',
            idempotent: true,
            timeout: const Duration(seconds: 30),
            credentials: CredentialDeclaration(
              actingUser: ActingUser.none,
              acceptsShareToken: false,
              requiresSession: input['requiresSession'] == true,
              requiresSecretKey: false,
              takesNoCredential: false,
              pendingInvitee: false,
            ),
          ),
          decodeData: keep,
          decodeMetadata: keep,
          options: RequestOptions(timeout: timeout),
        ),
      );
      final sent = http.sent.isEmpty ? null : http.sent.single;
      final refusal = settled.error;
      if (refusal != null && refusal is! MountayaException) {
        fail('the call settled with $refusal');
      }
      return {
        'causedByMint':
            refusal is ConfigurationException && refusal.cause is _MintFailure,
        'elapsedMs': millisecondsOf(sent?.at ?? settled.at ?? Duration.zero),
        'refused': refusal is MountayaException ? refusal.name : null,
        'sent': sent != null,
        'sessionToken': sent?.header('X-Session-Token'),
      };
    });
    expectAgrees(answer, c.expect);
  });
}

SessionSnapshot _snapshot(Map<String, Object?> state) => SessionSnapshot(
  token: state['token'] as String?,
  isMinting: state['loading'] == true,
  error: state['failed'] == true ? _MintFailure() : null,
);

/// The failure of a mint the case says failed.
final class _MintFailure implements Exception {}

/// A session source of the application's own, which the runner moves from state to state.
final class _ScriptedSource implements SessionTokenSource {
  _ScriptedSource(this._snapshot);

  SessionSnapshot _snapshot;
  final StreamController<SessionSnapshot> _changes =
      StreamController<SessionSnapshot>.broadcast();

  void move(SessionSnapshot next) {
    _snapshot = next;
    _changes.add(next);
  }

  @override
  SessionSnapshot get snapshot => _snapshot;

  @override
  Stream<SessionSnapshot> subscribe() => _changes.stream;
}
