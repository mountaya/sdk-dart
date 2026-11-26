import 'dart:async';
import 'dart:io';

import 'package:mountaya_client/mountaya_client.dart';
import 'package:mountaya_client/src/transport/engines/shared_http_client.dart';
import 'package:test/test.dart';

const _read = OperationDeclaration(
  surface: Surface.rest,
  operationId: 'readThing',
  method: 'GET',
  path: '/v1/things/{thing_id}',
  idempotent: true,
  timeout: Duration(seconds: 30),
  credentials: CredentialDeclaration(
    actingUser: ActingUser.none,
    acceptsShareToken: false,
    requiresSession: false,
    requiresSecretKey: false,
    takesNoCredential: false,
    pendingInvitee: false,
  ),
);

Object? _keep(Object? json) => json;

/// A server on the loopback answering every request, and the connection each request came over,
/// told apart by the port the client sent it from.
final class _Origin {
  _Origin._(this.server) {
    _answering = server.listen((request) {
      connections.add(request.connectionInfo?.remotePort ?? -1);
      request.response
        ..statusCode = 200
        ..headers.contentType = ContentType.json
        ..write('{"data":{"id":"t1"}}');
      unawaited(request.response.close());
    });
  }

  static Future<_Origin> bind() async =>
      _Origin._(await HttpServer.bind(InternetAddress.loopbackIPv4, 0));

  final HttpServer server;

  /// The subscription answering the server's requests, cancelled by [close].
  late final StreamSubscription<HttpRequest> _answering;

  /// Stops answering, then closes the server and every connection it holds.
  Future<void> close() async {
    await _answering.cancel();
    await server.close(force: true);
  }

  /// The connection of each request, in the order they arrived.
  final List<int> connections = [];

  /// A client handed no HTTP client, sending to this origin.
  Mountaya client() => Mountaya(
    credential: Credential.publishable(key: 'pk_test_abc'),
    baseUrls: BaseUrls(rest: Uri.parse('http://127.0.0.1:${server.port}')),
    retry: const RetryPolicy(maxRetries: 0),
  );
}

Future<Object?> _readThing(Mountaya client) async => (await client.send(
  _read,
  decodeData: _keep,
  decodeMetadata: _keep,
  pathParameters: const {'thing_id': 't1'},
)).data;

void main() {
  test('two clients handed none reach one origin over one connection, and '
      'closing one leaves the other sending over it', () async {
    final origin = await _Origin.bind();
    final first = origin.client();
    final second = origin.client();
    try {
      expect(await _readThing(first), {'id': 't1'});
      expect(await _readThing(second), {'id': 't1'});
      await first.close();
      expect(await _readThing(second), {'id': 't1'});

      expect(origin.connections, hasLength(3), reason: 'every request arrived');
      expect(
        origin.connections.toSet(),
        hasLength(1),
        reason: 'one connection carried the requests of both clients',
      );
    } finally {
      await first.close();
      await second.close();
      await origin.close();
    }
  });

  test('the last client closed closes the connections the shared client '
      'kept, and the next client made sends over a new one', () async {
    final origin = await _Origin.bind();
    final first = origin.client();
    final second = origin.client();
    try {
      await _readThing(first);
      await _readThing(second);
      await first.close();
      // Closing a client twice lets go of its one hold alone.
      await first.close();
      expect(origin.server.connectionsInfo().total, 1);

      await second.close();
      for (
        var waits = 0;
        origin.server.connectionsInfo().total > 0 && waits < 200;
        waits += 1
      ) {
        await Future<void>.delayed(const Duration(milliseconds: 5));
      }
      expect(
        origin.server.connectionsInfo().total,
        0,
        reason: 'no connection is kept once no client sends through it',
      );

      final third = origin.client();
      expect(await _readThing(third), {'id': 't1'});
      await third.close();
      expect(origin.connections, hasLength(3));
      expect(origin.connections.toSet(), hasLength(2));
    } finally {
      await first.close();
      await second.close();
      await origin.close();
    }
  });

  test('a connection is kept two minutes after its last request, where '
      "dart:io's own client keeps one 15 seconds", () {
    final shared = SharedHttpClient.hold();
    addTearDown(shared.release);
    expect(SharedHttpClient.idleTimeout, const Duration(minutes: 2));
    expect(shared.inner.idleTimeout, SharedHttpClient.idleTimeout);
    expect(HttpClient().idleTimeout, const Duration(seconds: 15));
  });

  test('every hold is of one client until the last is let go, and the next '
      'hold makes another', () {
    final first = SharedHttpClient.hold();
    final second = SharedHttpClient.hold();
    expect(identical(first, second), isTrue);
    expect(first.toString(), 'SharedHttpClient(holds: 2)');

    first.release();
    expect(identical(SharedHttpClient.hold(), first), isTrue);
    first
      ..release()
      ..release();
    // A release past the last hold changes nothing.
    first.release();
    expect(first.toString(), 'SharedHttpClient(holds: 0)');

    final next = SharedHttpClient.hold();
    addTearDown(next.release);
    expect(identical(next, first), isFalse);
  });
}
