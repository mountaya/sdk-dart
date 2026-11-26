import 'package:mountaya_admin/mountaya_admin.dart';
import 'package:mountaya_client/mountaya_client.dart';
import 'package:test/test.dart';

/// A Dart backend takes the secret key through the client's barrel and a webhook delivery's
/// verification through the admin unit's, each of which a Flutter build refuses (SPEC.md
/// section 4), and reads the admin unit's operations on the client it made.
void main() {
  test('a server names the secret key and the webhook verification', () {
    expect(SecretCredential('sk_test').toString(), 'SecretCredential(sk_…)');
    expect(constructWebhookEvent, isA<Function>());
  });

  test('a server reads the admin unit on the client it made', () async {
    final server = Mountaya(credential: SecretCredential('sk_test'));
    expect(server.admin.sessions, isA<AdminSessions>());
    await server.close();
  });
}
