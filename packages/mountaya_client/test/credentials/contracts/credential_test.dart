import 'package:mountaya_client/mountaya_client.dart';
import 'package:mountaya_client/rest_schema.dart' as rest_schema;
import 'package:test/test.dart';

void main() {
  test('a credential prints each key and token by its prefix alone', () {
    expect(
      Credential.publishable(
        key: 'pk_test_abc',
        sessionToken: const SessionToken.value('sess_abc'),
      ).toString(),
      'PublishableCredential(pk_…, sessionToken: sess_…)',
    );
    expect(
      Credential.publishable(
        key: 'pk_test_abc',
        sessionToken: SessionToken.function(() => null),
      ).toString(),
      'PublishableCredential(pk_…, sessionToken: function)',
    );
    expect(
      Credential.share(token: 'share_abc', cookies: (_) => null).toString(),
      'ShareCredential(share_…, cookies)',
    );
  });

  test('a session token alone is refused, as no part at all is', () {
    expect(
      () => Credential(sessionToken: const SessionToken.value('sess_a')),
      throwsA(isA<ConfigurationException>()),
    );
    expect(Credential.new, throwsA(isA<ConfigurationException>()));
  });

  test('a wrong prefix names the part it belongs to, and never quotes it', () {
    expect(
      () => Credential.publishable(key: 'sk_live_secret'),
      throwsA(
        isA<ConfigurationException>().having(
          (error) => error.message,
          'message',
          allOf(contains('a secret key'), isNot(contains('secret_'))),
        ),
      ),
    );
  });

  test('credentials compare by what they hold', () {
    expect(
      Credential.publishable(key: 'pk_a'),
      Credential(publishableKey: 'pk_a'),
    );
    final expiry = DateTime.utc(2026, 5, 12);
    expect(
      SessionToken.minted(
        rest_schema.Session(token: 'sess_a', user_id: 'u', expires_at: expiry),
      ),
      SessionToken.minted(
        rest_schema.Session(token: 'sess_a', user_id: 'u', expires_at: expiry),
      ),
    );
    expect(
      SessionToken.minted(
        rest_schema.Session(token: 'sess_a', user_id: 'u', expires_at: expiry),
      ),
      isNot(
        SessionToken.minted(
          rest_schema.Session(
            token: 'sess_a',
            user_id: null,
            expires_at: expiry,
          ),
        ),
      ),
    );
  });

  test('a minted token reads the session postSession answered', () {
    final expiry = DateTime.utc(2026, 5, 12, 9, 19);
    final token = MintedSessionToken(
      rest_schema.Session(token: 'sess_a', user_id: 'u1', expires_at: expiry),
    );
    expect(token.token, 'sess_a');
    expect(token.userId, 'u1');
    expect(token.expiresAt, expiry);
    expect('$token', 'SessionToken.minted(sess_…)');
  });
}
