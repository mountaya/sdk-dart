import 'package:meta/meta.dart';
import 'package:mountaya_client/rest_schema.dart' as rest_schema;

/// The topmost zone a map draws where its readout opened
/// (`geo.readout.rows`): its [name], its [description], its [level] and the
/// bounds of its window, [startAt] and [endAt], in Unix seconds as its tile
/// states them.
///
/// Two are equal where every member is.
@immutable
final class ReadoutZone {
  /// The zone given.
  const ReadoutZone({
    required this.name,
    required this.description,
    required this.level,
    this.startAt,
    this.endAt,
  });

  /// The zone's name, the empty text where it has none.
  final String name;

  /// The zone's description, the empty text where it has none.
  final String description;

  /// The zone's level as its tile writes it, [rest_schema.ZoneLevel.warning], a level the
  /// contract adds later read as itself.
  final rest_schema.ZoneLevel level;

  /// When the zone's window opens, in Unix seconds, or `null` where it states
  /// none.
  final int? startAt;

  /// When the zone's window closes, in Unix seconds, or `null` where it states
  /// none.
  final int? endAt;

  @override
  bool operator ==(Object other) =>
      other is ReadoutZone &&
      other.name == name &&
      other.description == description &&
      other.level == level &&
      other.startAt == startAt &&
      other.endAt == endAt;

  @override
  int get hashCode => Object.hash(name, description, level, startAt, endAt);

  @override
  String toString() =>
      'ReadoutZone(name: $name, description: $description, level: $level, '
      'startAt: $startAt, endAt: $endAt)';
}
