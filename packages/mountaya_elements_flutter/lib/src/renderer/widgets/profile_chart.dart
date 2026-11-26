import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:mountaya_client/rest_schema.dart' as rest_schema;
import 'package:mountaya_geo/mountaya_geo.dart';

import '../engines/profile_curve.dart';
import '../rules/data_color.dart';
import '../rules/token_color.dart';
import 'glyph.dart';
import 'mountaya_scope.dart';
import 'tap_target.dart';

/// A pin's side, in logical pixels.
const double _pinSide = 20;

/// An itinerary's curve and what stands on it, the plot of an `ItineraryProfile`: the area under
/// the curve and its line in the accent, or in the gradient its coloured stretches paint, the leg
/// a reader points at tinted under it, the elevation scale's lines, the drop line under each place
/// that divides the itinerary, a dashed mark at each cut-off, a pin on the curve at each place with
/// its services stacked above it, the cursor, and the card that states what the cursor stands on.
///
/// Everything stands where Geo's profile rules place it in the 100-unit square stretched over the
/// chart. It paints in layers, so a frame redraws only what changed: the curve, whose paths are
/// built once per series, domain and window and kept, is a picture of its own, the cursor is
/// painted over it through `repaint:` on [cursor] alone, and the card at the cursor is a layer of
/// its own as large as the chart, so a scrub repaints the cursor and its card and nothing under
/// or beside them.
///
/// A scrub reads the pointer through the window's 240 columns, each standing for the sample
/// nearest its centre, so the cursor stands on a sample and never between two; an assistive
/// technology's adjustment steps it a sample at a time. It never moves [cursor] itself: it hands
/// [onHover] the sample's index, or `null` as the scrub ends, and the profile moves it. A chart
/// not [enabled] is neither scrubbed nor adjusted, and its pins are not pressed.
final class ProfileChart extends StatefulWidget {
  /// The plot of [series] over [window] on [domain], the cursor read from [cursor].
  const ProfileChart({
    super.key,
    required this.series,
    required this.domain,
    required this.window,
    required this.painted,
    required this.placement,
    required this.stacks,
    required this.classes,
    required this.cursor,
    required this.units,
    required this.words,
    required this.onHover,
    this.lit,
    this.showsReadout = false,
    this.showsElevationAxis = false,
    this.formatCutoffAt,
    this.enabled = true,
    this.onWaypointTap,
  });

  /// The itinerary read for its profile.
  final ElevationSeries series;

  /// The elevation the chart spans, floor to ceiling.
  final ElevationDomain domain;

  /// The stretch of the itinerary the chart draws.
  final ProfileRange window;

  /// The stretches the curve is painted in, the accent where empty.
  final List<CurveColor> painted;

  /// Where the places stand on the curve and under it.
  final CurvePlacement placement;

  /// The services stacked above the pins, none where empty.
  final List<AmenityStack> stacks;

  /// The stretches the readout names the cursor's stretch from.
  final List<ProfileClass> classes;

  /// The index of the sample the cursor stands on, `null` for none.
  final ValueListenable<int?> cursor;

  /// The units every figure is written in.
  final UnitPreferences units;

  /// The word at a path, the host's where it names one.
  final String Function(String path) words;

  /// Called with the sample a scrub stands on, `null` as it ends.
  final ValueChanged<int?> onHover;

  /// The stretch tinted under the curve, `null` for none.
  final ProfileRange? lit;

  /// Whether a card at the cursor states what it stands on.
  final bool showsReadout;

  /// Whether the chart is labelled at its floor, its middle and its ceiling.
  final bool showsElevationAxis;

  /// Writes a cut-off's moment, the app's time zone being its own; no cut-off is written without
  /// one.
  final String Function(DateTime cutoffAt)? formatCutoffAt;

  /// Whether the chart may be scrubbed and its pins pressed.
  final bool enabled;

  /// Called with the id of the place whose pin is tapped, where the app hands
  /// one.
  final ValueChanged<String>? onWaypointTap;

  @override
  State<ProfileChart> createState() => _ProfileChartState();
}

final class _ProfileChartState extends State<ProfileChart> {
  /// The curve the chart draws, its paths and its scrub's columns, kept by the engine for the
  /// series, its domain and its window.
  ProfileCurve get _curve =>
      ProfileCurve.of(widget.series, widget.domain, widget.window);

