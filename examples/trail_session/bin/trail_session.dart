/// Runs Trail's session server, `mise run trail:session`: it reads your publishable and secret keys
/// from the shell and answers the app's `POST /session` on `127.0.0.1:8787` until you stop it.
library;

import 'dart:io';

import 'package:mountaya_client/mountaya_client.dart';
import 'package:mountaya_trail_session/trail_session.dart';

Future<void> main() async {
  final read = readSessionKeys(Platform.environment);
  final keys = read.keys;
  if (keys == null) {
    stderr.writeln(read.refusal);
    exitCode = 64;
    return;
  }
  final Mountaya mountaya;
  try {
    // The client holds the secret key to its prefix, and a refusal names the prefix, never the
    // key.
    mountaya = Mountaya(credential: SecretCredential(keys.secretKey));
  } on ConfigurationException catch (error) {
    stderr.writeln(error.message);
    exitCode = 64;
    return;
  }
  final SessionServer server;
  try {
    server = await serveSessions(
      mountaya: mountaya,
      publishableKey: keys.publishableKey,
      onFailure: (error) => stderr.writeln(
        'A session could not be minted: '
        '${error is MountayaException ? error.name : error.runtimeType}.',
      ),
    );
  } on SocketException catch (error) {
    stderr.writeln(
      'The session server cannot listen on 127.0.0.1:$sessionServerPort: ${error.message}.',
    );
    await mountaya.close();
    exitCode = 1;
    return;
  }
  stdout.writeln(
    'Trail\'s session server answers POST $sessionPath on 127.0.0.1:$sessionServerPort: '
    'http://localhost:$sessionServerPort$sessionPath from the iOS simulator, '
    'http://10.0.2.2:$sessionServerPort$sessionPath from the Android emulator. Ctrl-C stops it.',
  );
  await ProcessSignal.sigint.watch().first;
  await server.close();
  await mountaya.close();
}
