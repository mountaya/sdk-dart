import 'dart:math' as math;

import '../../geodesy/rules/haversine_meters.dart';

/// The ground length in meters of one degree of arc on the mean sphere, the
/// `metersPerDegreeMeanSphere` `geo/meters-to-route.json` and
/// `geo/terrain-slope-aspect.json` declare: a degree of latitude anywhere, and
/// a degree of longitude at the equator, on the sphere every distance is
/// measured on.
///
/// It is computed as both fixtures derive it, pi times the radius over 180, so
/// it is their value to the last digit.
const double metersPerDegreeMeanSphere = earthRadiusMeters * math.pi / 180;

/// The ground length in meters of one degree of longitude in the local plane
/// placed around a point at [latitude], in degrees: the mean sphere's degree
/// times the cosine of the latitude.
double metersPerDegreeLongitudeAt(double latitude) =>
    metersPerDegreeMeanSphere * math.cos(latitude * (math.pi / 180));
