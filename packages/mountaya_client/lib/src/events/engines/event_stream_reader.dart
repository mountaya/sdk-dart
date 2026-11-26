import 'dart:async';
import 'dart:collection';

import 'package:clock/clock.dart';
import 'package:http/http.dart' as http;
import 'package:meta/meta.dart';

import '../../abort/contracts/abort_signal.dart';
import '../../credentials/contracts/credential.dart';
import '../../credentials/contracts/session_token.dart';
import '../../errors/contracts/mountaya_exception.dart';
import '../../retry/rules/wait_before_retry.dart';
import '../../transport/contracts/prepared_call.dart';
import '../../transport/contracts/transport_answer.dart';
import '../../transport/engines/transport.dart';
import '../contracts/event_frame.dart';
import '../contracts/event_stream_rules.dart';
import '../contracts/framed.dart';
import '../contracts/reconnect_count.dart';
import '../contracts/stream_reading.dart';
import '../rules/next_reconnect.dart';
import '../rules/open_failure_ends.dart';
import 'event_framer.dart';

/// The reader of one operation's event stream through the transport, by `sdk/SPEC.md` section 12:
/// when it is over, when it is opened again, after how long, and from which record.
///
/// Each [open] is one reading: a single-subscription stream built on a `StreamController`, never an
/// `async*` generator, whose `onCancel` aborts the request in flight and whose `onPause` and
/// `onResume` pause and resume the response body and the clock that times the stream's silence. A
/// record is handed on only while the subscription is not paused, and the body is read only once
/// every record before it was handed on, so the time a listener's handler holds a record is its
/// own.
///
/// The call's `AbortSignal` withdraws the reading as a cancelled subscription does, the open in
/// flight, the wait before a reopen and the body being read alike, and ends the stream with the
/// signal's reason, never wrapped and never a class of the ladder; a signal already aborted as the
/// stream is listened to ends it before any open is made. However the reading ends, it lets the
/// signal go.
@internal
final class EventStreamReader<E> {
  /// A reader of the stream [prepare] fixes, read by [reading].
  EventStreamReader({
    required this.transport,
    required this.prepare,
    required this.reading,
    this.member,
    this.observer,
  });

  /// The transport every open is sent through.
  final Transport transport;

  /// Fixes what every open sends, or refuses the stream with `ConfigurationException`; read once,
  /// as the stream is listened to, so a refusal arrives through the stream.
  final PreparedCall Function() prepare;

  /// How the stream's records are read.
  final StreamReading<E> reading;

  /// The user the caller says it reads the stream as, or `null` where it says none.
  final String? member;

  /// Called with how each open ended: the failure it failed with, or `null` for a close and a
  /// `reconnect`, whether the reader reopens after it or stops.
  ///
  /// Nothing it does changes the stream.
  final void Function(MountayaException? failure)? observer;

  /// Returns one reading of the stream, which opens it as it is listened to.
  Stream<EventFrame<E>> open() {
    final controller = StreamController<EventFrame<E>>(sync: true);
    final reading = _Reading<E>(this, controller);
    controller
      ..onListen = reading.start
      ..onPause = reading.pump
      ..onResume = reading.pump
      ..onCancel = reading.cancel;
    return controller.stream;
  }
}

/// How one open's reading of the body ended.
sealed class _Ended {
  const _Ended();
}

/// The run's `done`: nothing more is read.
final class _Done extends _Ended {
  const _Done();
}

/// A `reconnect`, a close at or after the token's expiry, or an open that made progress: the
/// stream is opened again at once.
final class _Reconnect extends _Ended {
  const _Reconnect();
}

/// A close without progress, where [failure] is `null`, or a drop carrying its failure.
final class _Closed extends _Ended {
  const _Closed(this.failure);
  final MountayaException? failure;
}

/// How one open ended before its body was read.
sealed class _Opened {
  const _Opened();
}

final class _Answered extends _Opened {
  const _Answered(this.response);
  final http.StreamedResponse response;
}

final class _Refused extends _Opened {
  const _Refused(this.answer);
  final TransportAnswer answer;
}

final class _RefusedLocally extends _Opened {
  const _RefusedLocally(this.error);
  final MountayaException error;
}