  void _scrubAt(double x, double width) {
    final grid = _curve.scrubColumns;
    if (width <= 0 || grid.isEmpty) return;
    final column = (x / width * grid.length).floor().clamp(0, grid.length - 1);
    widget.onHover(grid[column]);
  }

  void _endScrub() => widget.onHover(null);

  /// Steps the cursor a sample along the window, from its first sample where none stands.
  void _step(int by) {
    if (_stepped(widget.cursor.value, by) case final index?) {
      widget.onHover(index);
    }
  }

  /// The sample a step of [by] from [cursor] stands on, Geo's `steppedSample`.
  int? _stepped(int? cursor, int by) => steppedSample(
    widget.series.points,
    widget.window,
    cursor: cursor,
    by: by,
  );

  double _across(double meters, double width) =>
      profileX(meters, widget.series.totalDistance, widget.window) /
      profileViewBox *
      width;

  double _down(double elevation, double height) =>
      profileY(elevation, widget.domain) / profileViewBox * height;

  @override
  Widget build(BuildContext context) {
    final scope = MountayaScope.of(context);
    final tokens = MountayaScope.tokensOf(context);
    final scheme = MountayaScope.schemeOf(context);
    final accent = tokenColor(tokens.accent, scheme);
    final dimmed = tokenColor(tokens.dimmed, scheme);
    final caption = DefaultTextStyle.of(
      context,
    ).style.copyWith(color: dimmed, fontSize: 10);
    final curve = _curve;
    return LayoutBuilder(
      builder: (context, constraints) {
        final size = constraints.biggest;
        final chart = Stack(
          clipBehavior: Clip.none,
          children: [
            Positioned.fill(
              child: RepaintBoundary(
                child: CustomPaint(
                  painter: _CurvePainter(
                    curve: curve,
                    stops: curveStops(
                      widget.painted,
                      widget.series.totalDistance,
                      widget.window,
                    ),
                    lit: widget.lit,
                    dividers: widget.placement.dividers,
                    cutoffs: widget.placement.cutoffs,
                    ticks: widget.showsElevationAxis
                        ? domainTicks(widget.domain)
                        : const [],
                    accent: accent,
                    grid: tokenColor(tokens.profileGridColor, scheme),
                    litFill: tokenColor(tokens.profileLitFill, scheme),
                    dropLine: tokenColor(tokens.profileWaypointLine, scheme),
                    dimmed: dimmed,
                  ),
                ),
              ),
            ),
            Positioned.fill(
              child: RepaintBoundary(
                child: CustomPaint(
                  painter: _CursorPainter(
                    cursor: widget.cursor,
                    series: widget.series,
                    domain: widget.domain,
                    window: widget.window,
                    accent: accent,
                    rule: tokenColor(tokens.profileCursor, scheme),
                    dash: themeTokenValue(tokens.profileCursorDash, scheme),
                  ),
                ),
              ),
            ),
            // The labels, the services and the pins are a layer of their own, so the frame a
            // scrub lays the chart out again in composites them rather than painting them.
            Positioned.fill(
              child: RepaintBoundary(
                child: Stack(
                  clipBehavior: Clip.none,
                  children: [
                    if (widget.showsElevationAxis)
                      for (final tick in domainTicks(widget.domain))
                        Positioned(
                          left: 4,
                          top: _down(tick, size.height) - 12,
                          child: ExcludeSemantics(
                            child: Text(
                              formatElevation(tick, widget.units),
                              style: caption,
                            ),
                          ),
                        ),
                    if (widget.formatCutoffAt case final format?)
                      for (final cutoff in widget.placement.cutoffs)
                        Positioned(
                          left: cutoff.x / profileViewBox * size.width,
                          top: 0,
                          child: FractionalTranslation(
                            translation: const Offset(-0.5, 0),
                            child: Semantics(
                              label:
                                  '${widget.words('profile.cutoff')}, '
                                  '${format(cutoff.cutoffAt)}',
                              excludeSemantics: true,
                              child: Text(
                                format(cutoff.cutoffAt),
                                style: caption,
                              ),
                            ),
                          ),
                        ),
                    for (final stack in widget.stacks)
                      Positioned(
                        key: ValueKey('stack:${stack.pin.key}'),
                        left: stack.pin.x / profileViewBox * size.width,
                        top:
                            stack.pin.y / profileViewBox * size.height -
                            _pinSide -
                            2,
                        child: FractionalTranslation(
                          translation: const Offset(-0.5, -1),
                          child: _AmenityStackBadges(
                            stack: stack,
                            scope: scope,
                            tokens: tokens,
                            scheme: scheme,
                          ),
                        ),
                      ),
                    for (final pin in widget.placement.pins)
                      Positioned(
                        key: ValueKey('pin:${pin.key}'),
                        left:
                            pin.x / profileViewBox * size.width - _pinSide / 2,
                        top: pin.y / profileViewBox * size.height - _pinSide,
                        child: _Pin(
                          pin: pin,
                          scope: scope,
                          enabled: widget.enabled,
                          fill:
                              dataColor(pin.place.color) ??
                              tokenColor(tokens.profileWaypointColor, scheme),
                          label:
                              pin.place.name ??
                              widget.words('profile.unlabelledWaypoint'),
                          onTap: switch (widget.onWaypointTap) {
                            final onTap? => () => onTap(pin.place.placement.id),
                            null => null,
                          },
                        ),
                      ),
                  ],
                ),
              ),
            ),
            // The card is a layer of its own as large as the chart, so the scrub moving it lays
            // out and repaints the card alone, never the pins and labels beside it.
            if (widget.showsReadout)
              Positioned.fill(
                child: RepaintBoundary(
                  child: ValueListenableBuilder<int?>(
                    valueListenable: widget.cursor,
                    builder: (context, index, _) {
                      final points = widget.series.points;
                      if (index == null ||
                          index < 0 ||
                          index >= points.length) {
                        return const SizedBox.shrink();
                      }
                      final point = points[index];
                      final left = readoutCardCentre(
                        _across(point.distance, size.width),
                        size.width,
                      );
                      return Stack(
                        clipBehavior: Clip.none,
                        children: [
                          Positioned(
                            left: left,
                            top: 8,
                            child: FractionalTranslation(
                              translation: const Offset(-0.5, 0),
                              child: _ReadoutCard(
                                readout: profileReadout(
                                  widget.series,
                                  point,
                                  stretches: widget.classes,
                                ),
                                units: widget.units,
                                words: widget.words,
                                tokens: tokens,
                                scheme: scheme,
                              ),
                            ),
                          ),
                        ],
                      );
                    },
                  ),
                ),
              ),
          ],
        );
        return ValueListenableBuilder<int?>(
          valueListenable: widget.cursor,
          builder: (context, index, child) => Semantics(
            container: true,
            label: widget.words('profile.chart'),
            value: _cursorText(index),
            increasedValue: index == null
                ? ''
                : _cursorText(_stepped(index, 1)),
            decreasedValue: index == null
                ? ''
                : _cursorText(_stepped(index, -1)),
            onIncrease: widget.enabled ? () => _step(1) : null,
            onDecrease: widget.enabled ? () => _step(-1) : null,
            child: child,
          ),
          child: widget.enabled
              ? MouseRegion(
                  onHover: (event) =>
                      _scrubAt(event.localPosition.dx, size.width),
                  onExit: (_) => _endScrub(),
                  child: GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onHorizontalDragDown: (details) =>
                        _scrubAt(details.localPosition.dx, size.width),
                    onHorizontalDragUpdate: (details) =>
                        _scrubAt(details.localPosition.dx, size.width),
                    onHorizontalDragEnd: (_) => _endScrub(),
                    onHorizontalDragCancel: _endScrub,
                    child: SizedBox.fromSize(size: size, child: chart),
                  ),
                )
              : SizedBox.fromSize(size: size, child: chart),
        );
      },
    );
  }

  /// What the cursor stands on, as assistive technologies read it, Geo's `profileCursorText`.
  String _cursorText(int? index) {
    final points = widget.series.points;
    if (index == null || index < 0 || index >= points.length) return '';
    return profileCursorText(points[index], widget.units);
  }
}

