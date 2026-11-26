import 'package:meta/meta.dart';

import '../../geodesy/rules/geo_equals.dart';
import '../../terrain/contracts/aspect_cardinal.dart';
import 'readout_reading_kind.dart';

/// One reading of a readout's terrain row (`geo.readout.rows`): its [kind],
/// its [value], the path of the [word] it stands under, and, for a slope, its
/// [color] on the profile's ascent ramp, and for an aspect, its [cardinal]
/// direction and the path of that direction's word, [cardinalWord].
///
/// Two are equal where every member is, a number compared as every Geo value
/// compares one.
@immutable
final class ReadoutReading {
  /// The reading given.
  const ReadoutReading({
    required this.kind,
    required this.value,
    required this.word,
    this.color,
    this.cardinal,
    this.cardinalWord,
  });

  /// What the reading states.
  final ReadoutReadingKind kind;

  /// The reading: an altitude in meters, a slope in degrees or an aspect as a
  /// bearing.
  final double value;

  /// The path of the word the reading stands under, `readout.altitude`.
  final String word;

  /// A slope's colour on the profile's ascent ramp, `#rrggbb`, or `null`.
  final String? color;

  /// The direction an aspect faces, or `null`.
  final AspectCardinal? cardinal;

  /// The path of that direction's word, `readout.aspects.SE`, or `null`.
  final String? cardinalWord;

  @override
  bool operator ==(Object other) =>
      other is ReadoutReading &&
      other.kind == kind &&
      geoEquals(other.value, value) &&
      other.word == word &&
      other.color == color &&
      other.cardinal == cardinal &&
      other.cardinalWord == cardinalWord;

  @override
  int get hashCode =>
      Object.hash(kind, geoHash(value), word, color, cardinal, cardinalWord);

  @override
  String toString() =>
      'ReadoutReading(kind: $kind, value: $value, word: $word, color: $color, '
      'cardinal: $cardinal, cardinalWord: $cardinalWord)';
}
