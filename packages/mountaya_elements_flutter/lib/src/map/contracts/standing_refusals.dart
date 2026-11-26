import 'package:meta/meta.dart';
// ignore: implementation_imports
import 'package:mountaya_geo/src/geodesy/rules/geo_equals.dart';

/// The refusals of access that stand on a map, each by the source it came
/// from, and whether one naming no source stands
/// (`map.events.access-standing`).
@immutable
final class StandingRefusals {
  /// The refusals of [sources], and one naming none where [unsourced].
  const StandingRefusals({this.sources = const [], this.unsourced = false});

  /// The id of every source whose refusal stands, each once, in the order
  /// refused.
  final List<String> sources;

  /// Whether a refusal naming no source stands: of a style, a sprite, a glyph
  /// or the layers catalogue.
  final bool unsourced;

  /// Whether no refusal stands.
  bool get isEmpty => sources.isEmpty && !unsourced;

  @override
  bool operator ==(Object other) =>
      other is StandingRefusals &&
      geoEquals(other.sources, sources) &&
      other.unsourced == unsourced;

  @override
  int get hashCode => Object.hash(geoHash(sources), unsourced);

  @override
  String toString() => 'StandingRefusals($sources, unsourced: $unsourced)';
}
