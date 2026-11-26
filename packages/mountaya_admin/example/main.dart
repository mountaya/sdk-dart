/// A first call, as the package's README makes it: a server mints a session token through the
/// admin unit, on the client it made with its secret key.
library;

import 'dart:io';

import 'package:mountaya_admin/admin_schema.dart' as admin_schema;
import 'package:mountaya_admin/mountaya_admin.dart';
import 'package:mountaya_client/mountaya_client.dart';
import 'package:mountaya_client/rest_schema.dart' as rest_schema;

Future<void> main() async {
  // On your server: the secret key, which mints the session tokens your app's users hold.
  final server = Mountaya(credential: SecretCredential('sk_live_0a1b'));

  // Importing the unit hangs the `admin` group on the client.
  final minted = await server.admin.sessions.postSession(
    body: const admin_schema.SessionCreateParams(
      publishable_key: 'pk_live_2c3d',
      user_id: 'usr_7a4e',
    ),
  );
  final rest_schema.Session session = minted.data;
  stdout.writeln('${session.token.length} ${session.expires_at}');
  await server.close();
}