/// The curve and the marks under the cursor, repainted only where what it draws changed.
final class _CurvePainter extends CustomPainter {
  const _CurvePainter({
    required this.curve,
    required this.stops,
    required this.lit,
    required this.dividers,
    required this.cutoffs,
    required this.ticks,
    required this.accent,
    required this.grid,
    required this.litFill,
    required this.dropLine,
    required this.dimmed,
  });

  final ProfileCurve curve;
  final List<CurveStop> stops;
  final ProfileRange? lit;
  final List<CurveDivider> dividers;
  final List<CurveCutoff> cutoffs;
  final List<double> ticks;
  final Color accent;
  final Color grid;
  final Color litFill;
  final Color dropLine;
  final Color dimmed;

  @override
  void paint(Canvas canvas, Size size) {
    double across(double x) => x / profileViewBox * size.width;
    double down(double y) => y / profileViewBox * size.height;
    canvas
      ..save()
      ..clipRect(Offset.zero & size);
    final gridPaint = Paint()
      ..color = grid
      ..strokeWidth = 1;
    for (final tick in ticks) {
      final y = down(profileY(tick, curve.domain));
      canvas.drawLine(Offset(0, y), Offset(size.width, y), gridPaint);
    }
    final (:area, :line) = curve.scaled(size);
    if (lit case final lit?) {
      final total = curve.series.totalDistance;
      final start = across(profileX(lit.from, total, curve.window));
      final end = across(profileX(lit.to, total, curve.window));
      canvas
        ..save()
        ..clipRect(Rect.fromLTRB(start, 0, math.max(start, end), size.height))
        ..drawPath(area, Paint()..color = litFill)
        ..restore();
    }
    final stroke = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2
      ..strokeJoin = StrokeJoin.round;
    if (stops.isEmpty) {
      canvas
        ..drawPath(area, Paint()..color = accent.withValues(alpha: 0.18))
        ..drawPath(line, stroke..color = accent);
    } else {
      final colors = [
        for (final stop in stops) dataColor(stop.color) ?? accent,
      ];
      final offsets = [
        for (final stop in stops) stop.offset.clamp(0.0, 1.0).toDouble(),
      ];
      canvas
        ..drawPath(
          area,
          Paint()
            ..shader = ui.Gradient.linear(Offset.zero, Offset(size.width, 0), [
              for (final color in colors) color.withValues(alpha: 0.18),
            ], offsets),
        )
        ..drawPath(
          line,
          stroke
            ..shader = ui.Gradient.linear(
              Offset.zero,
              Offset(size.width, 0),
              colors,
              offsets,
            ),
        );
    }
    final dropPaint = Paint()
      ..color = dropLine
      ..strokeWidth = 1;
    for (final divider in dividers) {
      final y = divider.y;
      if (y == null) continue;
      final x = across(divider.x);
      _dashed(canvas, Offset(x, down(y)), size.height, const [2, 2], dropPaint);
    }
    final cutoffPaint = Paint()
      ..color = dimmed
      ..strokeWidth = 1;
    for (final cutoff in cutoffs) {
      _dashed(canvas, Offset(across(cutoff.x), 12), size.height, const [
        4,
        3,
      ], cutoffPaint);
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(_CurvePainter oldDelegate) =>
      !identical(oldDelegate.curve, curve) ||
      !listEquals(oldDelegate.stops, stops) ||
      oldDelegate.lit != lit ||
      !listEquals(oldDelegate.dividers, dividers) ||
      !listEquals(oldDelegate.cutoffs, cutoffs) ||
      !listEquals(oldDelegate.ticks, ticks) ||
      oldDelegate.accent != accent ||
      oldDelegate.grid != grid ||
      oldDelegate.litFill != litFill ||
      oldDelegate.dropLine != dropLine ||
      oldDelegate.dimmed != dimmed;
}

/// The cursor: a dashed rule down the chart at the sample it stands on, and a dot on the curve,
/// repainted through `repaint:` as the cursor moves and on nothing else.
final class _CursorPainter extends CustomPainter {
  _CursorPainter({
    required this.cursor,
    required this.series,
    required this.domain,
    required this.window,
    required this.accent,
    required this.rule,
    required this.dash,
  }) : super(repaint: cursor);

  final ValueListenable<int?> cursor;
  final ElevationSeries series;
  final ElevationDomain domain;
  final ProfileRange window;
  final Color accent;
  final Color rule;
  final List<double> dash;

  @override
  void paint(Canvas canvas, Size size) {
    final index = cursor.value;
    final points = series.points;
    if (index == null || index < 0 || index >= points.length) return;
    final point = points[index];
    final x =
        profileX(point.distance, series.totalDistance, window) /
        profileViewBox *
        size.width;
    final y = profileY(point.elevation, domain) / profileViewBox * size.height;
    _dashed(
      canvas,
      Offset(x, 0),
      size.height,
      dash,
      Paint()
        ..color = rule
        ..strokeWidth = 1,
    );
    final dot = Rect.fromCircle(center: Offset(x, y), radius: 4);
    canvas
      ..drawOval(dot, Paint()..color = accent)
      ..drawOval(
        dot,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.5
          ..color = const Color(0xFFFFFFFF),
      );
  }

  @override
  bool shouldRepaint(_CursorPainter oldDelegate) =>
      !identical(oldDelegate.cursor, cursor) ||
      !identical(oldDelegate.series, series) ||
      oldDelegate.domain != domain ||
      oldDelegate.window != window ||
      oldDelegate.accent != accent ||
      oldDelegate.rule != rule ||
      !listEquals(oldDelegate.dash, dash);
}

/// Draws a vertical line from [from] down to [bottom] in [paint], dashed by [pattern], its
/// lengths drawn and skipped in turn, solid where the pattern draws nothing.
void _dashed(
  Canvas canvas,
  Offset from,
  double bottom,
  List<double> pattern,
  Paint paint,
) {
  final total = pattern.fold<double>(0, (sum, length) => sum + length);
  if (pattern.isEmpty || !(total > 0)) {
    canvas.drawLine(from, Offset(from.dx, bottom), paint);
    return;
  }
  var y = from.dy;
  var index = 0;
  while (y < bottom) {
    final length = pattern[index % pattern.length];
    final end = math.min(y + length, bottom);
    if (index.isEven) {
      canvas.drawLine(Offset(from.dx, y), Offset(from.dx, end), paint);
    }
    y += length;
    index += 1;
  }
}

/// A pin standing on the curve: a disc in the place's colour, or the profile's own, its glyph
/// in white, tapped where the app hands a handler, and pressed by a hardware keyboard too.
final class _Pin extends StatelessWidget {
  const _Pin({
    required this.pin,
    required this.scope,
    required this.enabled,
    required this.fill,
    required this.label,
    required this.onTap,
  });

  final CurvePin pin;
  final ElementsScope scope;
  final bool enabled;
  final Color fill;
  final String label;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final glyph = placeGlyph(pin.place.glyph, scope.markerGlyphs);
    final face = Container(
      width: _pinSide,
      height: _pinSide,
      decoration: BoxDecoration(
        color: fill,
        shape: BoxShape.circle,
        border: Border.all(color: const Color(0xFFFFFFFF), width: 1.5),
      ),
      child: glyph == null
          ? null
          : Center(
              child: Glyph(
                name: glyph,
                set: scope.markerGlyphs,
                size: 12,
                color: const Color(0xFFFFFFFF),
              ),
            ),
    );
    return Semantics(
      container: true,
      label: label,
      button: onTap != null,
      enabled: onTap == null ? null : enabled,
      excludeSemantics: true,
      onTap: enabled ? onTap : null,
      child: onTap == null
          ? face
          : TapTarget(
              onTap: onTap,
              enabled: enabled,
              borderRadius: BorderRadius.circular(_pinSide / 2),
              child: face,
            ),
    );
  }
}

/// The services a pinned place offers stacked above its pin: a badge per service shown, its
/// glyph of the marker set, or its name's first letter where the set cannot draw it, and the count
/// of the rest, read as one label naming every service.
final class _AmenityStackBadges extends StatelessWidget {
  const _AmenityStackBadges({
    required this.stack,
    required this.scope,
    required this.tokens,
    required this.scheme,
  });

