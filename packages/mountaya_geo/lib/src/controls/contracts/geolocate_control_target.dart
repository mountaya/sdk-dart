/// The map a locate control stands over (`geo.controls.geolocate-state`):
/// the fix a press asks it for, and the standing permission it reads without
/// prompting.
///
/// `MapEngine` is one; a map of an app's own, or a test's double, is another.
/// It is compared by identity, so a control handed the map it already stands
/// over changes nothing.
abstract interface class GeolocateControlTarget {
  /// Asks for one fix of the device's position and frames it, answering the
  /// position, and completes with an error where no fix is framed.
  Future<List<double>> locate();

  /// Reads, without asking anyone, whether the standing permission refuses a
  /// fix: true where the reader or the platform refused it, false where it is
  /// granted, never asked or cannot be known.
  ///
  /// It completes with an error where it cannot say.
  Future<bool> isLocationRefused();
}