final class _Dropped extends _Opened {
  const _Dropped(this.cause, this.stack);
  final Object? cause;
  final StackTrace? stack;
}

final class _Cancelled extends _Opened {
  const _Cancelled();
}

/// The reason an open is aborted with once its budget is spent.
final class _BudgetSpent implements Exception {
  const _BudgetSpent();
}

/// One reading's state: the position it resumes from, the count of its opens since the last that
/// made progress, the wait the last open left, and the body it is reading.
final class _Reading<E> {
  _Reading(this._reader, this._controller);

  final EventStreamReader<E> _reader;
  final StreamController<EventFrame<E>> _controller;
  final AbortSignal _cancelled = AbortSignal();

  /// Called once the reading is done with the call's signal, to remove what it registered there.
  void Function() _removeSignal = () {};

  String? _position;
  ReconnectCount _count = const ReconnectCount();
  Duration? _nextWait;
  int _opens = 0;

  /// The body of the open being read.
  StreamSubscription<List<int>>? _body;
  bool _bodyPaused = false;
  Timer? _stall;
  final Queue<Framed> _pending = Queue();
  EventFramer _framer = EventFramer();
  Completer<_Ended>? _bodyEnded;
  _Ended? _ended;
  bool _bodyClosed = false;
  MountayaException? _bodyFailure;
  int _frames = 0;
  final Set<String?> _leadingSnapshots = {};
  bool _pastLeadingSnapshots = false;
  String? _ownMember;
  DateTime? _tokenExpiry;

  EventStreamRules get _rules => _reader.reading.rules;

  Transport get _transport => _reader.transport;

  bool get _isCancelled => _cancelled.isAborted;

  void start() => unawaited(_run());

  void cancel() {
    if (_isCancelled) return;
    _letSignalGo();
    _cancelled.abort();
    _stall?.cancel();
    _pending.clear();
    unawaited(_body?.cancel());
    _settleBody(const _Done());
  }

  /// Withdraws the reading as a cancelled subscription does, [signal] having aborted, and ends the
  /// stream with the signal's reason, as an aborted walk ends.
  void _abort(AbortSignal signal) {
    if (_isCancelled) return;
    cancel();
    _controller
      ..addError(signal.reason ?? StateError('aborted'))
      ..close().ignore();
  }

  void _letSignalGo() {
    final remove = _removeSignal;
    _removeSignal = () {};
    remove();
  }

  Future<void> _run() async {
    final PreparedCall call;
    try {
      call = _reader.prepare();
    } on MountayaException catch (refusal) {
      _reader.observer?.call(refusal);
      _fail(refusal);
      return;
    }
    if (call.signal case final signal?) {
      // Run at once where the signal has already aborted, so no open is made.
      _removeSignal = onAbort(signal, () => _abort(signal));
    }
    try {
      await _follow(call);
    } finally {
      _letSignalGo();
    }
  }

  /// Opens the stream [call] fixes, and again for as long as the rules say, until the reading ends.
  Future<void> _follow(PreparedCall call) async {
    while (!_isCancelled) {
      if (_nextWait case final wait?) {
        _nextWait = null;
        try {
          await waitBeforeRetry(wait, _cancelled);
        } on Object {
          return;
        }
      }
      if (_isCancelled) return;
      final attempt = _opens;
      _opens += 1;
      final opened = await _open(call);
      if (_isCancelled) {
        // The answer that came back after the reading was cancelled is let go before the loop
        // ends, so its connection is released while the reading still stands.
        if (opened case _Answered(:final response)) {
          await response.stream.listen(null).cancel();
        }
        return;
      }
      switch (opened) {
        case _Cancelled():
          return;
        case _RefusedLocally(:final error):
          _reader.observer?.call(error);
          _fail(error);
          return;
        case _Dropped(:final cause, :final stack):
          final failure = ConnectionException(
            cause: cause,
            causeStackTrace: stack,
          );
          if (!_failed(failure)) return;
        case _Refused(:final answer):
          _transport.report(answer, call, attempt);
          final error = _transport.failure(answer, call);
          _reader.observer?.call(error);
          if (openFailureEnds(error, _rules)) {
            _fail(error);
            return;
          }
          if (!_failed(error, observed: true)) return;
        case _Answered(:final response):
          _transport.report(
            TransportAnswer(
              response.statusCode,
              lowercaseHeaders(response.headers),
              const [],
            ),
            call,
            attempt,
          );
          final ended = await _read(response);
          if (_isCancelled) return;
          switch (ended) {
            case _Done():
              _finish();
              return;
            case _Reconnect():
              _count = const ReconnectCount();
              _nextWait = null;
            case _Closed(:final failure):
              _reader.observer?.call(failure);
              if (!_failed(failure, observed: true)) return;
          }
      }
    }
  }

