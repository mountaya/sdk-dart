import 'package:mountaya_client/rest_schema.dart' as rest_schema;

import 'bounds_of.dart';

/// The box a drawn itinerary is framed on, from the stored `geojson` of each
/// of its segments, `null` for a segment with none yet
/// (`geo.camera.content-bounds`).
///
/// It is the box `boundsOf` draws around every position of every segment's
/// geometry, a directions segment's vias included, so a chain straddling the
/// antimeridian is framed across it with its east edge past 180. The
/// itinerary's places, its waypoints, are no segment's and are left out. A
/// segment with no geometry adds nothing, whatever its place in the chain, and
/// the answer is `null` where no segment's geometry names a place: such an
/// itinerary frames nothing.
List<double>? itineraryBounds(List<rest_schema.ItinerarySegment> segments) =>
    boundsOf([for (final segment in segments) ?segment.geojson]);
