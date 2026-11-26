import 'package:meta/meta.dart';

/// What a pointer over a drawn itinerary is over
/// (`geo.layers.hovered-itinerary`): a leg, a place, both or neither, each
/// `null` where no feature under the pointer names one.
///
/// Two are equal where both ids are.
@immutable
final class HoveredItinerary {
  /// A pointer over the leg [segmentId] and the place [waypointId], each
  /// `null` for none.
  const HoveredItinerary({this.segmentId, this.waypointId});

  /// The id of the first leg the features under the pointer name, topmost
  /// first, or `null` where it is over none.
  final String? segmentId;

  /// The id of the first place the features under the pointer name, topmost
  /// first, or `null` where it is over none.
  final String? waypointId;

  @override
  bool operator ==(Object other) =>
      other is HoveredItinerary &&
      other.segmentId == segmentId &&
      other.waypointId == waypointId;

  @override
  int get hashCode => Object.hash(segmentId, waypointId);

  @override
  String toString() =>
      'HoveredItinerary(segmentId: $segmentId, waypointId: $waypointId)';
}
