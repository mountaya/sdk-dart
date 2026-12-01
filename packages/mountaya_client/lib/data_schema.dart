// GENERATED FILE. DO NOT EDIT.
//
// Printed by `dart run tool/generate.dart` from `sdk/model.json` of
// mountaya/schemas, contract v0.10.0, model digest
// 4a5cea2609a33c4733e809e1cef3bc6ad90461551fbd4841d58989109c2890c2.
// Every name is the contract's, verbatim, its casing included, but an
// enum member's, which is its words in lowerCamelCase (SPEC.md section 3):
// a wrong shape is a defect in the contract's description, fixed there and
// printed again.

// ignore_for_file: non_constant_identifier_names, unintended_html_in_doc_comment

/// Every type the Data API sends or receives, named as the contract names it.
///
/// Import it under a prefix, `import 'package:mountaya_client/data_schema.dart'
/// as data_schema;`, and name a type `data_schema.<Type>`: many names exist on
/// more than one surface, not always with one shape, and some would shadow a
/// name `dart:core` publishes in every file that imported them bare.
library;

export 'src/generated/data/activity_slug.dart' show ActivitySlug;
export 'src/generated/data/analyze_geometry_input.dart'
    show AnalyzeGeometryInput;
export 'src/generated/data/analyze_geometry_result.dart'
    show AnalyzeGeometryResult;
export 'src/generated/data/aspect_octant.dart' show AspectOctant;
export 'src/generated/data/avoidance_outcome.dart' show AvoidanceOutcome;
export 'src/generated/data/buffered_area_input.dart' show BufferedAreaInput;
export 'src/generated/data/collection_count.dart' show CollectionCount;
export 'src/generated/data/collection_search_result.dart'
    show CollectionSearchResult;
export 'src/generated/data/collections_result.dart' show CollectionsResult;
export 'src/generated/data/directions_input.dart' show DirectionsInput;
export 'src/generated/data/directions_result.dart' show DirectionsResult;
export 'src/generated/data/directions_route.dart' show DirectionsRoute;
export 'src/generated/data/directions_step.dart' show DirectionsStep;
export 'src/generated/data/elevation_summary.dart' show ElevationSummary;
export 'src/generated/data/error_code.dart' show ErrorCode;
export 'src/generated/data/export_format.dart' show ExportFormat;
export 'src/generated/data/export_itinerary_input.dart'
    show ExportItineraryInput;
export 'src/generated/data/export_itinerary_result.dart'
    show ExportItineraryResult;
export 'src/generated/data/export_variant.dart' show ExportVariant;
export 'src/generated/data/geocode_input.dart' show GeocodeInput;
export 'src/generated/data/geocode_layer.dart' show GeocodeLayer;
export 'src/generated/data/geocode_result.dart' show GeocodeResult;
export 'src/generated/data/geometry_analysis.dart' show GeometryAnalysis;
export 'src/generated/data/isochrone.dart' show Isochrone;
export 'src/generated/data/isochrones_input.dart' show IsochronesInput;
export 'src/generated/data/isochrones_result.dart' show IsochronesResult;
export 'src/generated/data/itineraries_result.dart' show ItinerariesResult;
export 'src/generated/data/itinerary_input.dart' show ItineraryInput;
export 'src/generated/data/itinerary_result.dart' show ItineraryResult;
export 'src/generated/data/itinerary_search_result.dart'
    show ItinerarySearchResult;
export 'src/generated/data/itinerary_segment.dart' show ItinerarySegment;
export 'src/generated/data/itinerary_segment_group.dart'
    show ItinerarySegmentGroup;
export 'src/generated/data/itinerary_waypoint.dart' show ItineraryWaypoint;
export 'src/generated/data/language.dart' show Language;
export 'src/generated/data/maneuver_type.dart' show ManeuverType;
export 'src/generated/data/matched_field.dart' show MatchedField;
export 'src/generated/data/matrix_input.dart' show MatrixInput;
export 'src/generated/data/matrix_metric.dart' show MatrixMetric;
export 'src/generated/data/matrix_result.dart' show MatrixResult;
export 'src/generated/data/metric_range.dart' show MetricRange;
export 'src/generated/data/osm_ref.dart' show OSMRef;
export 'src/generated/data/osm_tag.dart' show OSMTag;
export 'src/generated/data/osm_type.dart' show OSMType;
export 'src/generated/data/pkey_scope.dart' show PkeyScope;
export 'src/generated/data/place.dart' show Place;
export 'src/generated/data/place_categories_input.dart'
    show PlaceCategoriesInput;