  final AmenityStack stack;
  final ElementsScope scope;
  final ElementTokens tokens;
  final ThemeScheme scheme;

  @override
  Widget build(BuildContext context) {
    final foreground = tokenColor(tokens.panelFg, scheme);
    final letter = DefaultTextStyle.of(context).style.copyWith(
      color: foreground,
      fontSize: 8,
      fontWeight: FontWeight.w600,
    );
    return Semantics(
      label: [
        for (final amenity in stack.named) amenityName(amenity, scope),
      ].join(', '),
      excludeSemantics: true,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (final amenity in stack.shown)
            _Badge(
              tokens: tokens,
              scheme: scheme,
              child: _AmenityFace(
                amenity: amenity,
                scope: scope,
                foreground: foreground,
                letter: letter,
              ),
            ),
          if (stack.counted > 0)
            _Badge(
              tokens: tokens,
              scheme: scheme,
              child: Text('+${stack.counted}', style: letter),
            ),
        ],
      ),
    );
  }
}

/// An amenity's face on a badge: its glyph where the scope's marker set holds one, else the
/// letters its name falls back to.
final class _AmenityFace extends StatelessWidget {
  const _AmenityFace({
    required this.amenity,
    required this.scope,
    required this.foreground,
    required this.letter,
  });

  /// The amenity drawn.
  final rest_schema.WaypointAmenity amenity;

