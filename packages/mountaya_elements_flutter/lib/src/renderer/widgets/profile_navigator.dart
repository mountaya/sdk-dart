import 'package:flutter/widgets.dart';
import 'package:mountaya_geo/mountaya_geo.dart';

import '../rules/plot_path.dart';
import '../rules/token_color.dart';
import 'mountaya_scope.dart';

/// How far from a handle, in logical pixels, a drag grabs it rather than the whole window.
const double _grabReach = 22;

/// The strip under a profile's chart showing the whole itinerary, the window drawn marked on it
/// and the rest veiled: a reader drags either handle to move that end of the window, or the
/// window itself to move it whole, and each move is the window Geo's `movedWindow` leaves, held
/// to the itinerary and to the narrowest window.
///
/// An edge moves to the distance a column of the strip stands for, never snapped to a sample.
/// Each handle is adjustable by assistive technologies, a step Geo's `navigatorStep`, a twentieth
/// of the itinerary, each adjustment the window Geo's `adjustedWindow` leaves. A navigator not
/// [enabled] is neither dragged nor adjusted.
final class ProfileNavigator extends StatefulWidget {
  /// A strip over [series] on [domain], marking [window] and handing each move to
  /// [onWindowChanged].
  const ProfileNavigator({
    super.key,
    required this.series,
    required this.domain,
    required this.window,
    required this.words,
    required this.onWindowChanged,
    this.enabled = true,
  });

  /// The whole itinerary, as Geo reads it for its profile.
  final ElevationSeries series;

  /// The elevation the strip spans, the whole itinerary's.
  final ElevationDomain domain;

  /// The window the chart above draws.
  final ProfileRange window;

  /// The word at a path, the host's where it names one.
  final String Function(String path) words;

  /// Whether the window may be dragged and adjusted.
  final bool enabled;

  /// Called with each window a drag or an adjustment leaves.
  final ValueChanged<ProfileRange> onWindowChanged;

  @override
  State<ProfileNavigator> createState() => _ProfileNavigatorState();
}

final class _ProfileNavigatorState extends State<ProfileNavigator> {
  /// The drag in progress: the part it grabbed, the window it grabbed, and where it started.
  ({ProfileWindowPart part, ProfileRange window, double from})? _grab;

  double get _total => widget.series.totalDistance;

  double _across(double meters, double width) =>
      profileX(meters, _total) / profileViewBox * width;

  /// The distance the column of the strip under [x] stands for, a point past the strip read as
  /// its last column.
  double _distanceAt(double x, double width) {
    final column = (x / width * profileScrubColumns).floor().clamp(
      0,
      profileScrubColumns - 1,
    );
    return scrubDistance(column, ProfileRange(from: 0, to: _total));
  }

  void _start(double x, double width) {
    final start = _across(widget.window.from, width);
    final end = _across(widget.window.to, width);
    final part = (x - start).abs() <= _grabReach
        ? ProfileWindowPart.start
        : (x - end).abs() <= _grabReach
        ? ProfileWindowPart.end
        : ProfileWindowPart.whole;
    _grab = (part: part, window: widget.window, from: x);
  }

  void _move(double x, double width) {
    final grab = _grab;
    if (grab == null || width <= 0) return;
    widget.onWindowChanged(
      movedWindow(
        grab.window,
        grab.part,
        grabbedAt: _distanceAt(grab.from, width),
        at: _distanceAt(x, width),
        totalDistance: _total,
      ),
    );
  }

  /// The window an adjustment of [by] meters at the start, or at the end, leaves.
  ProfileRange _adjusted({required bool isStart, required double by}) =>
      adjustedWindow(
        widget.window,
        isStart: isStart,
        byMeters: by,
        totalDistance: _total,
      );

  void _adjust({required bool isStart, required double by}) =>
      widget.onWindowChanged(_adjusted(isStart: isStart, by: by));

  /// The edge an adjustment moves, written in [units].
  String _edge(
    ProfileRange window,
    UnitPreferences units, {
    required bool isStart,
  }) => formatDistance(isStart ? window.from : window.to, units);

