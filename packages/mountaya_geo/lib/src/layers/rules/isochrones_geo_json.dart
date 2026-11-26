import '../contracts/geo_json_feature.dart';
import '../contracts/geo_json_feature_collection.dart';
import '../contracts/isochrones_result.dart';
import 'feature_kind_property.dart';
import 'isochrone_color.dart';

/// [result]'s bands drawn as GeoJSON (`geo.layers.data-geojson`), one polygon
/// feature each in the order the answer holds them, which is the order they
/// nest in, back to front.
///
/// Each carries the properties `area`, `center`, `reachFactor` and `value`,
/// `null` where the band states none, and `mtyaColor` ([isochroneColor] of its
/// place), `mtyaIndex` and `mtyaKind` `isochrone`.
GeoJsonFeatureCollection isochronesGeoJson(IsochronesResult result) =>
    GeoJsonFeatureCollection([
      for (final (index, band) in (result.isochrones ?? const []).indexed)
        GeoJsonFeature(
          geometry: band.geometry,
          properties: {
            'area': band.area,
            'center': band.center,
            'reachFactor': band.reachFactor,
            'value': band.value,
            featureColorProperty: isochroneColor(index),
            featureIndexProperty: index,
            featureKindProperty: 'isochrone',
          },
        ),
    ]);
