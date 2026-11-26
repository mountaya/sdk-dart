import 'package:mountaya_client/rest_schema.dart' as rest_schema;

/// The namespace an amenity's glyph name opens with, so an amenity never shares
/// a name with an icon.
const String amenityGlyphPrefix = 'amenity-';

/// Every amenity the contract lets a waypoint state, spelled as the wire
/// spells it, in the order a picker or a legend walks them: sustenance first,
/// then care, comfort, logistics, shelter and the place itself.
const List<rest_schema.WaypointAmenity> waypointAmenities = [
  rest_schema.WaypointAmenity.water,
  rest_schema.WaypointAmenity.drinks,
  rest_schema.WaypointAmenity.food,
  rest_schema.WaypointAmenity.hotMeal,
  rest_schema.WaypointAmenity.snacks,
  rest_schema.WaypointAmenity.medical,
  rest_schema.WaypointAmenity.firstAid,
  rest_schema.WaypointAmenity.toilets,
  rest_schema.WaypointAmenity.showers,
  rest_schema.WaypointAmenity.dropBag,
  rest_schema.WaypointAmenity.luggageStorage,
  rest_schema.WaypointAmenity.assistance,
  rest_schema.WaypointAmenity.restArea,
  rest_schema.WaypointAmenity.accommodation,
  rest_schema.WaypointAmenity.shelter,
  rest_schema.WaypointAmenity.camping,
  rest_schema.WaypointAmenity.picnic,
  rest_schema.WaypointAmenity.shop,
  rest_schema.WaypointAmenity.parking,
  rest_schema.WaypointAmenity.shuttle,
  rest_schema.WaypointAmenity.publicTransport,
  rest_schema.WaypointAmenity.cableCar,
  rest_schema.WaypointAmenity.powerCharging,
  rest_schema.WaypointAmenity.wifi,
  rest_schema.WaypointAmenity.mobileSignal,
  rest_schema.WaypointAmenity.waste,
  rest_schema.WaypointAmenity.petFriendly,
  rest_schema.WaypointAmenity.wheelchairAccess,
  rest_schema.WaypointAmenity.viewpoint,
  rest_schema.WaypointAmenity.timingCheckpoint,
];

/// The name of the glyph a badge for [amenity], spelled as the wire spells it,
/// is drawn with: `amenity-` then the amenity, so `water` is `amenity-water`
/// (`geo.icons.resolution`).
///
/// An amenity this build does not know is named the same way, and an icon set
/// either answers the name or falls back.
String amenityGlyph(rest_schema.WaypointAmenity amenity) =>
    '$amenityGlyphPrefix$amenity';
