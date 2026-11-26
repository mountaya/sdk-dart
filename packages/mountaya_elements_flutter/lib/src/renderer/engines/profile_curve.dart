import 'dart:typed_data';
import 'dart:ui';

import 'package:mountaya_geo/mountaya_geo.dart';

import '../rules/plot_path.dart';

/// The curve a profile's chart draws of a window of one series: the area
/// under the curve and its line in the profile's 100-unit square, and the
/// scrub's columns over the window, each built once and kept for the series,
/// its domain and its window, so a frame a scrub or a cursor move draws
/// builds neither again.
///
/// [of] answers the curve of a series over a domain and a window, kept for
/// as long as the series is and built again only for another domain or
/// window; [scaled] answers its two paths stretched over a box, kept for the
/// last box asked; and [scrubColumns] the sample each of the window's
/// columns stands for, read once.
final class ProfileCurve {
  ProfileCurve._(this.series, this.domain, this.window, this._area, this._line);

  /// The curve of [series] over [window] on [domain], in the 100-unit square.
  factory ProfileCurve._build(
    ElevationSeries series,
    ElevationDomain domain,
    ProfileRange window,
  ) {
    const unit = Size(profileViewBox, profileViewBox);
    return ProfileCurve._(
      series,
      domain,
      window,
      plotPath(profileAreaPath(series, domain, window), unit),
      plotLine(profilePolyline(series, domain, window), unit),
    );
  }

  static final Expando<ProfileCurve> _curves = Expando('ProfileCurve');

  /// The curve of [series] over [window] on [domain]: the one kept for the
  /// series where it was built for the same domain and window, else one
  /// built now and kept in its place.
  static ProfileCurve of(
    ElevationSeries series,
    ElevationDomain domain,
    ProfileRange window,
  ) {
    if (_curves[series] case final held?
        when held.domain == domain && held.window == window) {
      return held;
    }
    return _curves[series] = ProfileCurve._build(series, domain, window);
  }

  /// The series drawn.
  final ElevationSeries series;

  /// The elevation the curve spans, floor to ceiling.
  final ElevationDomain domain;

  /// The stretch of the itinerary the curve is drawn over.
  final ProfileRange window;

  final Path _area;
  final Path _line;
  Size? _box;
  ({Path area, Path line})? _scaled;
  List<int?>? _columns;

  /// The area under the curve and its line stretched over a box of [size],
  /// built again only for another size.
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

  /// The sample each of the window's scrub columns stands for, Geo's
  /// `scrubGrid`, read the first time it is asked for.
  List<int?> get scrubColumns => _columns ??= scrubGrid(series.points, window);
}
