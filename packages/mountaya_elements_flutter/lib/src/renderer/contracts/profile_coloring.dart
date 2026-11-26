import 'package:meta/meta.dart';
import 'package:mountaya_geo/mountaya_geo.dart';
// ignore: implementation_imports
import 'package:mountaya_geo/src/geodesy/rules/geo_equals.dart';

/// How an `ItineraryProfile` paints its curve and the area under it: in the accent alone, in
/// stretches the app coloured, by the itinerary's own steepness, or in stretches the app
/// classified, whose word the cursor's readout names.
///
/// Two are equal where they are one coloring of the same stretches.
@immutable
final class ProfileColoring {
  /// The whole curve in the accent.
  const ProfileColoring.plain()
    : stretches = const [],
      buckets = const [],
      classes = const [],
      _kind = _Kind.plain;

  /// Each of [stretches] in its colour, ground no stretch covers in the accent.
  const ProfileColoring.stretches(this.stretches)
    : buckets = const [],
      classes = const [],
      _kind = _Kind.stretches;

  /// The itinerary's own steepness, bucketed by [buckets], each named by the scope's
  /// `profile.slope` word for its key.
  const ProfileColoring.slope([this.buckets = slopeBuckets])
    : stretches = const [],
      classes = const [],
      _kind = _Kind.slope;

  /// [classes], stretches the app classified, each named by its own word.
  const ProfileColoring.classes(this.classes)
    : stretches = const [],
      buckets = const [],
      _kind = _Kind.classes;

  /// The coloured stretches of [ProfileColoring.stretches], empty for any other coloring.
  final List<CurveColor> stretches;

  /// The buckets of [ProfileColoring.slope], empty for any other coloring.
  final List<SlopeBucket> buckets;

  /// The classified stretches of [ProfileColoring.classes], empty for any other coloring.
  final List<ProfileClass> classes;

  final _Kind _kind;

  /// The stretches the curve of [series] is classified into, which the cursor's readout names,
  /// each slope's named by [word] reading its key.
  @internal
  List<ProfileClass> classify(
    ElevationSeries series,
    String Function(String path) word,
  ) => switch (_kind) {
    _Kind.plain || _Kind.stretches => const [],
    _Kind.classes => classes,
    _Kind.slope => [
      for (final stretch in slopeStretches(series.points, buckets: buckets))
        ProfileClass(
          from: stretch.from,
          to: stretch.to,
          color: stretch.color,
          label: word('profile.slope.${stretch.label}'),
        ),
    ],
  };

  /// The stretches the curve is painted in, read from the [classified] ones where the coloring
  /// classifies.
  @internal
  List<CurveColor> painted(List<ProfileClass> classified) => switch (_kind) {
    _Kind.stretches => stretches,
    _ => [
      for (final stretch in classified)
        CurveColor(from: stretch.from, to: stretch.to, color: stretch.color),
    ],
  };

  @override
  bool operator ==(Object other) =>
      other is ProfileColoring &&
      other._kind == _kind &&
      geoEquals(other.stretches, stretches) &&
      geoEquals(other.buckets, buckets) &&
      geoEquals(other.classes, classes);

  @override
  int get hashCode => Object.hash(
    _kind,
    geoHash(stretches),
    geoHash(buckets),
    geoHash(classes),
  );

  @override
  String toString() => 'ProfileColoring.${_kind.name}';
}

/// Which of the four colorings a [ProfileColoring] is.
enum _Kind { plain, stretches, slope, classes }
