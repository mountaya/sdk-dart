/// What the transport runners put behind a client in place of the network and the platform: a
/// client that answers from a script on `fake_async`'s time, draws that are the fixture's own, and
/// the way a case runs to its end on that time.
///
/// Everything here is written against the published barrel and `package:http`, so a consumer's
/// test can do the same.
library;

import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:clock/clock.dart';
import 'package:fake_async/fake_async.dart';
import 'package:http/http.dart' as http;
import 'package:mountaya_client/mountaya_client.dart';
import 'package:mountaya_client/rest_schema.dart' as rest_schema;

/// How the scripted client answers one attempt.
sealed class Reply {
  const Reply();
}

/// An answer that arrives [after] the attempt was sent, its body whole.
final class Answer extends Reply {
  /// An answer of [status].
  const Answer(
    this.status, {
    this.headers = const {},
    this.body = const [],
    this.after = Duration.zero,
  });

  /// The answer's status.
  final int status;

  /// The answer's headers.
  final Map<String, String> headers;

  /// The answer's body.
  final List<int> body;

  /// How long after the attempt the answer arrives.
  final Duration after;
}

/// A request that never arrived, the connection dropping [after] it was sent.
final class Drop extends Reply {
  /// A request whose connection drops [after] it was sent.
  const Drop({this.after = Duration.zero});

  /// How long after the attempt the connection drops.
  final Duration after;
}

/// An attempt nothing ever answers.
final class Never extends Reply {
  /// An attempt left unanswered for good.
  const Never();
}

/// An answer whose body arrives a chunk at a time, each at its offset from the answer, and then
/// ends as [end] says.
final class Streamed extends Reply {
  /// A streamed answer of [status].
  const Streamed(
    this.status, {
    this.chunks = const [],
    this.end = const StaysOpen(),
    this.headers = const {},
    this.after = Duration.zero,
  });

  /// The answer's status.
  final int status;

  /// Each chunk, at its offset from the answer.
  final List<(Duration, List<int>)> chunks;

  /// How the body ends.
  final BodyEnd end;

  /// The answer's headers.
  final Map<String, String> headers;

  /// How long after the attempt the answer arrives.
  final Duration after;
}

/// How a streamed body ends once its chunks are read.
sealed class BodyEnd {
  const BodyEnd();
}

/// A body the far side closes [at], from the answer.
final class Closes extends BodyEnd {
  /// A body the far side closes [at] its offset from the answer.
  const Closes([this.at = Duration.zero]);

  /// When it closes.
  final Duration at;
}

/// A body that breaks off [at], from the answer.
final class Drops extends BodyEnd {
  /// A body that breaks off [at] its offset from the answer.
  const Drops([this.at = Duration.zero]);

  /// When it drops.
  final Duration at;
}

/// A body that delivers nothing more and never ends.
final class StaysOpen extends BodyEnd {
  /// A body left open with nothing more to deliver.
  const StaysOpen();
}

/// One attempt as it left the client, [at] its offset from the client's start.
final class Sent {
  /// An attempt that left as [request], carrying [body], [at] its offset from the client's start.
  Sent(this.request, this.body, this.at);

  /// The request as it left the client, its method, address and headers.
  final http.BaseRequest request;

  /// The request's body.
  final List<int> body;

  /// When it was sent.
  final Duration at;

  /// The header [name], read without regard to case.
  String? header(String name) => request.headers[name];

  /// The body read as JSON.
  Object? get json => jsonDecode(utf8.decode(body));
}

/// A client that answers each attempt with the next reply of its script, and records what each
/// attempt sent and when.
final class ScriptedClient extends http.BaseClient {
  /// A client answering with [replies], then with [exhausted], calling [onExhausted] each time the
  /// script runs out.
  ScriptedClient(
    List<Reply> replies, {
    this.exhausted = const Never(),
    this.onExhausted,
  }) : _replies = [...replies],
       _start = clock.now();

  final List<Reply> _replies;
  final DateTime _start;

  /// What answers once the script has run out.
  final Reply exhausted;

  /// Called each time the script runs out.
  void Function()? onExhausted;

  /// Every attempt, in order.
  final List<Sent> sent = [];

  final Map<int, Duration> _activity = {};

  Duration get _now => clock.now().difference(_start);

  /// When attempt [attempt] last delivered anything or ended.
  Duration? lastActivity(int attempt) => _activity[attempt];

  void _record(int attempt) => _activity[attempt] = _now;

