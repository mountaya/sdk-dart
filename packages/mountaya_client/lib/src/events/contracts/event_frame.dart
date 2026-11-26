import 'package:meta/meta.dart';

/// One frame of an event stream: the event it carries, decoded, and the id a caller resumes from.
///
/// A printed stream method's stream hands on one per record that carried data, its [event] the
/// operation's own event type; a stream opened by its declaration carries an `EventRecord`, since
/// the client knows no vocabulary for it.
@immutable
final class EventFrame<E> {
  /// A frame carrying [event], at [id], such as a test's stand-in for one the API sent.
  const EventFrame({required this.event, this.id});

  /// The frame's `id:`, which a stream passes back as `Last-Event-ID` to resume after it, or `null`
  /// where the server sent none.
  final String? id;

  /// What the frame carries, decoded from its `data:` lines.
  final E event;

  @override
  bool operator ==(Object other) =>
      other is EventFrame<E> && other.id == id && other.event == event;

  @override
  int get hashCode => Object.hash(id, event);

  @override
  String toString() => 'EventFrame(id: $id, event: $event)';
}
