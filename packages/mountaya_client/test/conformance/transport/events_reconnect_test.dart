import 'dart:async';
import 'dart:convert';

import 'package:mountaya_client/mountaya_client.dart';
import 'package:mountaya_client/src/events/contracts/event_stream_rules.dart';
import 'package:mountaya_client/src/retry/rules/backoff_delay.dart';
import 'package:mountaya_tool/conformance.dart';
import 'package:mountaya_tool/transport_testing.dart';
import 'package:test/test.dart';

import 'streams.dart';

/// The user the minted session of a case that names none is minted for.
const String _standingUser = '7a4e1c98-3b52-4f60-9d81-c05e2f7a83b1';

/// `transport.events.reconnect`: the agent run's stream or an itinerary's editor stream, each open
/// doing what the case's word for it says, on fake time starting at the epoch, answered with the
/// wait before each reopen, the position each reopen sent, and whether and with what the reader
/// stopped.
///
/// An open that stays open does so with the comment the API writes every 15 seconds. The case ends
/// where the reader opens the stream once more than the case scripts, or where it stops on its own.
/// A case naming the user the reader reads the stream as is read both ways the contract gives it
/// one, and the two must answer alike: through a session source whose snapshot names it, and
/// through a value token and the editor stream's `readingAsUser`, each through its printed method.
/// One naming both, the user its token names, `tokenUserId`, and the one the reader is told,
/// `toldUserId`, is read through a session source naming the first and `readingAsUser` naming the
/// second. One that states when its token expires is read under a minted session naming the case's
/// user, or the standing user where it names none.
void main() {
  conformance('transport.events.reconnect', (c) {
    final input = c.inputMap;
    final stream = input['stream'] as String;
    _holdConstants(c, stream);
    final replies = _replies(c, stream);
    final draw = (input['random'] as num).toDouble();
    final expiresAt = input['tokenExpiresAtMs'] as num?;
    final named = input['userId'];
    final user = named is String ? named : null;
    Map<String, Object?> read(SessionToken token, {String? told}) =>
        _read(stream, replies, token, told, draw);
    if (expiresAt != null) {
      expectAgrees(
        read(
          mintedToken(
            'sess_abc',
            expiresAt: DateTime.fromMillisecondsSinceEpoch(
              expiresAt.toInt(),
              isUtc: true,
            ),
            userId: user ?? _standingUser,
          ),
        ),
        c.expect,
      );
      return;
    }
    if (input['tokenUserId'] case final String tokenUser) {
      if (user != null) fail('a case names its user one way');
      expectAgrees(
        read(
          SessionToken.source(_Named(tokenUser)),
          told: input['toldUserId'] as String,
        ),
        c.expect,
      );
      return;
    }
    if (user == null) {
      expectAgrees(read(const SessionToken.value('sess_abc')), c.expect);
      return;
    }
    final bySource = read(SessionToken.source(_Named(user)));
    final byStream = read(const SessionToken.value('sess_abc'), told: user);
    expect(
      jsonEncode(bySource),
      jsonEncode(byStream),
      reason:
          'a reader its session names the user to and one readingAsUser names it to disagree',
    );
    expectAgrees(bySource, c.expect);
  });
}

void _holdConstants(FixtureCase c, String stream) {
  final constants = c.fixture.constants ?? const {};
  expect(constants.keys, ['retryAfterJitterMs']);
  expect(constants['retryAfterJitterMs'], millisecondsOf(retryAfterJitter));
  final schedules = c.fixture.raw['schedules'] as Map<String, Object?>;
  final schedule = schedules[stream] as Map<String, Object?>;
  final rules = switch (stream) {
    'agent' => EventStreamRules.agentRun,
    'collaboration' => EventStreamRules.collaborationEditor,
    _ => fail('no stream is called `$stream`'),
  };
  expect(schedule['baseMs'], millisecondsOf(rules.baseWait));
  expect(schedule['maxMs'], millisecondsOf(rules.maxWait));
  expect(schedule['maxReopens'], rules.maxReopens);
  final unavailable = rules.maxUnavailable;
  expect(
    schedule['maxUnavailableMs'],
    unavailable == null ? null : millisecondsOf(unavailable),
  );
}