  @override
  Future<http.StreamedResponse> send(http.BaseRequest request) async {
    final attempt = sent.length;
    final body = await request.finalize().toBytes();
    sent.add(Sent(request, body, _now));
    final Reply reply;
    if (_replies.isNotEmpty) {
      reply = _replies.removeAt(0);
    } else {
      onExhausted?.call();
      reply = exhausted;
    }
    final abort = request is http.Abortable ? request.abortTrigger : null;
    switch (reply) {
      case Answer(:final status, :final headers, :final body, :final after):
        await Future<void>.delayed(after);
        _record(attempt);
        return http.StreamedResponse(
          Stream.value(body),
          status,
          headers: _lower(headers),
          request: request,
        );
      case Drop(:final after):
        await Future<void>.delayed(after);
        _record(attempt);
        throw http.ClientException('the scripted connection dropped');
      case Never():
        final never = Completer<http.StreamedResponse>();
        abort?.whenComplete(() {
          _record(attempt);
          never.completeError(http.RequestAbortedException(request.url));
        }).ignore();
        return never.future;
      case Streamed(
        :final status,
        :final chunks,
        :final end,
        :final headers,
        :final after,
      ):
        await Future<void>.delayed(after);
        _record(attempt);
        return http.StreamedResponse(
          _body(chunks, end, attempt),
          status,
          headers: _lower(headers),
          request: request,
        );
    }
  }

  Stream<List<int>> _body(
    List<(Duration, List<int>)> chunks,
    BodyEnd end,
    int attempt,
  ) {
    final timers = <Timer>[];
    final controller = StreamController<List<int>>(
      onCancel: () {
        for (final timer in timers) {
          timer.cancel();
        }
        _record(attempt);
      },
    );
    for (final (at, bytes) in chunks) {
      timers.add(
        Timer(at, () {
          _record(attempt);
          controller.add(bytes);
        }),
      );
    }
    switch (end) {
      case Closes(:final at):
        timers.add(
          Timer(at, () {
            _record(attempt);
            controller.close().ignore();
          }),
        );
      case Drops(:final at):
        timers.add(
          Timer(at, () {
            _record(attempt);
            controller
              ..addError(http.ClientException('the scripted body broke off'))
              ..close().ignore();
          }),
        );
      case StaysOpen():
        break;
    }
    return controller.stream;
  }

  static Map<String, String> _lower(Map<String, String> headers) => {
    for (final MapEntry(:key, :value) in headers.entries)
      key.toLowerCase(): value,
  };
}

/// A random source that draws the fixture's own number before every wait, and keys that are
/// distinct version 4 UUIDs, from a source that may be missing.
final class ScriptedRandom implements RandomSource {
  /// A source drawing [draw], with keys where [keys].
  ScriptedRandom({this.draw = 0, this.keys = true});

  /// What every draw is.
  final double draw;

  /// Whether the runtime offers a cryptographic source.
  final bool keys;

  /// Every key drawn, in order.
  final List<String> drawnKeys = [];

  @override
  double unitDraw() => draw;

  @override
  String? cryptographicUuid() {
    if (!keys) return null;
    final tail = (drawnKeys.length + 1).toRadixString(16).padLeft(12, '0');
    final key = '7f3a0c1e-5b2d-4a6f-8e91-$tail';
    drawnKeys.add(key);
    return key;
  }
}

/// A publishable key alone.
final Credential publishable = Credential.publishable(key: 'pk_test_abc');

/// A publishable key and a session token, which every stream's open and every Data API call takes.
final Credential withSession = Credential.publishable(
  key: 'pk_test_abc',
  sessionToken: const SessionToken.value('sess_abc'),
);

/// A session as `postSession` answers it: [token], minted for [userId], expiring at [expiresAt], or
/// at a moment no test reaches where it names none.
rest_schema.Session mintedSession(
  String token, {
  String? userId,
  DateTime? expiresAt,
}) => rest_schema.Session(
  token: token,
  user_id: userId,
  expires_at: expiresAt ?? DateTime.utc(2100),
);

/// The session token [mintedSession] answers, whose user the client is told.
SessionToken mintedToken(String token, {String? userId, DateTime? expiresAt}) =>
    SessionToken.minted(
      mintedSession(token, userId: userId, expiresAt: expiresAt),
    );

/// A policy that repeats nothing, so a runner reads the error the first answer raises.
const RetryPolicy noRetries = RetryPolicy(
  maxRetries: 0,
  baseDelay: Duration.zero,
  maxDelay: Duration.zero,
);

/// The fixtures' policy: two attempts after the first, and no wait of its own.
const RetryPolicy twoQuickRetries = RetryPolicy(
  maxRetries: 2,
  baseDelay: Duration.zero,
  maxDelay: Duration.zero,
);

