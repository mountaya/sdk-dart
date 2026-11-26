import 'package:mountaya_client/mountaya_client.dart';
import 'package:mountaya_client/src/queries/contracts/persisted_query_refusal.dart';
import 'package:mountaya_client/src/queries/engines/persisted_query_support.dart';
import 'package:mountaya_client/src/queries/rules/persisted_query_digest.dart';
import 'package:mountaya_tool/conformance.dart';
import 'package:mountaya_tool/transport_testing.dart';
import 'package:test/test.dart';

/// `transport.data.apq-refusal`: what the errors a digest-only attempt was answered with mean, as
/// `register`, `unsupported` or null, the fixture's spellings and scopes held to the rule's own.
///
/// The answer is the client's own: a Data API operation whose first attempt sends its digest
/// alone is answered with the case's `status`, 200 where it states none, and its `errors`, and
/// what the client sends next reads the refusal: its document and no digest is `unsupported`, both
/// is `register`, and nothing, the call settled with its failure, is null. A case asking about the
/// `next-call` answers with what the first attempt of the next operation on the same client sends.
/// A case naming `registration` answers the attempt that sends the document beside its digest,
/// which the first answer asked for, with those errors under a 200, and reads what that answer
/// means the same way, off what the client sends after it.
///
/// A case whose digest was `rejected` is one whose first operation could not compute it, so it sent
/// its document alone; no document the client sends fails its digest, so that case is read off the
/// rule the client reads, a transport's own `PersistedQuerySupport`, under the 200 it states.
void main() {
  conformance('transport.data.apq-refusal', (c) {
    final constants = c.fixture.constants ?? const {};
    Set<String> words(String key) => {
      for (final word in constants[key] as List<Object?>) word as String,
    };
    expect(words('registerMessages'), PersistedQueryRefusal.register.messages);
    expect(words('registerCodes'), PersistedQueryRefusal.register.codes);
    expect(
      words('unsupportedMessages'),
      PersistedQueryRefusal.unsupported.messages,
    );
    expect(words('unsupportedCodes'), PersistedQueryRefusal.unsupported.codes);
    expect(
      {
        for (final entry in constants['unsupportedEntries'] as List<Object?>)
          '${(entry as Map<String, Object?>)['code']} ${entry['message']}',
      },
      {
        for (final (code, message) in PersistedQueryRefusal.unsupportedEntries)
          '$code $message',
      },
    );
    expect(constants['unsupportedScope'], 'transport-lifetime');
    expect(constants['rejectedDigestScope'], 'dropped-not-remembered');

    final input = c.inputMap;
    final errors = [
      for (final item in input['errors'] as List<Object?>)
        ErrorEntry(
          message: (item as Map<String, Object?>)['message'] as String,
          code: switch ((item['extensions']
              as Map<String, Object?>?)?['code']) {
            final String code => ApiErrorCode(code),
            _ => null,
          },
        ),
    ];
    final status = (input['status'] as num?)?.toInt() ?? 200;
    final ask = input['ask'] as String?;
    if (ask != null && ask != 'next-call') fail('no question is `$ask`');
    switch (input['digest']) {
      case null:
        expectAgrees(
          _answered(
            status,
            input['errors'],
            registration: input['registration'],
            nextCall: ask != null,
          ),
          c.expect,
        );
      case 'rejected':
        if (status != 200) fail('a rejected digest is answered 200 alone');
        if (input.containsKey('registration')) {
          fail('a rejected digest is never registered');
        }
        const document = 'query Directions { directions { distance } }';
        final support = PersistedQuerySupport();
        final refusal = support.read(errors, support.firstAttempt(null));
        if (ask == null) {
          expectAgrees(refusal?.name, c.expect);
        } else {
          final next = support.firstAttempt(persistedQueryDigest(document));
          expectAgrees({
            'sendsDigest': next.digest != null,
            'sendsDocument': next.sendsDocument,
          }, c.expect);
        }
      case final written:
        fail('no digest is `$written`');
    }
  });
}

/// What the client does once a digest-only attempt of a Data API operation is answered [status]
/// carrying [errors], and, where [registration] is given, once the attempt sending the document
/// beside the digest that follows is answered 200 carrying [registration]: the refusal what it
/// sends after the last of them reads as, or, where [nextCall], what the first attempt of the next
/// operation on the same client sends.
Object? _answered(
  int status,
  Object? errors, {
  required Object? registration,
  required bool nextCall,
}) => onFakeTime((async) {
  final success = Answer(
    200,
    body: jsonBody({
      'data': {
        'directions': {'routes': <Object?>[]},
      },
    }),
  );
  final http = ScriptedClient([
    Answer(status, body: jsonBody({'errors': errors})),
    if (registration != null)
      Answer(200, body: jsonBody({'errors': registration})),
  ], exhausted: success);
  final client = scriptedMountaya(
    http,
    credential: withSession,
    retry: noRetries,
  );
  Future<Object?> directions() => client.query(
    modelDataOperation('directions'),
    input: const {},
    decodeResult: keep,
  );
  follow(async, directions());
  final first = _sends(http.sent.first);
  if (first.document || !first.digest) {
    fail('the first attempt sent $first, not its digest alone');
  }
  // The attempt whose answer the case asks about: the registration where it names one.
  var asked = 0;
  if (registration != null) {
    if (http.sent.length < 2) fail('no registration followed the first');
    final second = _sends(http.sent[1]);
    if (!second.document || !second.digest) {
      fail('the registration sent $second, not its document and digest');
    }
    asked = 1;
  }
  if (nextCall) {
    final before = http.sent.length;
    follow(async, directions());
    if (http.sent.length == before) fail('the next call sent nothing');
    final next = _sends(http.sent[before]);
    return {'sendsDigest': next.digest, 'sendsDocument': next.document};
  }
  if (http.sent.length == asked + 1) return null;
  return switch (_sends(http.sent[asked + 1])) {
    (digest: false, document: true) => 'unsupported',
    (digest: true, document: true) => 'register',
    final second => fail('the attempt after the refusal sent $second'),
  };
});

/// Whether [attempt] sent a persisted query's digest, and its document.
({bool digest, bool document}) _sends(Sent attempt) {
  final body = attempt.json as Map<String, Object?>;
  final extensions = body['extensions'] as Map<String, Object?>?;
  return (
    digest: extensions?['persistedQuery'] != null,
    document: body['query'] != null,
  );
}
