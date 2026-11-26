import 'package:mountaya_client/rest_schema.dart' as rest_schema;

import '../contracts/amenity_stack.dart';
import '../contracts/curve_pin.dart';

/// How many badges a stack shows before it counts the rest, where its caller
/// names no other, the `defaultMax` `geo/profile-amenity-stacks.json`
/// declares: four and a count, narrow enough that two checkpoints a kilometer
/// apart do not touch.
const double defaultAmenityStackMax = 4;

/// A count past any list of services, for a maximum of no finite size.
const int _unbounded = 0x7fffffff;

/// The stack of services above each of [pins] whose place offers any, in the
/// order the pins are given (`geo.profile.amenity-stacks`).
///
/// The services stack in the order the place states them. The first ones up
/// to [max] are shown, [max] rounded down, none shown below zero or for a
/// maximum that is no number, and the rest are counted. Every service is named
/// in the stack's one label, the counted ones included, so a reader hears the
/// whole list once. A place that offers no service takes no stack.
List<AmenityStack> amenityStacks(
  List<CurvePin> pins, {
  double max = defaultAmenityStackMax,
}) {
  // `max >= 0` is false for NaN, which shows none, and a maximum of no
  // finite size shows every service.
  final shownCount = !(max >= 0)
      ? 0
      : max.isFinite
      ? max.floor()
      : _unbounded;
  return [
    for (final pin in pins)
      if (pin.place.details?.amenities
          case final List<rest_schema.WaypointAmenity> services
          when services.isNotEmpty)
        _stack(pin, services, shownCount),
  ];
}

AmenityStack _stack(
  CurvePin pin,
  List<rest_schema.WaypointAmenity> services,
  int shownCount,
) {
  final shown = services.take(shownCount).toList();
  return AmenityStack(
    pin: pin,
    shown: shown,
    counted: services.length - shown.length,
    named: List.unmodifiable(services),
  );
}
