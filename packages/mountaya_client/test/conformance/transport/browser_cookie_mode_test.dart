/// The barrel reaches the secret key through its conditional export, which the VM resolves to the
/// server library; this workspace's analysis sees `dart:ui` through Flutter's `sky_engine` and
/// resolves it to the stub, so the analyzer is shown the server library by name.
library;

import 'package:mountaya_client/mountaya_client.dart';
import 'package:mountaya_client/src/credentials/contracts/cookie_mode.dart';
import 'package:mountaya_client/src/credentials/rules/request_cookie_mode.dart';
import 'package:mountaya_tool/conformance.dart';
import 'package:mountaya_tool/transport_testing.dart';
import 'package:test/test.dart';

/// `transport.browser.cookie-mode`: whether a request under the case's credential to an operation
/// declaring the case's facts asks for the visitor's cookies, a share token that asks for them
/// carrying a cookie source.
///
/// The request the client sends is held to agree: a `Cookie` rides it exactly where the mode
/// includes one. `read: true` declares the operation a read whatever its method, as a Data API
/// query is.
void main() {
  conformance('transport.browser.cookie-mode', (c) {
    final input = c.inputMap;
    final parts = input['credential'] as Map<String, Object?>;
    String? visitor(Uri url) => 'visitor=7';
    final sessionToken = switch (parts['sessionToken']) {
      null => null,
      final String token => SessionToken.value(token),
      final Map<String, Object?> source => mintedToken(
        source['token'] as String,
        userId: source['userId'] as String?,
      ),
      final other => fail('no session token is $other'),
    };
    final Credential credential = switch (parts) {
      {'secretKey': final String key} => SecretCredential(key),
      {'shareToken': final String token} => Credential.share(
        token: token,
        cookies: parts['cookie'] == true ? visitor : null,
      ),
      {'publishableKey': final String key} => Credential.publishable(
        key: key,
        sessionToken: sessionToken,
      ),
      _ => fail('no credential is $parts'),
    };
    final facts = CredentialDeclaration(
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
    final mode = requestCookieMode(credential, facts);
    final sentCookie = onFakeTime((async) {
      final http = ScriptedClient([Answer(200, body: emptySuccess)]);
      final client = scriptedMountaya(http, credential: credential);
      final settled = follow(
        async,
        client.send(
          OperationDeclaration(
            surface: Surface.rest,
            operationId: 'callThing',
            method: input['method'] as String,
            path: '/v1/things',
            idempotent: true,
            timeout: const Duration(seconds: 30),
            credentials: facts,
          ),
          decodeData: keep,
          decodeMetadata: keep,
        ),
      );
      if (settled.error case final error?) fail('the request failed: $error');
      return http.sent.single.header('Cookie');
    });
    expect(
      sentCookie != null,
      mode == CookieMode.include,
      reason: 'the request carried a cookie where the mode is ${mode.name}',
    );
    expectAgrees(mode.name, c.expect);
  });
}
