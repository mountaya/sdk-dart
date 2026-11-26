import 'package:meta/meta.dart';

/// The part an event plays in its stream (`sdk/SPEC.md` section 12).
@immutable
final class EventRole {
  const EventRole._({
    required this.movesPosition,
    required this.endsStream,
    required this.isReconnect,
    required this.isOpeningSnapshot,
  });

  /// An event that moves the position and plays no other part.
  static const EventRole ordinary = EventRole._(
    movesPosition: true,
    endsStream: false,
    isReconnect: false,
    isOpeningSnapshot: false,
  );

  /// A collaboration feed's live frame, which moves no position.
  static const EventRole live = EventRole._(
    movesPosition: false,
    endsStream: false,
    isReconnect: false,
    isOpeningSnapshot: false,
  );

  /// A live frame a collaboration feed's open begins with.
  static const EventRole openingSnapshot = EventRole._(
    movesPosition: false,
    endsStream: false,
    isReconnect: false,
    isOpeningSnapshot: true,
  );

  /// The event that ends the stream: an agent run's `done`.
  static const EventRole end = EventRole._(
    movesPosition: true,
    endsStream: true,
    isReconnect: false,
    isOpeningSnapshot: false,
  );

  /// The `reconnect` the API writes before it closes a stream whose credential ended or that it
  /// could not keep delivering: no failure, and reopened at once.
  static const EventRole reconnect = EventRole._(
    movesPosition: false,
    endsStream: false,
    isReconnect: true,
    isOpeningSnapshot: false,
  );

  /// Whether the record's `id:` becomes the position a reopen resumes from.
  final bool movesPosition;

  /// Whether nothing is read after the event.
  final bool endsStream;

  /// Whether the event asks for a reopen at once.
  final bool isReconnect;

  /// Whether the event is a roster or lock snapshot a collaboration feed's every open begins with,
  /// which is no progress.
  final bool isOpeningSnapshot;
}
