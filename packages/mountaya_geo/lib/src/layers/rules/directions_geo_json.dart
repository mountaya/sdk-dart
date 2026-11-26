import '../contracts/directions_result.dart';
import '../contracts/geo_json_feature.dart';
import '../contracts/geo_json_feature_collection.dart';
import 'feature_kind_property.dart';

/// Each route [result] answers drawn as GeoJSON (`geo.layers.data-geojson`),
/// one line feature each in its order.
///
/// Each carries the properties `distance`, `duration` and `summary`, `null`
/// where the route states none, `mtyaIndex` and `mtyaKind` `directions`.
GeoJsonFeatureCollection directionsGeoJson(DirectionsResult result) =>
    GeoJsonFeatureCollection([
      for (final (index, route) in (result.routes ?? const []).indexed)
        GeoJsonFeature(
          geometry: route.geometry,
          properties: {
            'distance': route.distance,
            'duration': route.duration,
            'summary': route.summary,
            featureIndexProperty: index,
            featureKindProperty: 'directions',
          },
        ),
    ]);
