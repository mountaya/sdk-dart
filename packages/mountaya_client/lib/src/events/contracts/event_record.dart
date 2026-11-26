import 'package:meta/meta.dart';

/// One record of a Server-Sent Events stream that carried data: its `event:` name, its `data:`
/// lines joined by a line feed, and its own `id:`.
///
/// It is what a stream opened by an operation's declaration carries in each frame, since the
/// client knows no vocabulary for one this build prints no method for.
@immutable
final class EventRecord {
  /// A record as a stream read it, such as a test's stand-in for one the API sent.
  const EventRecord({required this.data, this.event, this.id});

  /// The record's `event:` name, or `null` where it names none.
  ///
  /// A record that names none is not read as `message`: the API names every record it writes.
  final String? event;

  /// The record's `data:` lines, joined by a line feed.
  final String data;

  /// The record's own `id:`, or `null` where it names none: the position a stream resumes from
  /// carries over a record that names none, and the record's own id does not.
  final String? id;

  @override
  bool operator ==(Object other) =>
      other is EventRecord &&
      other.event == event &&
      other.data == data &&
      other.id == id;

  @override
  int get hashCode => Object.hash(event, data, id);

  @override
  String toString() => 'EventRecord(event: $event, id: $id, data: $data)';
}