export 'src/generated/data/place_category.dart' show PlaceCategory;
export 'src/generated/data/poi.dart' show POI;
export 'src/generated/data/poi_category.dart' show POICategory;
export 'src/generated/data/pois_input.dart' show PoisInput;
export 'src/generated/data/pois_result.dart' show PoisResult;
export 'src/generated/data/range_type.dart' show RangeType;
export 'src/generated/data/reverse_geocode_input.dart' show ReverseGeocodeInput;
export 'src/generated/data/reverse_geocode_result.dart'
    show ReverseGeocodeResult;
export 'src/generated/data/road_access_restriction_info.dart'
    show RoadAccessRestrictionInfo;
export 'src/generated/data/road_access_restriction_type.dart'
    show RoadAccessRestrictionType;
export 'src/generated/data/route_advisories.dart' show RouteAdvisories;
export 'src/generated/data/route_hazard.dart' show RouteHazard;
export 'src/generated/data/search_input.dart' show SearchInput;
export 'src/generated/data/search_result.dart' show SearchResult;
export 'src/generated/data/search_target.dart' show SearchTarget;
export 'src/generated/data/search_target_error.dart' show SearchTargetError;
export 'src/generated/data/search_targets.dart' show SearchTargets;
export 'src/generated/data/search_targets_input.dart' show SearchTargetsInput;
export 'src/generated/data/slope_info.dart' show SlopeInfo;
export 'src/generated/data/speed_info.dart' show SpeedInfo;
export 'src/generated/data/steepness_band.dart' show SteepnessBand;
export 'src/generated/data/suggestion_route.dart' show SuggestionRoute;
export 'src/generated/data/suggestion_seeds_input.dart'
    show SuggestionSeedsInput;
export 'src/generated/data/suggestions_input.dart' show SuggestionsInput;
export 'src/generated/data/suggestions_result.dart' show SuggestionsResult;
export 'src/generated/data/surface_info.dart' show SurfaceInfo;
export 'src/generated/data/surface_type.dart' show SurfaceType;
export 'src/generated/data/terrain_grid_input.dart' show TerrainGridInput;
export 'src/generated/data/terrain_grid_result.dart' show TerrainGridResult;
export 'src/generated/data/terrain_profile_input.dart' show TerrainProfileInput;
export 'src/generated/data/terrain_profile_result.dart'
    show TerrainProfileResult;
export 'src/generated/data/terrain_sample.dart' show TerrainSample;
export 'src/generated/data/terrain_samples_input.dart' show TerrainSamplesInput;
export 'src/generated/data/terrain_samples_result.dart'
    show TerrainSamplesResult;
export 'src/generated/data/tollway_info.dart' show TollwayInfo;
export 'src/generated/data/tollway_type.dart' show TollwayType;
export 'src/generated/data/trail_difficulty_info.dart' show TrailDifficultyInfo;
export 'src/generated/data/trail_difficulty_type.dart' show TrailDifficultyType;
export 'src/generated/data/way.dart' show Way;
export 'src/generated/data/way_type.dart' show WayType;
export 'src/generated/data/way_type_info.dart' show WayTypeInfo;
export 'src/generated/data/waypoint_amenity.dart' show WaypointAmenity;
export 'src/generated/data/waypoint_contact.dart' show WaypointContact;
export 'src/generated/data/waypoint_link.dart' show WaypointLink;
export 'src/generated/data/waypoint_media.dart' show WaypointMedia;
export 'src/generated/data/waypoint_photo.dart' show WaypointPhoto;
export 'src/generated/data/waypoint_property.dart' show WaypointProperty;
export 'src/generated/data/waypoint_property_format.dart'
    show WaypointPropertyFormat;
export 'src/generated/data/waypoint_timing.dart' show WaypointTiming;
export 'src/generated/data/ways_result.dart' show WaysResult;
export 'src/generated/data/zone_level.dart' show ZoneLevel;
export 'src/generated/data/zone_mode.dart' show ZoneMode;
export 'src/generated/data/zone_search_result.dart' show ZoneSearchResult;
export 'src/generated/data/zones_result.dart' show ZonesResult;
