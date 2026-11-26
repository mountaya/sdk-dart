import 'package:meta/meta.dart';

import 'event_role.dart';
import 'event_stream_rules.dart';
import 'framed.dart';

/// How one kind of stream reads its records: the stream's rules, what each record is and the part
/// it plays, and whose arrival a record announces.
///
/// A record [read] answers `null` for, one naming an event the reader does not know or carrying
/// data it cannot decode, is passed over: it hands the reader nothing and moves no position.
@immutable
final class StreamReading<E> {
  /// A reading by [rules].
  const StreamReading({
    required this.rules,
    required this.read,
    this.arrivingMember,
  });

  /// The stream's own rules.
  final EventStreamRules rules;

  /// Returns the value a record carries and the part it plays, or `null` where it is passed over.
  final (E, EventRole)? Function(FramedRecord record) read;

  /// Returns the user whose arrival a record announces, a `presence.join`'s, or `null`.
  final String? Function(FramedRecord record)? arrivingMember;
}
