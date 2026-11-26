import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:mountaya_client/mountaya_client.dart';
import 'package:mountaya_client/src/credentials/contracts/resolved_session.dart';
import 'package:mountaya_client/src/credentials/rules/project_credential.dart';
import 'package:test/test.dart';

/// The credential facts of an operation that takes a credential and declares nothing else.
const CredentialDeclaration _declaresNothing = CredentialDeclaration(
  actingUser: ActingUser.none,
  acceptsShareToken: false,
  requiresSession: false,
  requiresSecretKey: false,
  takesNoCredential: false,
  pendingInvitee: false,
);

/// A refusal whose message reads [matcher].
Matcher _refused(Object matcher) => throwsA(
  isA<ConfigurationException>().having(
    (error) => error.message,
    'message',
    matcher,
  ),
);

Object? _keep(Object? json) => json;

/// The edges of `transport.credentials` and `transport.browser.cookie-mode` no case reaches, as
/// `CONTRACT-GAPS.md` answers them.
void main() {
  test(
    'a share token beside a key and a session token is the whole credential',
    () {
      final credential = Credential(
        publishableKey: 'pk_test_abc',
        sessionToken: const SessionToken.value('sess_abc'),
        shareToken: 'share_abc',
      );
      expect(credential, isA<ShareCredential>());
      expect(
        credential.headers(
          const CredentialDeclaration(
            actingUser: ActingUser.none,
            acceptsShareToken: true,
            requiresSession: false,
            requiresSecretKey: false,
            takesNoCredential: false,
            pendingInvitee: false,
          ),
        ),
        {shareTokenHeader: 'share_abc', acceptLanguageHeader: '*'},
      );
    },
  );

  test('a member of white space other than a space alone is missing', () {
    for (final blank in [
      '\u{a0}',
      '\u{2003}',
      '\u{3000}',
      '\u{a0}\u{2003}',
      '\u{85}',
      '\u{2028}',
      '\t',
      '\t\n',
    ]) {
      expect(
        () => Credential.publishable(key: blank),
        _refused(
          startsWith('The publishable key is empty or whitespace alone'),
        ),
        reason: blank.codeUnits.toString(),
      );
    }
  });

  test(
    'a member that holds a C0 or a C1 control or DEL is refused, a tab included',
    () {
      for (final unit in [0x00, 0x09, 0x0a, 0x1f, 0x7f, 0x80, 0x85, 0x9f]) {
        expect(
          () =>
              Credential.publishable(key: 'pk_a${String.fromCharCode(unit)}b'),
          _refused(contains('holds a control character')),
          reason: '$unit',
        );
      }
    },
  );

  // SPEC.md section 11: a header carries printable ASCII alone on every client the transport sends
  // through, `dart:io`'s throwing on Latin-1 as it writes the request, so Latin-1 is refused too.
  test(
    'a member that holds a character past ASCII is refused, one of Latin-1 included',
    () {
      for (final member in [
        'pk_a\u{100}',
        'pk_a\u{1F600}',
        'pk_a\u{a0}',
        'pk_caf\u{e9}',
        'pk_a\u{ff}',
      ]) {
        expect(
          () => Credential.publishable(key: member),
          _refused(contains('outside ASCII')),
          reason: member.codeUnits.toString(),
        );
      }
      expect(
        () => Credential.publishable(
          key: 'pk_ !"#\$%&\'()*+,-./:;<=>?@[\\]^_`{|}~',
        ),
        returnsNormally,
      );
    },
  );

  test('a language that holds a character past ASCII is refused', () {
    for (final language in ['fr-\u{c7}', 'fr\u{100}']) {
      expect(
        () => checkLanguage(language),
        _refused(contains('outside ASCII')),
        reason: language,
      );
    }
    expect(() => checkLanguage('fr-CH, fr;q=0.9, *;q=0.5'), returnsNormally);
  });

  test(
    'a member is named missing before unreadable, and unreadable before a wrong prefix',
    () {
      expect(
        () => Credential.publishable(key: '\t'),
        _refused(contains('empty or whitespace alone')),
      );
      expect(
        () => Credential.publishable(key: '\u{3000}'),
        _refused(contains('empty or whitespace alone')),
      );
      expect(
        () => Credential.publishable(key: 'sk_\u{1}'),
        _refused(contains('holds a control character')),
      );
      expect(
        () => Credential.publishable(key: 'sk_live'),
        _refused(contains('starts with `pk_`')),
      );
    },
  );

  test('a member is read key first, then the session token beside it', () {
    expect(
      () => Credential.publishable(
        key: 'zz_test_abc',
        sessionToken: const SessionToken.value(''),
      ),
      _refused(startsWith('The publishable key starts with `pk_`')),
    );
    expect(
      () => Credential.publishable(
        key: '',
        sessionToken: const SessionToken.value('\u{1}'),
      ),
      _refused(startsWith('The publishable key')),
    );
    expect(
      () => Credential.publishable(
        key: 'pk_test_abc',
        sessionToken: const SessionToken.value('\u{1}'),
      ),
      _refused(startsWith('The session token')),
    );
  });

  group("under a share token that asks for the visitor's cookies", () {
    final credential = Credential.share(
      token: 'share_abc',
      cookies: (_) => 'visitor=7',
    );

    test('a read that declares no share token rides the cookies alone', () {
      final projection = projectCredential(
        credential,
        null,
        null,
        _declaresNothing,
        isRead: true,
      );
      expect(projection.headers, {'Accept-Language': '*'});
      expect(projection.cookies?.call(Uri.parse('https://x')), 'visitor=7');
    });

    test('a read that requires a session token rides the cookies alone, and '
        'a write that does is refused', () {
      const requiresSession = CredentialDeclaration(requiresSession: true);
      final projection = projectCredential(
        credential,
        null,
        null,
        requiresSession,
        isRead: true,
      );
      expect(projection.headers, {'Accept-Language': '*'});
      expect(projection.cookies?.call(Uri.parse('https://x')), 'visitor=7');
      expect(
        () => projectCredential(
          credential,
          null,
          null,
          requiresSession,
          isRead: false,
        ),
        throwsA(isA<ConfigurationException>()),
      );
      expect(
        () => projectCredential(
          Credential.share(token: 'share_abc'),
          null,
          null,
          requiresSession,
          isRead: true,
        ),
        throwsA(isA<ConfigurationException>()),
        reason: 'a share token that asks for no cookies has no session to ride',
      );
    });

    test('a write that declares no share token is refused', () {
      expect(
        () => projectCredential(
          credential,
          null,
          null,
          _declaresNothing,
          isRead: false,
        ),
        throwsA(isA<ConfigurationException>()),
      );
    });

    test(
      'a write that declares no share token leaves the process as no request',
      () async {
        final sent = <http.BaseRequest>[];
        final client = Mountaya(
          credential: credential,
          httpClient: MockClient((request) async {
            sent.add(request);
            return http.Response('{"data":null}', 200);
          }),
        );
        await expectLater(
          client.send(
            const OperationDeclaration(
              surface: Surface.rest,
              operationId: 'writeThing',
              method: 'POST',
              path: '/v1/things',
              credentials: _declaresNothing,
            ),
            decodeData: _keep,
            decodeMetadata: _keep,
          ),
          throwsA(isA<ConfigurationException>()),
        );
        expect(sent, isEmpty);
      },
    );
  });

  // `CONTRACT-GAPS.md`, `sdk/SPEC.md` section 1 and `sdk/README.md`: the model's sixth credential
  // fact, `pendingInvitee`, is printed with the other five and decides nothing locally.
  test('pendingInvitee changes nothing a request sends or refuses', () {
    final credential = Credential.publishable(key: 'pk_test_abc');
    for (final actingUser in ActingUser.values) {
      for (final session in [
        const ResolvedSession.knownUser('sess_abc', 'u1'),
        const ResolvedSession.knownUser('sess_abc', null),
        const ResolvedSession.unknownUser('sess_abc'),
      ]) {
        Object? projected(bool pendingInvitee) {
          try {
            return projectCredential(
              credential,
              session,
              'fr',
              CredentialDeclaration(
                actingUser: actingUser,
                acceptsShareToken: false,
                requiresSession: true,
                requiresSecretKey: false,
                takesNoCredential: false,
                pendingInvitee: pendingInvitee,
              ),
              isRead: false,
            ).headers;
          } on ConfigurationException catch (refusal) {
            return refusal.message;
          }
        }

        expect(projected(true), projected(false), reason: '$actingUser');
      }
    }
  });
}
