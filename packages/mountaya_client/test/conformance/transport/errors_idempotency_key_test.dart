import 'package:mountaya_client/mountaya_client.dart';
import 'package:mountaya_tool/conformance.dart';
import 'package:mountaya_tool/transport_testing.dart';
import 'package:test/test.dart';

/// `transport.errors.idempotency-key`: which key the error a call raises carries, every attempt
/// failing as the case says.
///
/// A drawn key is answered as `drawn`, once held to be the key every attempt sent, or, where the
/// call is refused before its first attempt leaves, the key the client drew from the runner's
/// random source for the call.
///
/// A refusal before the first attempt reads a session token per attempt: `credential` from a
/// function that answers a token of the wrong prefix, and `first-token` from a source of the
/// runner's own that reports a token on its way and never hands one.
void main() {
  conformance('transport.errors.idempotency-key', (c) {
    final input = c.inputMap;
    final failure = input['failure'] as Map<String, Object?>;
    final before = failure['before'] as String?;
    final status = (failure['status'] as num?)?.toInt();
    final given = input['idempotencyKey'] as String?;
    final answer = onFakeTime((async) {
      final http = ScriptedClient(
        const [],
        exhausted: switch ((before, status)) {
          (final String _, _) => Answer(200, body: emptySuccess),
          (null, null) => const Drop(),
          (null, final int status) => Answer(
            status,
            body: errorBody(failure['code'] as String?),
          ),
        },
      );
      final random = ScriptedRandom(keys: input['randomSource'] != false);
      final client = scriptedMountaya(
        http,
        credential: switch (before) {
          null => null,
          'credential' => Credential.publishable(
            key: 'pk_test_abc',
            sessionToken: SessionToken.function(() => 'pk_test_abc'),
          ),
          'first-token' => Credential.publishable(
            key: 'pk_test_abc',
            sessionToken: SessionToken.source(const _TokenOnItsWay()),
          ),
          final other => fail('no failure comes before an attempt as `$other`'),
        },
        retry: twoQuickRetries,
        random: random,
      );
      final declaration = OperationDeclaration(
        surface: Surface.rest,
        operationId: 'callThing',
        method: input['method'] as String,
        path: '/v1/things',
        idempotent: input['idempotent'] == true,
        timeout: const Duration(seconds: 30),
        credentials: before == null ? noCredentialFacts : _sessionFacts,
        declaresIdempotencyKey: input['declaresKey'] == true,
      );
      final error = follow(
        async,
        client.send(
          declaration,
          decodeData: keep,
          decodeMetadata: keep,
          idempotencyKey: given,
        ),
      ).error;
      if (error is! MountayaException) fail('the call settled with $error');
      final key = error.idempotencyKey;
      final String? fixed;
      if (before != null) {
        if (http.sent.isNotEmpty) {
          fail('the call was refused before its first attempt, and sent one');
        }
        fixed = given ?? random.drawnKeys.firstOrNull;
        if (random.drawnKeys.length > (given == null ? 1 : 0)) {
          fail('the call drew the keys ${random.drawnKeys}');
        }
      } else {
        final sent = {
          for (final attempt in http.sent) attempt.header('Idempotency-Key'),
        };
        if (sent.length != 1) fail('the attempts sent the keys $sent');
        fixed = sent.single;
      }
      if (key != fixed) {
        fail('the error carries $key, and the call fixed $fixed');
      }
      return {
        'class': error.name,
        'idempotencyKey': key == null || key == given ? key : 'drawn',
      };
    });
    expectAgrees(answer, c.expect);
  });
}

/// The credential facts of an operation that requires a session token, so the token is read for
/// each attempt.
const CredentialDeclaration _sessionFacts = CredentialDeclaration(
  actingUser: ActingUser.none,
  acceptsShareToken: false,
  requiresSession: true,
  requiresSecretKey: false,
  takesNoCredential: false,
  pendingInvitee: false,
);

/// A session source of the application's own that reports a token on its way and never hands one.
final class _TokenOnItsWay implements SessionTokenSource {
  const _TokenOnItsWay();

  @override
  SessionSnapshot get snapshot => const SessionSnapshot(isMinting: true);

  @override
  Stream<SessionSnapshot> subscribe() => const Stream.empty();
}
