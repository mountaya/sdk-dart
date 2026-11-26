import 'package:meta/meta.dart';

/// How long an open stream may deliver nothing, not an event and not a comment, before it is given
/// up: three missed heartbeats of 15 seconds (`transport.events.stall`).
const Duration stallWindow = Duration(seconds: 45);

/// What one kind of stream does at its end, on a failure and between two opens, as
/// `sdk/SPEC.md` section 12 states it per stream.
@immutable
final class EventStreamRules {
  const EventStreamRules._({
    required this.baseWait,
    required this.maxWait,
    required this.maxReopens,
    required this.maxUnavailable,
    required this.framesBeforeProgress,
    required this.endsOnServerError,
    required this.ownArrivalIsProgress,
  });

  /// An agent run's stream: it ends on `done`, its reader stops after six reopens in a row without
  /// progress, and its opens answered 503 are held to two minutes instead.
  static const EventStreamRules agentRun = EventStreamRules._(
    baseWait: Duration(milliseconds: 500),
    maxWait: Duration(seconds: 8),
    maxReopens: 6,
    maxUnavailable: Duration(minutes: 2),
    framesBeforeProgress: 1,
    endsOnServerError: true,
    ownArrivalIsProgress: true,
  );

  /// A collaboration feed whose every `presence.join` is progress: an organization's list stream,
  /// or a stream opened by its declaration.
  ///
  /// It has no end of its own, and its reader never stops.
  static const EventStreamRules collaborationFeed = EventStreamRules._(
    baseWait: Duration(milliseconds: 500),
    maxWait: Duration(seconds: 15),
    maxReopens: null,
    maxUnavailable: null,
    framesBeforeProgress: 0,
    endsOnServerError: false,
    ownArrivalIsProgress: true,
  );

  /// An itinerary's or a zone's editor stream: a collaboration feed whose reader's own member's
  /// `presence.join` is no progress.
  static const EventStreamRules collaborationEditor = EventStreamRules._(
    baseWait: Duration(milliseconds: 500),
    maxWait: Duration(seconds: 15),
    maxReopens: null,
    maxUnavailable: null,
    framesBeforeProgress: 0,
    endsOnServerError: false,
    ownArrivalIsProgress: false,
  );

  /// The ceiling of the first wait after an open without progress, which doubles per consecutive
  /// one.
  final Duration baseWait;

  /// The ceiling no wait grows past.
  final Duration maxWait;

  /// How many reopens in a row without progress a reader makes before it stops, or `null` where it
  /// never stops on its own.
  final int? maxReopens;

  /// How long the opens answered 503 are held to, from the first of them since the last progress or
  /// `reconnect`, or `null` where the reader never stops on them.
  final Duration? maxUnavailable;

  /// How many frames an open may deliver and still have made no progress.
  final int framesBeforeProgress;

  /// Whether a 5xx other than a 503 or a 504 ends the stream rather than reopening it.
  final bool endsOnServerError;

  /// Whether the `presence.join` of the reader's own member is progress.
  final bool ownArrivalIsProgress;
}
