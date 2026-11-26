part of 'map_event.dart';

/// Where a hovering pointer ended a frame, with the features of an itinerary's
/// line and points under it, topmost first, and with none as it leaves the map
/// (`map.events.feature-hover`).
///
/// It is told only where a pointer hovers without pressing, a mouse, a trackpad
/// or a stylus, and never for a finger.
final class MapEventFeatureHover extends MapEvent {
  /// The pointer at [position] over [features].
  MapEventFeatureHover({
    required this.position,
    required List<QueriedFeature> features,
  }) : features = List.unmodifiable(features),
       super._();

  /// The place under the pointer, `[longitude, latitude]`.
  final List<double> position;

  /// The features of an itinerary's line and points under the pointer,
  /// topmost first.
  final List<QueriedFeature> features;

  @override
  bool operator ==(Object other) =>
      other is MapEventFeatureHover &&
      geoEquals(other.position, position) &&
      _sameFeatures(other.features, features);

  @override
  int get hashCode => Object.hash(geoHash(position), Object.hashAll(features));

  @override
  String toString() => 'FeaturesHovered($position, $features)';
}
