import '../contracts/geo_json_feature.dart';
import '../contracts/geo_json_feature_collection.dart';
import '../contracts/pois_result.dart';
import 'feature_kind_property.dart';
import 'point_or_none.dart';

/// The fill of a point of interest's marker.
const String poiResultPointColor = '#1c7ed6';

/// [result]'s points of interest drawn as GeoJSON
/// (`geo.layers.data-geojson`), one point feature each in its order, with no
/// geometry for one whose point names no place.
///
/// Each carries the properties `category`, `distanceMeters`, `elevation` and
/// `name`, `null` where the point states none, `mtyaColor`
/// [poiResultPointColor], `mtyaIndex` and `mtyaKind` `poi`.
GeoJsonFeatureCollection poisGeoJson(PoisResult result) =>
    GeoJsonFeatureCollection([
      for (final (index, poi) in (result.pois ?? const []).indexed)
        GeoJsonFeature(
          geometry: pointOrNone(poi.point),
          properties: {
            'category': poi.category?.value,
            'distanceMeters': poi.distanceMeters,
            'elevation': poi.elevation,
            'name': poi.name,
            featureColorProperty: poiResultPointColor,
            featureIndexProperty: index,
            featureKindProperty: 'poi',
          },
        ),
    ]);
