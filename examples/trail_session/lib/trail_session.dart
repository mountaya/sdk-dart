/// Trail's session server: what the app's `MOUNTAYA_SESSION_URL` points at, minting each session
/// with your secret key on your machine, so the key never reaches the device.
library;

import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:mountaya_admin/admin_schema.dart' as admin_schema;
import 'package:mountaya_admin/mountaya_admin.dart';
import 'package:mountaya_client/mountaya_client.dart';

/// The port the session server listens on, on the loopback alone: `http://localhost:8787` from
/// the iOS simulator, and `http://10.0.2.2:8787` from the Android emulator, which reaches the
/// host's loopback there.
const int sessionServerPort = 8787;

/// The one path the server answers, with `POST`.
const String sessionPath = '/session';

/// The variable the publishable key is read from, which each session is minted for.
const String publishableKeyVariable = 'MOUNTAYA_PUBLISHABLE_KEY';

/// The variable the secret key is read from, which authenticates `postSession`.
const String secretKeyVariable = 'MOUNTAYA_SECRET_KEY';

/// The two keys the server reads from the shell.
typedef SessionKeys = ({String publishableKey, String secretKey});

/// The keys [environment] holds, or, where it lacks either, the one sentence the server refuses
/// to start with, naming each variable missing and never a key.
///
/// A value of whitespace alone is a missing one.
({SessionKeys? keys, String? refusal}) readSessionKeys(
  Map<String, String> environment,
) {
  final publishable = environment[publishableKeyVariable]?.trim() ?? '';
  final secret = environment[secretKeyVariable]?.trim() ?? '';
  final missing = [
    if (publishable.isEmpty) publishableKeyVariable,
    if (secret.isEmpty) secretKeyVariable,
  ];
  if (missing.isNotEmpty) {
    final named = missing.join(' and ');
    return (
      keys: null,
      refusal:
          '$named ${missing.length == 1 ? 'is' : 'are'} not set: export '
          '${missing.length == 1 ? 'it' : 'both'} in this shell, from your organization\'s API '
          'keys page, before you start the session server.',
    );
  }
  return (
    keys: (publishableKey: publishable, secretKey: secret),
    refusal: null,
  );
}

// trail: trail.session
/// Answers [request]: `POST /session` with the `Session` `postSession` mints through [mountaya], a
/// client over the secret key, for [publishableKey], minted without `user_id`, as the JSON object
/// the API answered under `data`; any other path with 404, and any other method with 405.
///
/// A mint that fails answers 502, its body naming no key and no token, and is told to [onFailure].
///
/// A connection the app closed before the answer was written completes it all the same, so the
/// server, which awaits no answer, is never failed by one.
Future<void> answerSession(
  HttpRequest request, {
  required Mountaya mountaya,
  required String publishableKey,
  void Function(Object error)? onFailure,
}) async {
  final response = request.response;
  try {
    if (request.uri.path != sessionPath) {
      _answer(response, HttpStatus.notFound, {
        'error': 'Trail\'s session server answers POST $sessionPath alone.',
      });
      return;
    }
    if (request.method != 'POST') {
      response.headers.set(HttpHeaders.allowHeader, 'POST');
      _answer(response, HttpStatus.methodNotAllowed, {
        'error': 'A session is minted by POST $sessionPath.',
      });
      return;
    }
    try {
      final minted = await mountaya.admin.sessions.postSession(
        body: admin_schema.SessionCreateParams(publishable_key: publishableKey),
      );
      _answer(response, HttpStatus.ok, minted.data.toJson());
    } on Object catch (error) {
      onFailure?.call(error);
      _answer(response, HttpStatus.badGateway, {
        'error': 'The session could not be minted.',
      });
    }
  } finally {
    try {
      await response.close();
    } on IOException {
      // The app hung up before the answer was written: nobody is left to answer, and the server,
      // which fires this off for each request and awaits none, answers the next.
    }
  }
}

/// A running session server: the socket it listens on and the subscription answering it.
final class SessionServer {
  SessionServer._(this._server, this._answering);

  final HttpServer _server;
  final StreamSubscription<HttpRequest> _answering;

  /// The port the server listens on, the one it was asked for or the one the system picked.
  int get port => _server.port;

  /// Stops answering, then closes the server and every connection it holds.
  Future<void> close() async {
    await _answering.cancel();
    await _server.close(force: true);
  }
}

/// Listens on [address], the IPv4 loopback unless a test names another, at [port], and answers
/// every request with [answerSession].
///
/// The server is closed by whoever started it, through [SessionServer.close].
Future<SessionServer> serveSessions({
  required Mountaya mountaya,
  required String publishableKey,
  Object? address,
  int port = sessionServerPort,
  void Function(Object error)? onFailure,
}) async {
  final server = await HttpServer.bind(
    address ?? InternetAddress.loopbackIPv4,
    port,
  );
  final answering = server.listen(
    (request) => unawaited(
      answerSession(
        request,
        mountaya: mountaya,
        publishableKey: publishableKey,
        onFailure: onFailure,
      ),
    ),
  );
  return SessionServer._(server, answering);
}

void _answer(HttpResponse response, int status, Object? body) {
  response
    ..statusCode = status
    ..headers.contentType = ContentType.json
    ..write(jsonEncode(body));
}
