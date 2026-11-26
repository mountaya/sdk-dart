import 'dart:math' as math;

import '../../camera/rules/names_place.dart';

/// The radius of the sphere every distance is measured on, in meters, as `geo/geodesy.json`
/// declares it.
const double earthRadiusMeters = 6371000;

/// The great-circle distance between two positions, each `[longitude, latitude]` in degrees, in
/// meters on a sphere of [earthRadiusMeters] (`geo.geodesy.haversine`).
///
/// Two positions that name places measure a finite distance, from zero to half the circumference,
/// across the antimeridian the short way round. A position that names no place, short of a
/// longitude or a latitude or with either not finite, measures `NaN`, and nothing is thrown. An
/// altitude is no part of the distance.
///
/// Every other distance Geo measures is this function or a sum of it.
double haversineMeters(List<double> a, List<double> b) {
  if (!namesPlace(a) || !namesPlace(b)) return double.nan;
  const degrees = math.pi / 180;
  final lat1 = a[1] * degrees;
  final lat2 = b[1] * degrees;
  final dLat = (b[1] - a[1]) * degrees;
  final dLng = (b[0] - a[0]) * degrees;
  final sinLat = math.sin(dLat / 2);
  final sinLng = math.sin(dLng / 2);
  final term =
      sinLat * sinLat + math.cos(lat1) * math.cos(lat2) * sinLng * sinLng;
  // The term lies in 0 to 1 for any two angles, and rounding can leave it a hair outside: past
  // one for two antipodes, under zero for one place written on both sides of a pole. The root and
  // the arcsine have no answer out there.
  final held = term < 0 ? 0.0 : (term > 1 ? 1.0 : term);
  return 2 * earthRadiusMeters * math.asin(math.sqrt(held));
}
