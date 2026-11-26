/// How precisely the app may read the device's location.
enum LocationAccuracy {
  /// The platform's full accuracy, which a navigation reads.
  full,

  /// An approximate reading, kilometres from where the reader stands, which a navigation
  /// reads nothing of.
  reduced,
}
