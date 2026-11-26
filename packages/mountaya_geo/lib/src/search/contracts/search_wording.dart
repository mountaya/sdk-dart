import 'package:meta/meta.dart';

import '../../units/contracts/unit_preferences.dart';
import 'search_label.dart';

/// How a search result's title and second line are worded for a reader
/// (`geo.search.describe`).
///
/// [resolveLabel] answers the word each wire value reads as, or `null` or the
/// empty string for a value it has no word for, which then reads as the
/// English title of the value (`POPULATED_PLACE` as `Populated place`), and
/// [units] states a distance and an elevation in the reader's system, language
/// and digits; with none they read in metric, in Latin digits.
///
/// The default words nothing: English titles of the wire values and metric
/// figures. Two are equal where they hold the same resolver and the same
/// units.
@immutable
final class SearchWording {
  /// The wording reading [units] and the words [resolveLabel] answers.
  const SearchWording({this.units, this.resolveLabel = _noWord});

  /// The reader's units, or `null` for metric in Latin digits.
  final UnitPreferences? units;

  /// The word a wire value reads as, or `null` where the host has none.
  final String? Function(SearchLabel label) resolveLabel;

  static String? _noWord(SearchLabel label) => null;

  @override
  bool operator ==(Object other) =>
      other is SearchWording &&
      other.units == units &&
      other.resolveLabel == resolveLabel;

  @override
  int get hashCode => Object.hash(units, resolveLabel);

  @override
  String toString() => 'SearchWording(units: $units)';
}
