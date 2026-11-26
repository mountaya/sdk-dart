import 'package:meta/meta.dart';
// ignore: implementation_imports
import 'package:mountaya_geo/src/geodesy/rules/geo_equals.dart';

/// Where an edit's magnet places a point the pointer holds: the position the
/// point takes, and whether the magnet moved it onto a line.
///
/// A point the magnet leaves is the pointer's position as it was given, an
/// altitude included; one it moves is the position its projection reads
/// back, `[longitude, latitude]`.
@immutable
final class EditSnap {
  /// A point placed at [position], moved onto a line where [isSnapped].
  const EditSnap(this.position, {required this.isSnapped});

  /// The position the point takes.
  final List<double> position;

  /// Whether the magnet moved the point onto a line.
  final bool isSnapped;

  @override
  bool operator ==(Object other) =>
      other is EditSnap &&
      geoEquals(other.position, position) &&
      other.isSnapped == isSnapped;

  @override
  int get hashCode => Object.hash(geoHash(position), isSnapped);

  @override
  String toString() => 'EditSnap($position, isSnapped: $isSnapped)';
}
