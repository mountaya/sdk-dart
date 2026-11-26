part of 'framed.dart';

/// A record that carried data: its `event:` name, its `data:` lines joined by a line feed, and its
/// own `id:`.
@immutable
final class FramedRecord extends Framed {
  /// A record as the framer read it.
  const FramedRecord({required this.data, this.event, this.id});

  /// The record's `event:` name, or `null` where it names none.
  ///
  /// A record that names none is not read as `message`: the API names every record it writes.
  final String? event;

  /// The record's `data:` lines, joined by a line feed.
  final String data;

  /// The record's own `id:`, or `null` where it names none.
  final String? id;
}
