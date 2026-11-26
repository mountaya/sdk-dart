/// The property naming what a drawn Data API feature is: `isochrone`,
/// `suggestion`, `matrix-connector` (`geo.layers.data-geojson`).
const String featureKindProperty = 'mtyaKind';

/// The property holding a drawn feature's place in the answer it came from.
const String featureIndexProperty = 'mtyaIndex';

/// The property holding the colour a drawn feature paints in, where its kind
/// is coloured.
const String featureColorProperty = 'mtyaColor';

/// The property holding the width a matrix connector draws at, in pixels.
const String featureWidthProperty = 'mtyaWidth';
