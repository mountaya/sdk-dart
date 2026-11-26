import 'package:mountaya_client/mountaya_client.dart';
import 'package:mountaya_tool/conformance.dart';
import 'package:mountaya_tool/transport_testing.dart';
import 'package:test/test.dart';

/// `transport.errors.envelope`: what an error carries off a failed answer, read off the error the
/// client raised from the case's answer, its entries written back as the envelope wrote them.
///
/// The REST call is a read declaring what the case's `declares` says of its credentials, sent
/// under a secret key where a secret key authenticates it, and answered at the case's
/// `answeredAtMs`, the clock's own. `nextStep` is what the error's message carries after the API's
/// own words, the status, the first entry's code and its message: a message that does not begin
/// with them fails the case. Where the case names `hasCode`, each code it asks about is handed to
/// `ApiException.hasCode` as an `ApiErrorCode`, a code no surface declares among them.
void main() {
  conformance('transport.errors.envelope', (c) {
    final input = c.inputMap;
    final status = (input['status'] as num).toInt();
    final body = <String, Object?>{
      if (input.containsKey('errors')) 'errors': input['errors'],
      if (input.containsKey('extensions')) 'extensions': input['extensions'],
    };
    final declares = (input['declares'] as Map<String, Object?>?) ?? const {};
    final requiresSecretKey = declares['requiresSecretKey'] == true;
    final answeredAt = switch (input['answeredAtMs']) {
      final num milliseconds => DateTime.fromMillisecondsSinceEpoch(
        milliseconds.toInt(),
        isUtc: true,
      ),
      _ => null,
    };
    final error = onFakeTime((async) {
      final http = ScriptedClient([
        Answer(
          status,
          headers: headersOf(input),
          body: body.isEmpty ? const [] : jsonBody(body),
        ),
      ]);
      final client = scriptedMountaya(
        http,
        credential: requiresSecretKey
            ? SecretCredential('sk_test_abc')
            : withSession,
        retry: noRetries,
      );
      final Future<Object?> call = input['surface'] == 'data'
          ? client.query(
              modelDataOperation('directions'),
              input: const {},
              decodeResult: keep,
            )
          : client.send(
              OperationDeclaration(
                surface: Surface.rest,
                operationId: 'readThing',
                method: 'GET',
                path: '/v1/things',
                idempotent: true,
                timeout: const Duration(seconds: 30),
                credentials: CredentialDeclaration(
                  actingUser: ActingUser.values.byName(
                    (declares['actingUser'] as String?) ?? 'none',
                  ),
                  acceptsShareToken: false,
                  requiresSession: false,
                  requiresSecretKey: requiresSecretKey,
                  takesNoCredential: false,
                  pendingInvitee: false,
                ),
              ),
              decodeData: keep,
              decodeMetadata: keep,
            );
      final raised = follow(async, call).error;
      if (raised is! ApiException) fail('the call settled with $raised');
      return raised;
    }, startsAt: answeredAt);
    final asked = input['hasCode'] as List<Object?>?;
    expectAgrees({
      'class': error.name,
      'code': error.code,
      if (asked != null)
        'hasCode': {
          for (final code in asked.cast<String>())
            code: error.hasCode(ApiErrorCode(code)),
        },
      'errors': [for (final entry in error.errors) entryJson(entry)],
      'metadata': error.metadata,
      'nextStep': _nextStep(error),
      'rateLimit': rateLimitJson(error.rateLimit),
      'requestId': error.requestId,
      'retryAfter': error.retryAfter?.inSeconds,
      'status': error.status,
    }, c.expect);
  });
}

/// The sentence [error]'s message carries after the API's own words, or `null` where it carries
/// none.
String? _nextStep(ApiException error) {
  final words = StringBuffer('${error.status}');
  if (error.errors.firstOrNull case final first?) {
    if (first.code case final code?) words.write(' $code');
    if (first.message.isNotEmpty) words.write(': ${first.message}');
  }
  final message = error.message;
  final said = words.toString();
  if (!message.startsWith(said)) {
    fail('the message `$message` does not begin with the API\'s words `$said`');
  }
  final rest = message.substring(said.length);
  if (rest.isEmpty) return null;
  for (final separator in const ['. ', ' ']) {
    if (rest.startsWith(separator)) return rest.substring(separator.length);
  }
  fail('the message `$message` runs on past the API\'s words with `$rest`');
}

/// An entry as the envelope writes it.
Map<String, Object?> entryJson(ErrorEntry entry) => {
  if (entry.code case final code?) 'extensions': {'code': code},
  'message': entry.message,
  'path': ?entry.path,
};

/// A rate-limit state as the fixtures write it.
Map<String, Object?>? rateLimitJson(RateLimitState? state) => state == null
    ? null
    : {
        'policies': [
          for (final policy in state.policies)
            {
              'name': policy.name,
              'quota': policy.quota,
              'remaining': policy.remaining,
              'resetSeconds': policy.reset?.inSeconds,
              'windowSeconds': policy.window?.inSeconds,
            },
        ],
      };
