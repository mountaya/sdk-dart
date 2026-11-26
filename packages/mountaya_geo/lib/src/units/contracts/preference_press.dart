import 'package:meta/meta.dart';
import 'package:mountaya_client/rest_schema.dart' as rest_schema;

import 'unit_preferences.dart';

/// What a press on an option of a preferences picker asks for
/// (`geo.units.preference-choices`): the whole preference set, and the
/// language the map relabels in where the press is on a language.
///
/// Two are equal where they ask for the same.
@immutable
final class PreferencePress {
  /// A press asking for [next], relabelling the map in [relabel] where stated.
  const PreferencePress({required this.next, this.relabel});

  /// The set the press asks for: the set it was made over, with one preference
  /// changed.
  final UnitPreferences next;

  /// The language the map relabels in, for a press on a language, and `null`
  /// otherwise.
  final rest_schema.Language? relabel;

  @override
  bool operator ==(Object other) =>
      other is PreferencePress &&
      other.next == next &&
      other.relabel == relabel;

  @override
  int get hashCode => Object.hash(next, relabel);

  @override
  String toString() => 'PreferencePress(next: $next, relabel: $relabel)';
}
