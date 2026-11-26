/// Whether the app may read the device's location, as the platform states it.
///
/// Android tells a permission never asked for from one refused only to the app's own activity, so
/// there an app that holds no location permission reads as [notDetermined], and [restricted] and
/// [denied] are iOS's alone.
enum LocationAuthorization {
  /// The app has not asked, so the platform would prompt the reader.
  notDetermined,

  /// A policy the reader cannot change, such as parental controls, forbids it.
  restricted,

  /// The reader refused it.
  denied,

  /// The reader allows it while the app is in use.
  whenInUse,

  /// The reader allows it always, with the screen off included.
  always,
}
