import 'package:meta/meta.dart';

import 'preference_field.dart';

/// A value a preference takes, the option of a preferences picker a press
/// names (`geo.units.preference-choices`), in the wire's own vocabulary.
///
/// Two are equal where they are of one preference and spell the same text.
@immutable
final class PreferenceValue {
  /// The value [id] of the preference [field].
  const PreferenceValue({required this.field, required this.id});

  /// The preference the value is one of.
  final PreferenceField field;

  /// The value as the wire spells it, `per-distance`, or a language as a tag,
  /// `fr`.
  final String id;

  @override
  bool operator ==(Object other) =>
      other is PreferenceValue && other.field == field && other.id == id;

  @override
  int get hashCode => Object.hash(field, id);

  @override
  String toString() => 'PreferenceValue(${field.id}: $id)';
}
