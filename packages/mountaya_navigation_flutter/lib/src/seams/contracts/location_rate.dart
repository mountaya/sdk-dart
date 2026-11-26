/// How often `DeviceLocationSource` reads the device, and how far it lets the traveller move
/// between two fixes.
///
/// A rate is chosen for the guidance that says each maneuver aloud. A maneuver's prompt falls due
/// 55 m before it: its trigger of 50 m, `promptMeters`, and the 5 m of slack it is read with,
/// `promptSlackMeters`. The fix that says it on time lands between 55 and 50 m before the
/// maneuver, so a rate leaves no more than 5 m between two fixes at the pace it is chosen for; a
/// traveller who outpaces it is read past the 50 m mark, and told the maneuver late.
///
/// Both rates read the device as iOS reads a fitness activity, `CLActivityType.fitness`, and
/// neither lets iOS pause the updates on its own, since a traveller who stops at a junction is
/// still navigating.
enum LocationRate {
  /// Every fix the platform reads for a navigation, at any pace: on iOS at
  /// `kCLLocationAccuracyBestForNavigation` with no distance filter, and on Android a fix from the
  /// GPS provider every second, however far the traveller moved.
  ///
  /// The default.
  navigation,

  /// Fewer fixes, for a traveller on foot, spending less of the battery: on iOS at
  /// `kCLLocationAccuracyBest` with a distance filter of 5 m, and on Android a fix from the GPS
  /// provider every 2 seconds once the traveller moved 5 m.
  ///
  /// Android hands a fix on only once both have passed, so up to 2.5 m/s (9 km/h) the 5 m are
  /// what hold a fix back and two fixes stand 5 m apart; faster, the 2 seconds are, and two fixes
  /// stand farther apart than the 5 m a prompt's slack spans, which is why the rate is a
  /// walker's.
  walking,
}