  /// The scope whose marker set draws the glyph and whose words name the amenity.
  final ElementsScope scope;

  /// The colour the glyph is drawn in.
  final Color foreground;

  /// The style a fallback's letters are written in.
  final TextStyle letter;

  @override
  Widget build(BuildContext context) {
    final glyph = amenityGlyph(amenity);
    if (scope.markerGlyphs.markup.containsKey(glyph)) {
      return Glyph(
        name: glyph,
        set: scope.markerGlyphs,
        size: 10,
        color: foreground,
      );
    }
    return Text(
      badgeFallback(amenityName(amenity, scope), BadgeSurface.stack) ?? '',
      style: letter,
    );
  }
}

/// One badge of a stack, a small framed square on the panel's ground holding [child].
final class _Badge extends StatelessWidget {
  const _Badge({
    required this.tokens,
    required this.scheme,
    required this.child,
  });

  /// The tokens the badge's ground and border are read from.
  final ElementTokens tokens;

  /// The scheme the tokens are read under.
  final ThemeScheme scheme;

  /// The badge's face.
  final Widget child;

  @override
  Widget build(BuildContext context) => Container(
    width: 14,
    height: 14,
    margin: const EdgeInsets.symmetric(horizontal: 1),
    alignment: Alignment.center,
    decoration: BoxDecoration(
      color: tokenColor(tokens.panelBg, scheme),
      borderRadius: BorderRadius.circular(3),
      border: Border.all(color: tokenColor(tokens.panelBorder, scheme)),
    ),
    child: child,
  );
}

