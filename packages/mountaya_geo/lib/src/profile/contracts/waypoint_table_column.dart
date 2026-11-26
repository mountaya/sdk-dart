/// One column a waypoint table draws for itself
/// (`geo.profile.waypoint-table-cells`), each spelled by its contract [id].
enum WaypointTableColumn {
  /// The place's glyph and name.
  waypoint('waypoint'),

  /// The whole itinerary's sparkline with the stretch reaching the place lit.
  profile('profile'),

  /// The running distance to the place.
  distance('distance'),

  /// The climb and loss since the previous place.
  elevation('elevation'),

  /// The place's altitude.
  altitude('altitude'),

  /// The services the place offers.
  amenities('amenities'),

  /// The place's cut-off, as the caller's formatter writes it.
  cutoff('cutoff'),

  /// The fields the place's author published.
  properties('properties');

  const WaypointTableColumn(this.id);

  /// The column as `geo/profile-waypoint-table-cells.json` spells it.
  final String id;
}