  /// Opens the stream within one attempt's budget, resuming from the position.
  Future<_Opened> _open(PreparedCall call) async {
    final attempt = AbortSignal();
    final budget = Timer(
      call.attemptBudget,
      () => abortHandingOn(attempt, const _BudgetSpent()),
    );
    final removeCancel = onAbort(_cancelled, () => attempt.abort());
    try {
      final request = await _transport.request(
        call,
        attempt,
        position: _position,
      );
      final response = await raceAbort(
        _transport.httpClient.send(request),
        attempt,
      );
      if (response.statusCode < 200 || response.statusCode > 299) {
        final chunks = await readBody(response.stream, attempt);
        return _Refused(
          TransportAnswer(
            response.statusCode,
            lowercaseHeaders(response.headers),
            chunks,
          ),
        );
      }
      return _Answered(response);
    } on MountayaException catch (refusal) {
      return _RefusedLocally(refusal);
    } on Object catch (error, stack) {
      if (_isCancelled) return const _Cancelled();
      if (error is _BudgetSpent) return const _Dropped(null, null);
      if (error is Error) rethrow;
      return _Dropped(error, stack);
    } finally {
      budget.cancel();
      removeCancel();
    }
  }

  /// Reads one open's body to its end, handing on each record, the silence window around every
  /// read.
  Future<_Ended> _read(http.StreamedResponse response) {
    _framer = EventFramer();
    _frames = 0;
    _leadingSnapshots.clear();
    _pastLeadingSnapshots = false;
    _ownMember = _user() ?? _reader.member;
    _tokenExpiry = _expiry();
    _ended = null;
    _bodyClosed = false;
    _bodyFailure = null;
    _bodyPaused = false;
    _pending.clear();
    final ended = Completer<_Ended>();
    _bodyEnded = ended;
    _body = response.stream.listen(
      (bytes) {
        _stall?.cancel();
        _pending.addAll(_framer.feed(bytes));
        pump();
      },
      onError: (Object error, StackTrace stack) {
        _stall?.cancel();
        _bodyClosed = true;
        _bodyFailure = ConnectionException(
          cause: error,
          causeStackTrace: stack,
        );
        pump();
      },
      onDone: () {
        _stall?.cancel();
        _bodyClosed = true;
        pump();
      },
      cancelOnError: true,
    );
    pump();
    return ended.future;
  }

  /// Hands on the records waiting, one at a time and only while the subscription is not paused,
  /// then reads on from the body, or settles the open where its body ended.
  void pump() {
    if (_isCancelled || _bodyEnded == null) return;
    while (_pending.isNotEmpty && _ended == null && !_controller.isPaused) {
      _handle(_pending.removeFirst());
      if (_isCancelled) return;
    }
    if (_ended case final ended?) {
      _settleBody(ended);
      return;
    }
    if (_pending.isNotEmpty || _controller.isPaused) {
      _stall?.cancel();
      if (!_bodyPaused && !_bodyClosed) {
        _body?.pause();
        _bodyPaused = true;
      }
      return;
    }
    if (_bodyClosed) {
      _settleBody(_closedOrDropped(_bodyFailure));
      return;
    }
    if (_bodyPaused) {
      _bodyPaused = false;
      _body?.resume();
    }
    _stall?.cancel();
    _stall = Timer(stallWindow, () {
      unawaited(_body?.cancel());
      _settleBody(_closedOrDropped(ConnectionException()));
    });
  }

