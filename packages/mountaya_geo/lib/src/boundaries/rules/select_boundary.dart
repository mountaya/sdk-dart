import 'package:mountaya_client/rest_schema.dart' as rest_schema;

import '../../camera/rules/names_place.dart';
import '../../longitude/rules/wrap_longitude.dart';

/// The boundary a map locks its camera to from its [center],
/// `[longitude, latitude]`: of [boundaries], in the order the organization
/// lists them, the first whose box holds the center, else the first, and
/// `null` where there is none, which a map reads as no lock
/// (`geo.boundaries.select`).
///
/// The boundaries are the API's, as an organization's settings answer them,
/// each read by its `bbox`, `[west, south, east, north]` in degrees. A box
/// holds the center when the center's latitude lies between its south and
/// north edges and its meridian lies east of the west edge by no more than the
/// box is wide, the longitudes read as angles however many turns apart they
/// are written, so a box across the antimeridian holds a center written on
/// either side. A center on an edge is inside.
///
/// A center that names no place is held by no box. A box that is not four
/// numbers holds nothing, and neither does one whose east edge lies west of
/// its west edge or whose north edge lies south of its south edge.
rest_schema.Boundaries? selectBoundary(
  List<rest_schema.Boundaries> boundaries,
  List<double> center,
) {
  if (boundaries.isEmpty) return null;
  final first = boundaries.first;
  if (!namesPlace(center)) return first;
  for (final boundary in boundaries) {
    if (_holds(boundary.bbox, center[0], center[1])) return boundary;
  }
  return first;
}

bool _holds(List<double> box, double longitude, double latitude) {
  if (box case [final west, final south, final east, final north]) {
    if (!(latitude >= south && latitude <= north)) return false;
    if (longitude >= west && longitude <= east) return true;
    // How far east of the west edge the center's meridian lies, within
    // [0, 360): inside the box when that is no farther than the box is wide.
    final eastOfWestEdge = wrapLongitude(longitude - west - 180) + 180;
    return eastOfWestEdge <= east - west;
  }
  return false;
}
