import 'package:meta/meta.dart';
// ignore: implementation_imports
import 'package:mountaya_geo/src/geodesy/rules/geo_equals.dart';

/// A pin a map shows at a place, above everything it draws: its id, its
/// position, its colour, the glyph at its centre and the label a tap on it
/// shows (`map.marker.pin`).
///
/// A marker is the map's own, never a layer of its style: it takes no rank,
/// no base map's change takes it off, and its label is shown as it is
/// written, in no language the map relabels.
///
/// Two are equal where every member is the same, a position compared as
/// every Geo value is.
@immutable
final class MapMarker {
  /// A marker of [id] at [position].
  const MapMarker({
    required this.id,
    required this.position,
    this.color,
    this.glyph,
    this.label,
  });

  /// The marker's name, which a command naming it finds it by.
  final String id;

  /// Where the marker stands, `[longitude, latitude]`, and an altitude after
  /// them, which a marker drawn flat on the map ignores.
  final List<double> position;

  /// The pin's colour, a CSS hexadecimal colour, or `null` for the map's
  /// accent.
  final String? color;

  /// The glyph drawn in white at the pin's centre, a name of the map's glyph
  /// set, or `null` for a white dot, which the pin also shows where the set
  /// cannot draw the glyph named.
  final String? glyph;

  /// The text a tap on the marker shows beside it, or `null` for none.
  final String? label;

  /// Returns this marker with the members given in place of its own, every
  /// other as it is.
  MapMarker copyWith({
    List<double>? position,
    String? color,
    String? glyph,
    String? label,
  }) => MapMarker(
    id: id,
    position: position ?? this.position,
    color: color ?? this.color,
    glyph: glyph ?? this.glyph,
    label: label ?? this.label,
  );

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is MapMarker &&
          other.id == id &&
          geoEquals(other.position, position) &&
          other.color == color &&
          other.glyph == glyph &&
          other.label == label;

  @override
  int get hashCode => Object.hash(id, geoHash(position), color, glyph, label);

  @override
  String toString() =>
      'MapMarker($id, $position, color: $color, glyph: $glyph, label: $label)';
}
