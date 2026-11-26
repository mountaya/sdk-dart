/// One part an `ItineraryProfile` draws beside its curve and its stat strip, which it always
/// draws.
///
/// A profile draws the set of parts it is handed: each part is off until named, but the
/// amenities, which the itinerary's data switch on, so [standard] holds them alone.
enum ProfilePart {
  /// Each pinned place's services stacked above its pin.
  amenities,

  /// A chip under the chart for each leg, stating its length and climb.
  sections,

  /// A card at the cursor stating what it stands on, the stat strip then stating the itinerary's
  /// own figures.
  tooltip,

  /// The whole itinerary drawn under the chart with the window drawn marked on it, whose handles a
  /// reader drags to zoom.
  navigator,

  /// The chart labelled at its floor, its middle and its ceiling.
  elevationAxis,

  /// The distance labelled under the chart, with the names of the places that divide the
  /// itinerary, a crowded name left out.
  distanceAxis;

  /// What a profile draws where the app names nothing: the amenities.
  static const Set<ProfilePart> standard = {ProfilePart.amenities};
}