  @override
  Widget build(BuildContext context) {
    final tokens = MountayaScope.tokensOf(context);
    final scheme = MountayaScope.schemeOf(context);
    final scope = MountayaScope.of(context);
    final units = UnitPreferences(language: scope.locale);
    final veil = tokenColor(tokens.profileNavigatorVeil, scheme);
    final handle = tokenColor(tokens.profileNavigatorHandle, scheme);
    final step = navigatorStep(_total);
    return Semantics(
      label: widget.words('profile.navigator'),
      container: true,
      child: SizedBox(
        height: 36,
        child: LayoutBuilder(
          builder: (context, constraints) {
            final width = constraints.maxWidth;
            final start = _across(widget.window.from, width);
            final end = _across(widget.window.to, width);
            _Handle handleAt(double x, String word, {required bool isStart}) =>
                _Handle(
                  x: x,
                  label: widget.words(word),
                  value: _edge(widget.window, units, isStart: isStart),
                  increasedValue: _edge(
                    _adjusted(isStart: isStart, by: step),
                    units,
                    isStart: isStart,
                  ),
                  decreasedValue: _edge(
                    _adjusted(isStart: isStart, by: -step),
                    units,
                    isStart: isStart,
                  ),
                  onIncrease: widget.enabled
                      ? () => _adjust(isStart: isStart, by: step)
                      : null,
                  onDecrease: widget.enabled
                      ? () => _adjust(isStart: isStart, by: -step)
                      : null,
                  color: handle,
                );
            final enabled = widget.enabled;
            return GestureDetector(
              behavior: HitTestBehavior.opaque,
              onHorizontalDragStart: enabled
                  ? (details) => _start(details.localPosition.dx, width)
                  : null,
              onHorizontalDragUpdate: enabled
                  ? (details) => _move(details.localPosition.dx, width)
                  : null,
              onHorizontalDragEnd: enabled ? (_) => _grab = null : null,
              onHorizontalDragCancel: enabled ? () => _grab = null : null,
              child: Stack(
                clipBehavior: Clip.none,
                children: [
                  Positioned.fill(
                    child: CustomPaint(
                      painter: _OverviewPainter(
                        series: widget.series,
                        domain: widget.domain,
                        accent: tokenColor(tokens.accent, scheme),
                      ),
                    ),
                  ),
                  Positioned(
                    left: 0,
                    top: 0,
                    bottom: 0,
                    width: start < 0 ? 0 : start,
                    child: ColoredBox(color: veil),
                  ),
                  Positioned(
                    left: end,
                    top: 0,
                    bottom: 0,
                    width: width - end < 0 ? 0 : width - end,
                    child: ColoredBox(color: veil),
                  ),
                  handleAt(start, 'profile.rangeStart', isStart: true),
                  handleAt(end, 'profile.rangeEnd', isStart: false),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}

/// The whole itinerary's curve, drawn small in the accent.
final class _OverviewPainter extends CustomPainter {
  const _OverviewPainter({
    required this.series,
    required this.domain,
    required this.accent,
  });

  final ElevationSeries series;
  final ElevationDomain domain;
  final Color accent;

  @override
  void paint(Canvas canvas, Size size) {
    canvas
      ..drawPath(
        plotPath(profileAreaPath(series, domain), size),
        Paint()..color = accent.withValues(alpha: 0.18),
      )
      ..drawPath(
        plotLine(profilePolyline(series, domain), size),
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1
          ..color = accent,
      );
  }

  @override
  bool shouldRepaint(_OverviewPainter oldDelegate) =>
      !identical(oldDelegate.series, series) ||
      oldDelegate.domain != domain ||
      oldDelegate.accent != accent;
}

/// One edge of the navigator's window, centred on [x], grabbed within [_grabReach] of it and read
/// by an assistive technology as [label] at [value].
final class _Handle extends StatelessWidget {
  const _Handle({
    required this.x,
    required this.label,
    required this.value,
    required this.increasedValue,
    required this.decreasedValue,
    required this.onIncrease,
    required this.onDecrease,
    required this.color,
  });

  /// Where the edge stands across the strip, in logical pixels.
  final double x;

  /// The edge's name, read by an assistive technology.
  final String label;

  /// Where the edge stands, written in the reader's units.
  final String value;

  /// Where an increase would move the edge to, written as [value] is.
  final String increasedValue;

  /// Where a decrease would move the edge to, written as [value] is.
  final String decreasedValue;

  /// Called on an assistive increase, or `null` where the navigator is not enabled.
  final VoidCallback? onIncrease;

  /// Called on an assistive decrease, or `null` where the navigator is not enabled.
  final VoidCallback? onDecrease;

  /// The colour the handle is drawn in.
  final Color color;

  @override
  Widget build(BuildContext context) => Positioned(
    left: x - _grabReach,
    top: 0,
    bottom: 0,
    width: _grabReach * 2,
    child: Semantics(
      container: true,
      label: label,
      value: value,
      increasedValue: increasedValue,
      decreasedValue: decreasedValue,
      onIncrease: onIncrease,
      onDecrease: onDecrease,
      child: Center(
        child: Container(
          width: 6,
          height: 28,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(2),
          ),
        ),
      ),
    ),
  );
}