/// A client sending through [http], on the zone's clock, drawing what [random] draws.
Mountaya scriptedMountaya(
  http.Client http, {
  Credential? credential,
  String? language,
  BaseUrls? baseUrls,
  RetryPolicy retry = RetryPolicy.standard,
  Duration? waitBudget,
  Duration timeout = const Duration(seconds: 30),
  RandomSource? random,
  void Function(ResponseReport report)? onResponse,
}) => Mountaya(
  credential: credential ?? publishable,
  language: language,
  baseUrls: baseUrls,
  retry: waitBudget == null
      ? retry
      : RetryPolicy(
          maxRetries: retry.maxRetries,
          baseDelay: retry.baseDelay,
          maxDelay: retry.maxDelay,
          waitBudget: waitBudget,
        ),
  timeout: timeout,
  httpClient: http,
  random: random ?? ScriptedRandom(),
  onResponse: onResponse,
);

/// A failure envelope with one entry coded [code], or none where it is `null`.
List<int> errorBody(String? code, {String message = 'scripted'}) => utf8.encode(
  code == null
      ? '{"errors":[]}'
      : jsonEncode({
          'errors': [
            {
              'message': message,
              'extensions': {'code': code},
            },
          ],
        }),
);

/// An envelope whose `data` is null.
final List<int> emptySuccess = utf8.encode('{"data":null}');

/// A value as the bytes of a JSON body.
List<int> jsonBody(Object? value) => utf8.encode(jsonEncode(value));

/// A REST read that takes a publishable key and declares nothing else.
const OperationDeclaration aRead = OperationDeclaration(
  surface: Surface.rest,
  operationId: 'readThing',
  method: 'GET',
  path: '/v1/things',
  idempotent: true,
  timeout: Duration(seconds: 30),
  credentials: noCredentialFacts,
);

/// The credential facts of an operation that declares nothing of them.
const CredentialDeclaration noCredentialFacts = CredentialDeclaration(
  actingUser: ActingUser.none,
  acceptsShareToken: false,
  requiresSession: false,
  requiresSecretKey: false,
  takesNoCredential: false,
  pendingInvitee: false,
);

/// A decoder that keeps the JSON as it is.
Object? keep(Object? json) => json;

/// The contract's name of what a call settled with: the class of the ladder, or `aborted` for
/// [reason], the caller's own.
String nameOf(Object error, {Object? reason}) {
  if (reason != null && identical(error, reason)) return 'aborted';
  if (error is MountayaException) return error.name;
  return error.runtimeType.toString();
}

/// How a future settled on fake time: its value or its error, and the elapsed time it settled at.
final class Settled<T> {
  Settled._();

  /// Whether the future settled, with a value or an error.
  bool done = false;

  /// The value the future completed with, or `null` where it failed or has not settled.
  T? value;

  /// The error the future failed with, or `null` where it completed or has not settled.
  Object? error;

  /// The fake time elapsed when the future settled, or `null` where it has not.
  Duration? at;
}

/// Runs [body] on fake time starting at [startsAt], the epoch where it is `null`, and returns what
/// it returns.
T onFakeTime<T>(T Function(FakeAsync async) body, {DateTime? startsAt}) {
  final results = <T>[];
  fakeAsync(
    (async) {
      results.add(body(async));
    },
    initialTime:
        startsAt ?? DateTime.fromMillisecondsSinceEpoch(0, isUtc: true),
  );
  return results.single;
}

/// Follows [future] on [async]'s time for at most [within], and returns how it settled.
Settled<T> follow<T>(
  FakeAsync async,
  Future<T> future, {
  Duration within = const Duration(hours: 1),
}) {
  final started = clock.now();
  final settled = Settled<T>._();
  unawaited(
    future.then(
      (value) {
        settled
          ..done = true
          ..value = value
          ..at = clock.now().difference(started);
      },
      onError: (Object error) {
        settled
          ..done = true
          ..error = error
          ..at = clock.now().difference(started);
      },
    ),
  );
  async
    ..flushMicrotasks()
    ..elapse(within);
  return settled;
}

/// A duration as a fixture's number of milliseconds.
num millisecondsOf(Duration duration) => duration.inMicroseconds / 1000;

/// The headers a case writes under [key], each a string.
Map<String, String> headersOf(
  Map<String, Object?> input, [
  String key = 'headers',
]) {
  final written = input[key];
  if (written == null) return const {};
  return {
    for (final MapEntry(:key, :value)
        in (written as Map<String, Object?>).entries)
      key: value as String,
  };
}

/// Whether the case's [key] is true, false where it is absent.
bool flagOf(Map<String, Object?> input, String key) => input[key] == true;

/// The bytes a body of chunks makes, each chunk a string or a list of byte values.
Uint8List bytesOf(Object? chunk) => switch (chunk) {
  final String text => utf8.encode(text),
  final List<Object?> values => Uint8List.fromList([
    for (final value in values) (value as num).toInt(),
  ]),
  _ => throw ArgumentError.value(chunk, 'chunk', 'no chunk'),
};
