part of 'map_event.dart';

/// A tap that landed on features the map drew, told after its [MapEventTap],
/// with every such feature topmost first, as `MapEngine.featuresAt` answers
/// them.
final class MapEventFeatureTap extends MapEvent {
  /// The tap at [position] on [features].
  MapEventFeatureTap({
    required this.position,
    required List<QueriedFeature> features,
  }) : features = List.unmodifiable(features),
       super._();

  /// The place tapped, `[longitude, latitude]`.
  final List<double> position;

  /// The features the tap landed on, topmost first.
  final List<QueriedFeature> features;

  @override
  bool operator ==(Object other) =>
      other is MapEventFeatureTap &&
      geoEquals(other.position, position) &&
      _sameFeatures(other.features, features);

  @override
  int get hashCode => Object.hash(geoHash(position), Object.hashAll(features));

  @override
  String toString() => 'FeaturesTapped($position, $features)';
}

bool _sameFeatures(List<QueriedFeature> a, List<QueriedFeature> b) {
  if (a.length != b.length) return false;
  for (var index = 0; index < a.length; index += 1) {
    if (a[index] != b[index]) return false;
  }
  return true;
}