  void _handle(Framed framed) {
    switch (framed) {
      case FramedPosition(:final id):
        _position = id;
      case FramedRecord():
        final read = _reader.reading.read(framed);
        if (read == null) {
          _frames += 1;
          return;
        }
        final (value, role) = read;
        if (role.isReconnect) {
          _reader.observer?.call(null);
          _ended = const _Reconnect();
          return;
        }
        // The reader's own member's arrival, sent as its first stream opens, is no progress
        // wherever it comes, and is handed on all the same.
        if (!_isOwnArrival(framed)) {
          if (role.isOpeningSnapshot &&
              !_pastLeadingSnapshots &&
              !_leadingSnapshots.contains(framed.event)) {
            _leadingSnapshots.add(framed.event);
          } else {
            _pastLeadingSnapshots = true;
            _frames += 1;
          }
        }
        if (role.movesPosition && framed.id != null) _position = framed.id;
        _controller.add(EventFrame(event: value, id: framed.id));
        if (role.endsStream) _ended = const _Done();
    }
  }

  bool _isOwnArrival(FramedRecord record) {
    final own = _ownMember;
    if (_rules.ownArrivalIsProgress || own == null) return false;
    return _reader.reading.arrivingMember?.call(record) == own;
  }

  /// Reads the end of an open stream: a close at or after its token's expiry, or one that made
  /// progress, is followed at once; anything else is an open without progress.
  _Ended _closedOrDropped(MountayaException? failure) {
    final expiry = _tokenExpiry;
    if (failure == null && expiry != null && !clock.now().isBefore(expiry)) {
      // The last record before a close can be lost on its way, so a close at or after the token's
      // expiry is read as the `reconnect` the API writes when a credential ends.
      _reader.observer?.call(null);
      return const _Reconnect();
    }
    if (_frames > _rules.framesBeforeProgress) {
      _reader.observer?.call(failure);
      return const _Reconnect();
    }
    return _Closed(failure);
  }

  void _settleBody(_Ended ended) {
    _stall?.cancel();
    _stall = null;
    final body = _body;
    _body = null;
    if (body != null && !_bodyClosed) unawaited(body.cancel());
    _pending.clear();
    final settled = _bodyEnded;
    _bodyEnded = null;
    if (settled != null && !settled.isCompleted) settled.complete(ended);
  }

  /// Reads an open without progress: it waits on the schedule, or the wait its answer names, before
  /// the next, or stops where the schedule says, raising the failure the open failed with, or
  /// ending where it closed.
  ///
  /// Returns whether the reader goes on.
  bool _failed(MountayaException? failure, {bool observed = false}) {
    if (!observed) _reader.observer?.call(failure);
    final (count, wait) = nextReconnect(
      failure: failure,
      count: _count,
      now: clock.now(),
      rules: _rules,
      draw: _transport.random.unitDraw(),
    );
    _count = count;
    if (wait == null) {
      if (failure != null) {
        _fail(failure);
      } else {
        _finish();
      }
      return false;
    }
    _nextWait = wait;
    return true;
  }

  void _fail(MountayaException error) {
    if (_isCancelled) return;
    // The signal is let go before the stream ends, so a listener that aborts it from the handler
    // the end reaches does not end the stream a second time.
    _letSignalGo();
    _controller
      ..addError(error)
      ..close().ignore();
  }

  void _finish() {
    if (_isCancelled) return;
    _letSignalGo();
    _controller.close().ignore();
  }

  /// The user the session token an open is made with names, where the client is told one.
  String? _user() => switch (_transport.configuration.credential) {
    PublishableCredential(sessionToken: MintedSessionToken(:final userId)) =>
      userId,
    PublishableCredential(sessionToken: SourceSessionToken(:final source)) =>
      source.snapshot.userId,
    _ => null,
  };

  /// When the session token an open is made with expires, where the client is told.
  DateTime? _expiry() => switch (_transport.configuration.credential) {
    PublishableCredential(sessionToken: MintedSessionToken(:final expiresAt)) =>
      expiresAt,
    PublishableCredential(sessionToken: SourceSessionToken(:final source)) =>
      source.snapshot.expiresAt,
    _ => null,
  };
}
