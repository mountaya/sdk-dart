import 'package:meta/meta.dart';
import 'package:mountaya_client/mountaya_client.dart' show GeoJsonGeometry;
// ignore: implementation_imports
import 'package:mountaya_geo/src/geodesy/rules/geo_equals.dart';

/// What one geometry slot of a map holds: its [geometry], `null` where it
/// draws none, and the [color] it draws in, the slot's own until a call names
/// another (`map.geometry.slots`).
///
/// Two are equal where they hold the same geometry, each number as the same
/// number, and the same colour.
@immutable
final class SlotGeometry {
  /// A slot holding [geometry] in [color].
  const SlotGeometry({required this.geometry, required this.color});

  /// The geometry the slot draws, or `null` for none.
  final GeoJsonGeometry? geometry;

  /// The colour the slot draws in, a CSS hexadecimal colour or any colour
  /// MapLibre reads.
  final String color;

  @override
  bool operator ==(Object other) =>
      other is SlotGeometry &&
      geoEquals(other.geometry?.toJson(), geometry?.toJson()) &&
      other.color == color;

  @override
  int get hashCode => Object.hash(geoHash(geometry?.toJson()), color);

  @override
  String toString() => 'SlotGeometry(${geometry?.toJson()}, $color)';
}
