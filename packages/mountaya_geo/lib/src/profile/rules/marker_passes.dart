import 'dart:math' as math;

import '../../geodesy/rules/haversine_meters.dart';
import '../../longitude/rules/longitude_delta.dart';
import 'walk_line.dart';

/// The ground length of one degree of arc on the mean sphere, about
/// 111,194.93 m: a degree of latitude anywhere, and a degree of longitude at
/// the equator.
const double _metersPerDegree = earthRadiusMeters * (math.pi / 180);

/// The radians in a degree.
const double _radiansPerDegree = math.pi / 180;

/// One leg of the walked lines: its two ends, where it starts on the distance
/// axis, and its length.
final class WalkedLeg {
  /// The leg from [previous] to [current], starting [start] meters along and
  /// [meters] long.
  const WalkedLeg(this.previous, this.current, this.start, this.meters);

  /// The vertex the leg starts at.
  final List<double> previous;

  /// The vertex the leg ends at.
  final List<double> current;

  /// Where the leg starts on the distance axis, in meters.
  final double start;

  /// The leg's length, in meters.
  final double meters;
}

/// One close pass of a line by a place: where its nearest point stands on the
/// axis, and how near.
final class MarkerPass {
  /// A pass [distance] meters along, [meters] from the place.
  const MarkerPass(this.distance, this.meters);

  /// Where the nearest point stands on the distance axis, in meters.
  final double distance;

  /// How far the place stands from it, in meters.
  final double meters;
}

/// Every leg of [lines], laid end to end on the distance axis an elevation
/// series is drawn against.
///
/// Distance accumulates within a line, and the jump to the next line costs
/// none and is no leg, since nothing travels it. A vertex that names no place
/// ends no leg: the leg runs from the vertex before it that names one to the
/// next that does.
List<WalkedLeg> walkLegs(List<List<List<double>>> lines) {
  final legs = <WalkedLeg>[];
  var distance = 0.0;
  for (final line in lines) {
    List<double>? previous;
    for (final current in line) {
      if (!namesPlace(current)) continue;
      if (previous case final from?) {
        final meters = haversineMeters(from, current);
        legs.add(WalkedLeg(from, current, distance, meters));
        distance += meters;
      }
      previous = current;
    }
  }
  return legs;
}

/// Each close pass of [legs] by the place at [position]: each run of
/// consecutive legs that come within [proximityMeters] of it is one pass, at
/// the nearest point of the run, in itinerary order.
///
/// A place the line never comes that near has none, and so does one that
/// names no place.
List<MarkerPass> markerPasses(
  List<WalkedLeg> legs,
  List<double> position,
  double proximityMeters,
) {
  final passes = <MarkerPass>[];
  MarkerPass? best;
  for (final leg in legs) {
    final approach = _approachOf(leg, position);
    if (approach.meters <= proximityMeters) {
      final held = best;
      if (held == null || approach.meters < held.meters) best = approach;
      continue;
    }
    if (best case final pass?) passes.add(pass);
    best = null;
  }
  if (best case final pass?) passes.add(pass);
  return passes;
}

/// The closest approach of [leg] to the place at [position], measured in a
/// local east and north frame at the leg's start: a degree north is the mean
/// sphere's, and a degree east that times the cosine of the start's latitude.
///
/// Each longitude is read as the short way from the leg's start, so a place
/// written a whole turn away, or across the antimeridian, measures the meters
/// it stands off. A leg of no length is measured from its start.
MarkerPass _approachOf(WalkedLeg leg, List<double> position) {
  final startLng = leg.previous[0];
  final startLat = leg.previous[1];
  final metersPerDegreeEast =
      math.cos(startLat * _radiansPerDegree) * _metersPerDegree;
  final legEast =
      longitudeDelta(startLng, leg.current[0]) * metersPerDegreeEast;
  final legNorth = (leg.current[1] - startLat) * _metersPerDegree;
  final placeLng = position.isNotEmpty ? position[0] : double.nan;
  final placeLat = position.length > 1 ? position[1] : double.nan;
  final placeEast = longitudeDelta(startLng, placeLng) * metersPerDegreeEast;
  final placeNorth = (placeLat - startLat) * _metersPerDegree;
  final lengthSquared = legEast * legEast + legNorth * legNorth;
  final along = lengthSquared == 0
      ? 0.0
      : math.min(
          1.0,
          math.max(
            0.0,
            (placeEast * legEast + placeNorth * legNorth) / lengthSquared,
          ),
        );
  final offEast = placeEast - legEast * along;
  final offNorth = placeNorth - legNorth * along;
  return MarkerPass(
    leg.start + leg.meters * along,
    math.sqrt(offEast * offEast + offNorth * offNorth),
  );
}
