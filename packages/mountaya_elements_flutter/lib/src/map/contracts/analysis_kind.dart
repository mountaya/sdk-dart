/// A kind of Data API result a map draws, each from a source of its own
/// through the layers its kind names, at its kind's rank
/// (`map.analysis.layers`), each named by [id] as the fixtures name it.
enum AnalysisKind {
  /// A routed itinerary between waypoints.
  directions('directions'),

  /// A set of suggested itineraries, the chosen one solid and the rest dashed.
  suggestions('suggestions'),

  /// The areas reached within each range of an origin.
  isochrones('isochrones'),

  /// The answer of a place search.
  places('places'),

  /// The costs between locations, drawn as connectors between them.
  matrix('matrix'),

  /// The answer of a points of interest query, one at a time.
  pois('pois');

  const AnalysisKind(this.id);

  /// The kind as the contract's fixtures and a result's id spell it.
  final String id;
}
