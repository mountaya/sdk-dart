part of 'readout_row.dart';

/// The zone a readout states at the detail zoom: its [name] and its
/// [description], its [level] with the path of its word, [levelWord], and its
/// [color], and its [window], under the word [word].
final class ReadoutZoneRow extends ReadoutRow {
  /// The row given.
  const ReadoutZoneRow({
    required this.name,
    required this.description,
    required this.level,
    required this.levelWord,
    required this.color,
    required this.window,
    this.word = 'readout.zone',
  });

  /// The zone's name, or `null` where it has none.
  final String? name;

  /// The zone's description, or `null` where it has none.
  final String? description;

  /// The zone's level as its tile writes it, a level the contract adds later read as itself.
  final rest_schema.ZoneLevel level;

  /// The path of the level's word, `readout.zoneLevels.warning`, or `null`
  /// for a level the table does not name, which is shown as it is written.
  final String? levelWord;

  /// The level's colour, `#rrggbb`: the info level's for a level the table
  /// does not name.
  final String color;

  /// When the zone is active, or `null` where it states neither bound.
  final ReadoutWindow? window;

  /// `readout.zone`.
  final String word;

  @override
  String get row => 'zone';

  @override
  bool operator ==(Object other) =>
      other is ReadoutZoneRow &&
      other.name == name &&
      other.description == description &&
      other.level == level &&
      other.levelWord == levelWord &&
      other.color == color &&
      other.window == window &&
      other.word == word;

  @override
  int get hashCode =>
      Object.hash(name, description, level, levelWord, color, window, word);

  @override
  String toString() =>
      'ReadoutZoneRow(name: $name, description: $description, level: $level, '
      'levelWord: $levelWord, color: $color, window: $window, word: $word)';
}
