import 'package:mountaya_client/mountaya_client.dart' show GeoJsonGeometry;

import 'geometry_slot.dart';

/// The map whose emphasis slot an element lights the leg a reader points at on
/// (`map.profile.emphasis`): the slot calls a map answers.
///
/// `MapEngine` is one; a map of an app's own, or a test's double recording what
/// an element writes, is another.
abstract interface class LegEmphasisTarget {
  /// Draws [geometry] in [slot], in [color], the slot's own where it is
  /// `null`, or takes the slot down where [geometry] is `null`.
  void setGeometry(
    GeoJsonGeometry? geometry,
    GeometrySlot slot, {
    String? color,
  });

  /// Takes [slot] down, giving it back its own colour.
  void clearGeometry(GeometrySlot slot);
}
