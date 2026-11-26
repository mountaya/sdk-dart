import '../contracts/geo_json_feature.dart';
import '../contracts/geo_json_feature_collection.dart';
import '../contracts/geocode_result.dart';
import 'feature_kind_property.dart';
import 'point_or_none.dart';

/// The fill of a geocoded place's marker.
const String placePointColor = '#f59f00';

/// [result]'s geocoded places drawn as GeoJSON (`geo.layers.data-geojson`),
/// one point feature each in its order, with no geometry for one whose point
/// names no place.
///
/// Each carries the properties `bounds`, `category`, `label`, `layer` and
/// `name`, `null` where the place states none, `mtyaColor` [placePointColor],
/// `mtyaIndex` and `mtyaKind` `place`.
GeoJsonFeatureCollection placesGeoJson(GeocodeResult result) =>
    GeoJsonFeatureCollection([
      for (final (index, place) in (result.places ?? const []).indexed)
        GeoJsonFeature(
          geometry: pointOrNone(place.point),
          properties: {
            'bounds': place.bounds,
            'category': place.category?.value,
            'label': place.label,
            'layer': place.layer?.value,
            'name': place.name,
            featureColorProperty: placePointColor,
            featureIndexProperty: index,
            featureKindProperty: 'place',
          },
        ),
    ]);