List<Reply> _replies(FixtureCase c, String stream) {
  final opens = c.fixture.raw['opens'] as Map<String, Object?>;
  final table = opens[stream] as Map<String, Object?>;
  return [
    for (final word in c.inputMap['opens'] as List<Object?>)
      _reply(table[word] as Map<String, Object?>? ?? fail('no open `$word`')),
  ];
}

Reply _reply(Map<String, Object?> open) {
  final then = open['then'] as String;
  final retryAfter = {
    if (open['retryAfterHeader'] case final String header)
      'Retry-After': header,
  };
  switch (then) {
    case 'unauthorized':
      return Answer(401, body: errorBody('UNAUTHORIZED'));
    case 'rate-limited':
      return Answer(
        429,
        headers: retryAfter,
        body: errorBody('TOO_MANY_REQUESTS'),
      );
    case 'unavailable':
      return Answer(
        503,
        headers: retryAfter,
        body: errorBody('SERVICE_UNAVAILABLE'),
      );
    case 'drops' || 'closes':
      final text = [
        for (final frame in open['frames'] as List<Object?>)
          record(frame as Map<String, Object?>),
      ].join();
      final lasts = Duration(
        milliseconds: (open['forMs'] as num? ?? 0).toInt(),
      );
      final chunks = <(Duration, List<int>)>[
        if (text.isNotEmpty) (Duration.zero, utf8.encode(text)),
        for (
          var beat = const Duration(seconds: 15);
          beat < lasts;
          beat += const Duration(seconds: 15)
        )
          (beat, heartbeat),
      ];
      return Streamed(
        200,
        chunks: chunks,
        end: then == 'drops' ? Drops(lasts) : Closes(lasts),
      );
    default:
      fail('no open ends as `$then`');
  }
}

Map<String, Object?> _read(
  String stream,
  List<Reply> replies,
  SessionToken token,
  String? told,
  double draw,
) => onFakeTime((async) {
  StreamSubscription<EventFrame<Object?>>? subscription;
  var exhausted = false;
  final http = ScriptedClient(
    replies,
    onExhausted: () {
      exhausted = true;
      unawaited(subscription?.cancel());
    },
  );
  final client = scriptedMountaya(
    http,
    credential: Credential.publishable(key: 'pk_test_abc', sessionToken: token),
    random: ScriptedRandom(draw: draw),
  );
  final Stream<EventFrame<Object?>> events;
  if (stream == 'agent') {
    events = client.agent.runs.getAgentRunEvents(run_id: 'ru');
  } else {
    final editor = client.studio.collab.getItineraryEvents(itinerary_id: 'it');
    events = told == null ? editor : editor.readingAsUser(told);
  }
  String? report;
  final ended = Completer<void>();
  subscription = events.listen(
    (_) {},
    onError: (Object error) {
      report = error is MountayaException ? error.name : '$error';
    },
    onDone: () {
      if (!ended.isCompleted) ended.complete();
    },
  );
  async.elapse(const Duration(hours: 2));
  final stopped = !exhausted;
  return {
    'reports': stopped ? report : null,
    'resumedFrom': [
      for (final attempt in http.sent.skip(1)) attempt.header('Last-Event-ID'),
    ],
    'stopped': stopped,
    'waitsMs': [
      for (var index = 1; index < http.sent.length; index++)
        millisecondsOf(
          http.sent[index].at -
              (http.lastActivity(index - 1) ??
                  fail('open ${index - 1} never ended and was opened again')),
        ),
    ],
  };
});

/// A session source whose snapshot holds a token minted for [user], with no expiry it knows.
final class _Named implements SessionTokenSource {
  _Named(String user)
    : snapshot = SessionSnapshot(token: 'sess_abc', userId: user);

  @override
  final SessionSnapshot snapshot;

  @override
  Stream<SessionSnapshot> subscribe() => const Stream.empty();
}
