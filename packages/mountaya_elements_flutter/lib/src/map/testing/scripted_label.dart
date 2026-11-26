import 'package:meta/meta.dart';
// ignore: implementation_imports
import 'package:mountaya_geo/src/geodesy/rules/geo_equals.dart';

/// A symbol layer of the base map a `ScriptedMapSurface` draws: its id and
/// its label as its style wrote it, a `text-field`.
@immutable
final class ScriptedLabel {
  /// The label [textField] of the symbol layer [id].
  const ScriptedLabel({required this.id, required this.textField});

  /// The symbol layer's id.
  final String id;

  /// The label as the style wrote it.
  final Object? textField;

  @override
  bool operator ==(Object other) =>
      other is ScriptedLabel &&
      other.id == id &&
      geoEquals(other.textField, textField);

  @override
  int get hashCode => Object.hash(id, geoHash(textField));

  @override
  String toString() => 'ScriptedLabel($id, $textField)';
}
