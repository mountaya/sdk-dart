import 'package:meta/meta.dart';

/// What an option of a preferences picker is labelled with
/// (`geo.units.preference-choices`): a word of the elements' `preferences`
/// section, or, for a language, its name in itself, which no language
/// translates.
///
/// Exactly one of [word] and [name] is stated. Two are equal where they are of
/// one kind and spell the same text.
@immutable
final class PreferenceLabel {
  /// A label that is the word of the `preferences` section keyed [word],
  /// `metric`.
  const PreferenceLabel.word(String this.word) : name = null;

  /// A label that is a language's [name] in itself, `Deutsch`.
  const PreferenceLabel.name(String this.name) : word = null;

  /// The key of the word of the elements' `preferences` section, or `null`
  /// for a name.
  final String? word;

  /// The language's name in itself, or `null` for a word.
  final String? name;

  @override
  bool operator ==(Object other) =>
      other is PreferenceLabel && other.word == word && other.name == name;

  @override
  int get hashCode => Object.hash(word, name);

  @override
  String toString() => switch (word) {
    final String word => 'PreferenceLabel.word($word)',
    null => 'PreferenceLabel.name($name)',
  };
}
