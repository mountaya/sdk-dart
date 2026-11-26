import 'package:meta/meta.dart';
import 'package:mountaya_client/rest_schema.dart' as rest_schema;

import 'readout_measure.dart';

/// How a vector overlay's band is written in a readout (`geo.readout.rows`):
/// the [measure] its value is in, the [scale] its value is multiplied by to
/// reach that measure's unit, and the travel-rate form a speed is written at
/// whatever the reader's, [pace], or `null` for the reader's.
///
/// Two are equal where every member is.
@immutable
final class ReadoutBand {
  /// A band written in [measure], scaled by [scale], at [pace].
  const ReadoutBand({required this.measure, this.scale = 1, this.pace});

  /// The measure the band is written in.
  final ReadoutMeasure measure;

  /// What the band's value is multiplied by to reach the measure's unit: a
  /// snow depth given in meters is written in centimeters, 100.
  final double scale;

  /// The travel-rate form a speed is written at, or `null` for the reader's.
  final rest_schema.UnitPace? pace;

  @override
  bool operator ==(Object other) =>
      other is ReadoutBand &&
      other.measure == measure &&
      other.scale == scale &&
      other.pace == pace;

  @override
  int get hashCode => Object.hash(measure, scale, pace);

  @override
  String toString() =>
      'ReadoutBand(measure: $measure, scale: $scale, pace: $pace)';
}
