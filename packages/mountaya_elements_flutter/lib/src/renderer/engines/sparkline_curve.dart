import 'dart:typed_data';
import 'dart:ui';

import 'package:mountaya_geo/mountaya_geo.dart';

import '../rules/plot_path.dart';

/// The curve a sparkline draws of one series: its domain, and the area under the curve and its
/// line in the profile's 100-unit square, built once per series and shared by every sparkline
/// drawing that series, so a table whose rows all draw their itinerary's curve builds it once
/// rather than once per row and per paint.
///
/// [of] answers the curve of a series, kept for as long as the series is, and [scaled] the two
/// paths stretched over a box, kept for the last box asked, which is every row's in a table.
final class SparklineCurve {
  SparklineCurve._(this.series, this.domain, this._area, this._line);

  /// The curve of [series] in the 100-unit square, on the profile's own scale.
  factory SparklineCurve._build(ElevationSeries series) {
    final domain = profileDomain(series);
    const unit = Size(profileViewBox, profileViewBox);
    return SparklineCurve._(
      series,
      domain,
      plotPath(profileAreaPath(series, domain), unit),
      plotLine(profilePolyline(series, domain), unit),
    );
  }

  static final Expando<SparklineCurve> _curves = Expando('SparklineCurve');

  /// The curve of [series], built the first time it is asked for.
  static SparklineCurve of(ElevationSeries series) =>
      _curves[series] ??= SparklineCurve._build(series);

  /// The series drawn.
  final ElevationSeries series;

  /// The elevation the curve spans, floor to ceiling, the profile's own scale.
  final ElevationDomain domain;

  final Path _area;
  final Path _line;
  Size? _box;
  ({Path area, Path line})? _scaled;

  /// The area under the curve and its line stretched over a box of [size], built again only for
  /// another size.
  ({Path area, Path line}) scaled(Size size) {
    if (_scaled case final held? when _box == size) return held;
    final matrix = Float64List.fromList([
      size.width / profileViewBox, 0, 0, 0, //
      0, size.height / profileViewBox, 0, 0, //
      0, 0, 1, 0, //
      0, 0, 0, 1, //
    ]);
    _box = size;
    return _scaled = (
      area: _area.transform(matrix),
      line: _line.transform(matrix),
    );
  }
}
