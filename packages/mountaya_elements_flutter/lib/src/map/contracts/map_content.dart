import 'package:meta/meta.dart';

import 'content_slot.dart';

/// What one slot of a map draws: the sources and the layers of the
/// specification it asked for, in the order the specification lists them,
/// and the restricted-stretch layers the map draws of its own beside an
/// itinerary line (`map.road-access.layers`).
///
/// A map holds its contents in the order each slot was first asked for,
/// which is the order the concepts they draw are named in
/// (`map.layers.keys`).
@immutable
final class MapContent {
  /// What [slot] draws.
  const MapContent(
    this.slot, {
    required this.sourceIds,
    required this.layerIds,
    this.restrictionLayerIds = const [],
  });

  /// The slot that drew it.
  final ContentSlot slot;

  /// The id of every source it drew, in the order the specification lists
  /// them.
  final List<String> sourceIds;

  /// The id of every layer the specification declares, in the order it lists
  /// them.
  final List<String> layerIds;

  /// The id of every restricted-stretch layer the map drew beside the
  /// specification's itinerary lines, the stripes then the icons of each
  /// source.
  final List<String> restrictionLayerIds;

  @override
  String toString() =>
      'MapContent($slot, sources: $sourceIds, layers: $layerIds, '
      'restrictions: $restrictionLayerIds)';
}
