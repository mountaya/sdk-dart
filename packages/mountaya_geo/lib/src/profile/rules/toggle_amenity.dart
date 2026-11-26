import 'package:mountaya_client/rest_schema.dart' as rest_schema;

/// The services [picked] after a reader presses the chip of [amenity]
/// (`geo.profile.amenity-filter`): taken out of the choice where it was
/// picked, every time it was listed, and added at its end where it was not.
List<rest_schema.WaypointAmenity> toggleAmenity(
  List<rest_schema.WaypointAmenity> picked,
  rest_schema.WaypointAmenity amenity,
) => picked.contains(amenity)
    ? [
        for (final service in picked)
          if (service != amenity) service,
      ]
    : [...picked, amenity];
