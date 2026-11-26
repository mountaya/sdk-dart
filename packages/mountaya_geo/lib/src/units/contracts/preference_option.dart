import 'package:meta/meta.dart';

import 'preference_label.dart';
import 'preference_value.dart';

/// One option of a preference a preferences picker offers
/// (`geo.units.preference-choices`): the value a press on it asks for, what it
/// is labelled with, and whether the set the picker is made over holds it.
///
/// Two are equal where every member is.
@immutable
final class PreferenceOption {
  /// The option asking for [value], labelled [label].
  const PreferenceOption({
    required this.value,
    required this.label,
    required this.isChecked,
  });

  /// The value the preference takes when the option is pressed.
  final PreferenceValue value;

  /// What the option is labelled with.
  final PreferenceLabel label;

  /// Whether the set holds the option, a language as the map reads one.
  final bool isChecked;

  @override
  bool operator ==(Object other) =>
      other is PreferenceOption &&
      other.value == value &&
      other.label == label &&
      other.isChecked == isChecked;

  @override
  int get hashCode => Object.hash(value, label, isChecked);

  @override
  String toString() =>
      'PreferenceOption(value: $value, label: $label, isChecked: $isChecked)';
}
