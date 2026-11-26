import 'package:meta/meta.dart';

import '../../geodesy/rules/geo_equals.dart';

/// How coarsely a profile's elevation domain is rounded outward, by its span:
/// to a multiple of [stepMeters] where the widened span is at most
/// [uptoSpanMeters], and past every bounded step, the last
/// (`geo.profile.domain`).
///
/// Two are equal where they hold the same numbers, as every Geo value
/// compares.
@immutable
final class DomainRoundingStep {
  /// A step of [stepMeters] for spans up to [uptoSpanMeters].
  const DomainRoundingStep({
    required this.stepMeters,
    required this.uptoSpanMeters,
  });

  /// The multiple the domain's ends are rounded outward to.
  final double stepMeters;

  /// The widest span this step rounds, `null` for the step past every other.
  final double? uptoSpanMeters;

  @override
  bool operator ==(Object other) =>
      other is DomainRoundingStep &&
      geoEquals(other.stepMeters, stepMeters) &&
      geoEquals(other.uptoSpanMeters, uptoSpanMeters);

  @override
  int get hashCode => Object.hash(geoHash(stepMeters), geoHash(uptoSpanMeters));

  @override
  String toString() => 'DomainRoundingStep($stepMeters, $uptoSpanMeters)';
}
