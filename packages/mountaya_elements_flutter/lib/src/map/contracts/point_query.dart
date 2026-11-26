/// A map's point query, named by what it answers (`map.query.layers`).
enum PointQuery {
  /// Every feature the map drew, in every band.
  features,

  /// The points of interest, the POI band.
  pois,

  /// The zones, the zone band.
  zones,

  /// An itinerary's routed lines and waypoints, the itinerary line and point
  /// bands.
  itineraries,
}
