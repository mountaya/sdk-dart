import 'dart:typed_data';

import 'package:meta/meta.dart';

import '../rules/names_place.dart';

/// The vertices of a line that name a place, with the distance along the line
/// to each, held as flat lists of unboxed numbers: what a walk along a route
/// reads at every position, a traveller's progress and a replay's next
/// position, without a list per vertex or a number boxed per figure.
///
/// It is made from a line and its `cumulativeMeters` once, when a route is
/// followed, so no walk measures the line again: a vertex that names no place
/// ends no stretch and is left out, and the distance of each one kept is the
/// line's own at that vertex, the same number a measurement of the kept
/// vertices alone answers, since a measurement bridges a vertex that names no
/// place. No library publishes it.
@internal
@immutable
final class PlacedLine {
  /// The vertices of [line] that name a place, each at the distance [measured]
  /// holds for it, [measured] being [line]'s `cumulativeMeters`.
  factory PlacedLine.of(List<List<double>> line, List<double> measured) {
    var count = 0;
    for (final vertex in line) {
      if (namesPlace(vertex)) count += 1;
    }
    final indices = Int32List(count);
    final longitudes = Float64List(count);
    final latitudes = Float64List(count);
    final meters = Float64List(count);
    var kept = 0;
    for (var index = 0; index < line.length; index += 1) {
      final vertex = line[index];
      if (!namesPlace(vertex)) continue;
      indices[kept] = index;
      longitudes[kept] = vertex[0];
      latitudes[kept] = vertex[1];
      meters[kept] = measured[index];
      kept += 1;
    }
    return PlacedLine._(indices, longitudes, latitudes, meters);
  }

  const PlacedLine._(
    this.indices,
    this.longitudes,
    this.latitudes,
    this.meters,
  );

  /// The index in the line of each vertex kept, ascending.
  final Int32List indices;

  /// The longitude of each vertex kept, in degrees, in the line's order.
  final Float64List longitudes;

  /// The latitude of each vertex kept, in degrees, in the line's order.
  final Float64List latitudes;

  /// The distance along the line to each vertex kept, in meters, ascending.
  final Float64List meters;

  /// How many vertices of the line name a place.
  int get length => indices.length;

  @override
  String toString() => 'PlacedLine(length: $length)';
}
