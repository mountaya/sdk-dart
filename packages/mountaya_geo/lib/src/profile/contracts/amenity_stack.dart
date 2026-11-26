import 'package:meta/meta.dart';
import 'package:mountaya_client/rest_schema.dart' as rest_schema;

import '../../geodesy/rules/geo_equals.dart';
import 'curve_pin.dart';

/// The services a pinned place offers, stacked above its pin on a profile
/// (`geo.profile.amenity-stacks`): the pin, the services drawn as badges, how
/// many follow them as one count, and every service the place offers, the one
/// label the stack is read by.
///
/// Two are equal where they stand over one pin with the same services, as
/// every Geo value compares.
@immutable
final class AmenityStack {
  /// The stack above [pin], showing [shown] and counting [counted] of
  /// [named].
  const AmenityStack({
    required this.pin,
    required this.shown,
    required this.counted,
    required this.named,
  });

  /// The pin the stack stands above.
  final CurvePin pin;

  /// The services drawn as badges, the first ones in the order the place
  /// states them.
  final List<rest_schema.WaypointAmenity> shown;

  /// How many services follow the ones shown, drawn as one count.
  final int counted;

  /// Every service the place offers, in its order.
  final List<rest_schema.WaypointAmenity> named;

  @override
  bool operator ==(Object other) =>
      other is AmenityStack &&
      other.pin == pin &&
      geoEquals(other.shown, shown) &&
      other.counted == counted &&
      geoEquals(other.named, named);

  @override
  int get hashCode => Object.hash(pin, geoHash(shown), counted, geoHash(named));

  @override
  String toString() =>
      'AmenityStack(${pin.key}, shown: $shown, counted: $counted, '
      'named: $named)';
}
