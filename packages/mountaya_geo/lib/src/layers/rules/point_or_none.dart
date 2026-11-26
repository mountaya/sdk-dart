import 'package:mountaya_client/mountaya_client.dart';

import '../../camera/rules/names_place.dart';

/// A point at [position], or no geometry where it names no place: a drawn
/// datum whose point is missing, short or not finite keeps its feature, and
/// its place in the answer, with no geometry (`geo.layers.data-geojson`).
GeoJsonPoint? pointOrNone(List<double>? position) =>
    position != null && namesPlace(position) ? GeoJsonPoint(position) : null;
