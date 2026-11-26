/// What a locate control shows (`geo.controls.geolocate-state`): whether a
/// fix it asked for is still out, whether location stands refused, and whether
/// a press has a map to ask.
///
/// Two are equal where every flag is.
final class GeolocateControlState {
  /// A state of the three flags, each false unless stated.
  const GeolocateControlState({
    this.isBusy = false,
    this.isBlocked = false,
    this.isLive = false,
  });

  /// Whether a fix the control asked for is still out: from a press until
  /// every fix it asked for settles, whatever map it stands over meanwhile.
  final bool isBusy;

  /// Whether the control says location is blocked: while the latest read of
  /// the standing permission, through the map it stands over, answers refused.
  final bool isBlocked;

  /// Whether a press has a map to ask, which no refusal changes.
  final bool isLive;

  @override
  bool operator ==(Object other) =>
      other is GeolocateControlState &&
      other.isBusy == isBusy &&
      other.isBlocked == isBlocked &&
      other.isLive == isLive;

  @override
  int get hashCode => Object.hash(isBusy, isBlocked, isLive);

  @override
  String toString() =>
      'GeolocateControlState(isBusy: $isBusy, isBlocked: $isBlocked, '
      'isLive: $isLive)';
}
