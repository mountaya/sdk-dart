import 'package:meta/meta.dart';
// ignore: implementation_imports
import 'package:mountaya_geo/src/geodesy/rules/geo_equals.dart';

/// The label a symbol layer draws: the layer's [id] and its `text-field`, as
/// a style writes one.
@immutable
final class SymbolLabel {
  /// The label [textField] of the symbol layer [id].
  const SymbolLabel(this.id, this.textField);

  /// The symbol layer's id.
  final String id;

  /// The label, as a style writes a `text-field`.
  final Object? textField;

  @override
  bool operator ==(Object other) =>
      other is SymbolLabel &&
      other.id == id &&
      geoEquals(other.textField, textField);

  @override
  int get hashCode => Object.hash(id, geoHash(textField));

  @override
  String toString() => 'SymbolLabel($id, $textField)';
}
