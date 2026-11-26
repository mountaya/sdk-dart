/// The barrel reaches the secret key through its conditional export, which the VM resolves to the
/// server library; this workspace's analysis sees `dart:ui` through Flutter's `sky_engine` and
/// resolves it to the stub, so the analyzer is shown the server library by name.
library;

import 'package:mountaya_client/mountaya_client.dart';
import 'package:mountaya_tool/conformance.dart';
import 'package:mountaya_tool/transport_testing.dart' show mintedToken;
import 'package:test/test.dart';

/// `transport.credentials`: the credential built from its parts through the public factory, which
/// is where a share token replaces a key, or as a `SecretCredential` where the case names one,
/// answered with the headers it and the case's language send to an operation of the case's method
/// declaring the case's facts, or with the class it is refused with.
///
/// A share token whose case asks for the visitor's cookies is built with a cookie source, which
/// `Credential.share` alone takes.
///
/// A secret key is never one of the parts: `SecretCredential` holds it alone, so a secret key beside any
/// other part is no credential these types build, which is how a typed SDK refuses it (`sdk/SPEC.md`
/// section 1), answered as the `ConfigurationError` the contract names. `read: true` declares the
/// operation a read whatever its method, as every Data API query is.
///
/// A session token written as a string is a value, whose user the client is not told; one written
/// as an object is a minted token naming the user its `userId` names. A case naming a `stream`
/// makes the stream's open in place of a request: the open carries the same projection, so the
/// facts are held to what every stream declares, and the `Accept` that asks for the stream is not
/// among what the fixture compares.
void main() {
  conformance('transport.credentials', (c) {
    final input = c.inputMap;
    final parts = (input['credential'] as Map<String, Object?>?) ?? const {};
    final declaration = CredentialDeclaration(
      actingUser: ActingUser.values.byName(
        (input['actingUser'] as String?) ?? 'none',
      ),
      acceptsShareToken: input['acceptsShareToken'] == true,
      requiresSession: input['requiresSession'] == true,
      requiresSecretKey: input['requiresSecretKey'] == true,
      takesNoCredential: input['takesNoCredential'] == true,
      pendingInvitee: false,
      isRead: input['read'] == true,
    );
    if (input['stream'] case final String stream) {
      if (!{'agent', 'collaboration'}.contains(stream)) {
        fail('no stream is called `$stream`');
      }
      if (!declaration.requiresSession ||
          declaration.actingUser != ActingUser.required) {
        fail("a stream's open declares less than every stream does");
      }
    }
    Map<String, Object?> answer;
    try {
      final secret = parts['secretKey'] as String?;
      if (secret != null && parts.length > 1) {
        // No type here holds a secret key beside another part, so none is built.
        throw ConfigurationException(
          'A secret key is sent alone, and no credential holds one beside another part.',
        );
      }
      final credential = switch ((secret, parts['cookie'])) {
        (final String key, _) => SecretCredential(key),
        (null, true) => Credential.share(
          token: parts['shareToken'] as String,
          cookies: (url) => 'visitor=7',
        ),
        _ => Credential(
          publishableKey: parts['publishableKey'] as String?,
          sessionToken: _sessionToken(parts['sessionToken']),
          shareToken: parts['shareToken'] as String?,
        ),
      };
      answer = {
        'headers': credential.headers(
          declaration,
          language: input['language'] as String?,
          method: input['method'] as String,
        ),
        'refused': null,
      };
    } on MountayaException catch (refusal) {
      answer = {'headers': null, 'refused': refusal.name};
    }
    expectAgrees(answer, c.expect);
  });
}

SessionToken? _sessionToken(Object? written) => switch (written) {
  null => null,
  final String token => SessionToken.value(token),
  final Map<String, Object?> source when source.containsKey('userId') =>
    mintedToken(source['token'] as String, userId: source['userId'] as String?),
  _ => fail('a session token is a string or a source\'s object'),
};
