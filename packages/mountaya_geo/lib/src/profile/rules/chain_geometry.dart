import 'package:mountaya_client/mountaya_client.dart';

import '../../data/contracts/itinerary_leg.dart';

/// The one geometry a chain of [legs] is profiled as
/// (`geo.profile.segment-rows`): a GeometryCollection of each leg's geometry
/// in the chain's order, a leg with none left out, `null` where none carries
/// one.
///
/// The chain is also the curve, so a profile handed legs draws the line they
/// come from and its chips can never describe a line they were not cut from.
GeoJsonGeometry? chainGeometry(List<ItineraryLeg> legs) {
  final geometries = [for (final leg in legs) ?leg.geometry];
  return geometries.isEmpty ? null : GeoJsonGeometryCollection(geometries);
}
