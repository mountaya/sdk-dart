import '../contracts/geo_json_feature.dart';
import '../contracts/geo_json_feature_collection.dart';
import '../contracts/suggestions_result.dart';
import 'feature_kind_property.dart';

/// The colour the chosen suggested itinerary draws in.
const String suggestionChosenColor = '#2b8a3e';

/// The colour a suggested itinerary not chosen draws in, the neutral one an
/// unconfirmed draft takes.
const String suggestionAlternativeColor = '#868e96';

/// [result]'s suggested itineraries drawn as GeoJSON
/// (`geo.layers.data-geojson`), one line feature each in the order the answer
/// holds them, best first.
///
/// Each carries the properties `chosen`, `distance`, `duration`, `seed` and
/// `summary`, `mtyaColor` [suggestionChosenColor] for the one at [chosen] and
/// [suggestionAlternativeColor] for every other, `mtyaIndex` and `mtyaKind`
/// `suggestion`. The first is chosen unless [chosen] names another, so a
/// reader's pick redraws by its place rather than by reordering the answer,
/// and every one is an alternative where [chosen] is no candidate's place.
GeoJsonFeatureCollection suggestionsGeoJson(
  SuggestionsResult result, {
  int chosen = 0,
}) => GeoJsonFeatureCollection([
  for (final (index, route) in (result.routes ?? const []).indexed)
    GeoJsonFeature(
      geometry: route.geometry,
      properties: {
        'chosen': index == chosen,
        'distance': route.distance,
        'duration': route.duration,
        'seed': route.seed,
        'summary': route.summary,
        featureColorProperty: index == chosen
            ? suggestionChosenColor
            : suggestionAlternativeColor,
        featureIndexProperty: index,
        featureKindProperty: 'suggestion',
      },
    ),
]);
