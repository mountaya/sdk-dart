/// Why a geolocation answered no fix, carrying the contract's spelling (`map.camera.locate`).
enum GeolocationRefusal {
  /// A fix the app holds no permission to read: one never asked for, one the reader refused, or
  /// one the reader allows only approximately, which a map reads nothing of.
  denied('denied'),

  /// A platform with no location services to ask.
  noApi('no_api'),

  /// Location services that answered no fix in time.
  unavailable('unavailable');

  const GeolocationRefusal(this.id);

  /// The reason as `map/camera-locate.json` spells it.
  final String id;
}
