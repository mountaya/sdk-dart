import 'dart:async';

import 'package:meta/meta.dart';

import '../../generated/rest/collab_stream_event.dart';
import 'event_frame.dart';

/// An event stream the client opened: a single-subscription `Stream` of frames that applies
/// `sdk/SPEC.md` section 12 itself (SPEC.md section 4).
///
/// Listening opens the stream. It is opened again where the contract says, after how long and from
/// which record, and it ends when its subscription is cancelled: the request in flight is aborted
/// and no further open is made. The `AbortSignal` of the `RequestOptions` it was opened with ends
/// it the same way, wherever it stands, and the stream ends with the signal's reason; a signal
/// already aborted as the stream is listened to makes no open. Pausing the subscription pauses the
/// response body, which under `IOClient` is the socket's own backpressure, and the clock that times
/// the stream's silence, so the time a listener's own handler holds a frame is the listener's.
///
/// A collaboration stream, whose frames carry a `CollabStreamEvent`, may be read as a user the
/// caller names first, through [CollaborationStreamReading.readingAsUser].
final class EventStream<E> extends Stream<EventFrame<E>> {
  /// A stream [open] opens, read as the user [member] names where it names one.
  @internal
  EventStream(this._open, {String? member}) : _member = member;

  final Stream<EventFrame<E>> Function(String? member) _open;
  final String? _member;
  bool _listened = false;

  @override
  StreamSubscription<EventFrame<E>> listen(
    void Function(EventFrame<E> event)? onData, {
    Function? onError,
    void Function()? onDone,
    bool? cancelOnError,
  }) {
    if (_listened) throw StateError('Stream has already been listened to.');
    _listened = true;
    return _open(_member).listen(
      onData,
      onError: onError,
      onDone: onDone,
      cancelOnError: cancelOnError,
    );
  }
}

/// The reading of a collaboration stream as the user a caller names, which no other stream takes:
/// the method is there only where the frames carry a `CollabStreamEvent`, so naming a user on an
/// agent run's stream or on one opened by its declaration does not compile.
extension CollaborationStreamReading on EventStream<CollabStreamEvent> {
  /// Returns this collaboration stream read as the user [userId] names, for a reader whose session
  /// token does not tell the client whom it names: a token given as a value or a function.
  ///
  /// On an itinerary's or a zone's editor stream the reader's own `presence.join`, which the API
  /// sends as that user's first stream opens, is no progress, so a reader told its user reopens a
  /// stream that delivered only its snapshots and that join on the schedule rather than at once.
  /// The user a minted session or a session source names wins over the one given here, and a
  /// reader that can name neither reads every `presence.join` as progress. An organization's list
  /// stream reads every `presence.join` as progress whatever user is named. A second call replaces
  /// the user the first named. It is called before the stream is listened to.
  EventStream<CollabStreamEvent> readingAsUser(String userId) =>
      EventStream(_open, member: userId);
}
