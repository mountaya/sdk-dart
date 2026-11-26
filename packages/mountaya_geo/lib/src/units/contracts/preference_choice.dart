import 'package:meta/meta.dart';

import 'preference_field.dart';
import 'preference_option.dart';

/// One preference a preferences picker offers
/// (`geo.units.preference-choices`): the field it sets, headed by the word of
/// the elements' `preferences` section its id names, and its options, in the
/// order the contract lists them.
///
/// Two are equal where every member is, the options compared in order.
@immutable
final class PreferenceChoice {
  /// The choice of [field] among [options].
  const PreferenceChoice({required this.field, required this.options});

  /// The preference the choice sets.
  final PreferenceField field;

  /// The preference's options, in the order the contract lists them.
  final List<PreferenceOption> options;

  @override
  bool operator ==(Object other) {
    if (other is! PreferenceChoice || other.field != field) return false;
    if (other.options.length != options.length) return false;
    for (var i = 0; i < options.length; i++) {
      if (other.options[i] != options[i]) return false;
    }
    return true;
  }

  @override
  int get hashCode => Object.hash(field, Object.hashAll(options));

  @override
  String toString() => 'PreferenceChoice(field: $field, options: $options)';
}
