// ignore: implementation_imports
import 'package:mountaya_geo/src/geodesy/rules/geo_equals.dart';

/// The members a patch states, merged onto what a map holds by an edit
/// (`map.engine.patch`).
///
/// A patch records a member the way a request property of three states does:
/// assigning it states it, `null`, `false`, `0` and the empty string included,
/// each a value a member may give a meaning of its own, and a member never
/// assigned is unstated and leaves the one held as it is. A caller forwarding
/// a value it may not have assigns it only where it has one.
///
/// ```dart
/// map.editLayer(
///   'route',
///   paint: MapPatch()..['line-color'] = '#228be6',
/// );
/// ```
final class MapPatch {
  /// A patch stating nothing, which a cascade of assignments fills.
  MapPatch();

  /// A patch stating every member of [members], each as written.
  MapPatch.of(Map<String, Object?> members) {
    _stated.addAll(members);
  }

  final Map<String, Object?> _stated = {};

  /// States [name] as [value], `null` included.
  void operator []=(String name, Object? value) {
    _stated[name] = value;
  }

  /// Takes [name] back out of the patch, so it is unstated again.
  void unstate(String name) {
    _stated.remove(name);
  }

  /// Whether the patch states [name].
  bool states(String name) => _stated.containsKey(name);

  /// Every member the patch states, by name, in the order first stated.
  Map<String, Object?> get stated => Map.unmodifiable(_stated);

  @override
  bool operator ==(Object other) =>
      other is MapPatch && geoEquals(other._stated, _stated);

  @override
  int get hashCode => geoHash(_stated);

  @override
  String toString() => 'MapPatch($_stated)';
}
