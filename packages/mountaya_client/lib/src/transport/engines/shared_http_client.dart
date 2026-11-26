import 'dart:io';

import 'package:http/http.dart' as http;
import 'package:http/io_client.dart';
import 'package:meta/meta.dart';

/// The HTTP client every `Mountaya` handed none sends through, one to an isolate: an `IOClient`
/// over `dart:io`'s `HttpClient`, made as the first such client is, which keeps a connection
/// [idleTimeout] after its last request where `dart:io` keeps one 15 seconds.
///
/// A request minutes after the one before it, a reroute among them, then finds its connection open,
/// rather than pay a new handshake on the weak signal that so often asks for it, and two clients
/// reach one origin over one connection, as `sdk-swift`'s and `sdk-kotlin`'s one session to a
/// process does (SPEC.md section 4).
///
/// Each client that sends through it holds it, and closing a client lets go of that hold alone, so
/// closing one leaves every other sending. The last hold let go closes it, the connections it keeps
/// with it, since `dart:io` keeps a process running for as long as one is kept: a command-line tool
/// ends once its last client is closed, as it ends where each client closed its own, and the next
/// client made makes another.
@internal
final class SharedHttpClient {
  SharedHttpClient._(this.inner) : client = IOClient(inner);

  /// How long a connection is kept open after its last request, for the next one.
  static const Duration idleTimeout = Duration(minutes: 2);

  /// The client held now, or `null` where no client holds one.
  static SharedHttpClient? _held;

  /// The client every request is sent through.
  final http.Client client;

  /// The `dart:io` client [client] sends through, which keeps the connections.
  final HttpClient inner;

  int _holds = 0;

  /// Holds the shared client, making it where no client holds one.
  static SharedHttpClient hold() {
    final shared = _held ??= SharedHttpClient._(
      HttpClient()..idleTimeout = idleTimeout,
    );
    shared._holds += 1;
    return shared;
  }

  /// Lets go of one hold, and closes the client where it was the last, so the next [hold] makes
  /// another.
  void release() {
    if (_holds == 0) return;
    _holds -= 1;
    if (_holds > 0) return;
    if (identical(_held, this)) _held = null;
    client.close();
  }

  @override
  String toString() => 'SharedHttpClient(holds: $_holds)';
}