/// The card at a profile's cursor, stating what it stands on: its figures, its grade, and the
/// stretch it stands in, named beside its colour, on the tooltip's ground.
final class _ReadoutCard extends StatelessWidget {
  const _ReadoutCard({
    required this.readout,
    required this.units,
    required this.words,
    required this.tokens,
    required this.scheme,
  });

  final ProfileReadout readout;
  final UnitPreferences units;
  final String Function(String path) words;
  final ElementTokens tokens;
  final ThemeScheme scheme;

  @override
  Widget build(BuildContext context) {
    final style = DefaultTextStyle.of(context).style.copyWith(
      color: tokenColor(tokens.profileTooltipFg, scheme),
      fontSize: 11,
    );
    final shadow = themeTokenValue(tokens.profileTooltipShadow, scheme);
    return DefaultTextStyle(
      style: style,
      child: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: tokenColor(tokens.profileTooltipBg, scheme),
          borderRadius: BorderRadius.circular(6),
          boxShadow: [
            if (shadow.isNotEmpty)
              BoxShadow(
                color: hexColor(shadow.first),
                blurRadius: 4,
                offset: const Offset(0, 1),
              ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (readout.stretch case final stretch?)
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 8,
                    height: 8,
                    decoration: BoxDecoration(
                      color: dataColor(stretch.color),
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: 4),
                  Text(
                    stretch.label,
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                ],
              ),
            for (final cell in readout.cells)
              _ReadoutLine(
                label: words('profile.${cell.stat.id}'),
                value: switch (cell.stat) {
                  ReadoutStat.distance => formatDistance(cell.value, units),
                  ReadoutStat.elevation ||
                  ReadoutStat.ascent ||
                  ReadoutStat.descent => formatElevation(cell.value, units),
                },
              ),
            if (readout.grade case final grade?)
              _ReadoutLine(
                label: words('profile.grade'),
                value: formatSlope(grade, units),
              ),
          ],
        ),
      ),
    );
  }
}

/// One line of the card at a profile's cursor: a figure's [label], dimmed, then its [value].
final class _ReadoutLine extends StatelessWidget {
  const _ReadoutLine({required this.label, required this.value});

  /// The figure's name.
  final String label;

  /// The figure, written in the reader's units.
  final String value;

  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      Opacity(opacity: 0.7, child: Text(label)),
      const SizedBox(width: 6),
      Text(value),
    ],
  );
}
