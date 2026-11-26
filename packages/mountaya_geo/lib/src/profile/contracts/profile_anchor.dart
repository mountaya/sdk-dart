/// What a profile's elevation scale is measured from (`geo.profile.domain`).
///
/// The set is the contract's own and closed.
enum ProfileAnchor {
  /// An anchor that frames the itinerary's own extent, whatever window is
  /// drawn, so a zoomed curve keeps the height it had.
  route('route'),

  /// An anchor that frames the itinerary's extent and then moves the floor to
  /// zero, its ceiling kept, so two itineraries drawn side by side are
  /// comparable.
  seaLevel('sea-level'),

  /// An anchor that frames the stretch the window drawn holds, so zooming into
  /// a section rescales to its own relief.
  window('window');

  const ProfileAnchor(this.id);

  /// The anchor as `geo/profile-domain.json` spells it, `sea-level`.
  final String id;
}
