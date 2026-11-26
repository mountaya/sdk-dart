import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:mountaya_geo/mountaya_geo.dart';

import '../rules/token_color.dart';
import '../rules/touch_target.dart';
import 'mountaya_scope.dart';

/// The room between the slider's edges and the ends of its track, which the
/// thumb stands over at either end, in logical pixels.
const double _inset = 10;

/// The radius of the thumb, in logical pixels.
const double _thumbRadius = 8;

/// The thickness of the track, in logical pixels.
const double _trackThickness = 4;

/// The width of the ring drawn while the keyboard's focus stands on the
/// slider, in logical pixels.
const double _ringWidth = 2;

/// The height of the line a labelled tick's word stands on, in logical
/// pixels.
const double _labelHeight = 16;

/// A layers panel's time slider over the track [window] lays out, one stop
/// an hour (`timeSliderWindow`), its thumb at [value], the stop the
/// selection places its pinned instant at.
///
/// Above the track a line reads the thumb's stop, as [readout] writes it, and
/// below it every tick of `timeSliderTicks` stands, a labelled one carrying
/// the word [tickWord] reads. The track is filled from the stop of the
/// clock's reading to the thumb in the `accent` token, so a reader sees at a
/// glance how far ahead or behind the moment shown sits, the rest of it in
/// `panel-border`, its ticks in `dimmed`, its thumb in `panel-bg` edged in
/// `accent`.
///
/// A reader moves the thumb by a tap on the track, by a drag along it, which
/// the readout follows, and from a hardware keyboard, one stop under each
/// arrow key while the keyboard's focus stands on it, a ring in the
/// `focus-ring` token standing around it then. Each lets the thumb go on a
/// stop, which is handed to [onReleased]: the end of a drag, a tap, a key
/// and a step of an assistive technology's. Assistive technologies read it
/// as an adjustable value named [label], its value the readout of its stop.
/// It is the platform's touch target high (`touchTarget`).
///
/// A track of no instant holds the slider: its thumb stands at the stop of
/// the clock's reading, drawn in `control-fg-disabled`, and nothing moves it.
final class TimeSlider extends StatefulWidget {
  /// The slider over [window], its thumb at [value].
  const TimeSlider({
    super.key,
    required this.window,
    required this.value,
    required this.label,
    required this.readout,
    required this.tickWord,
    required this.onReleased,
  });

  /// The track the slider spans, which holds the slider where it holds no
  /// instant.
  final TimeSliderWindow window;

  /// The thumb's stop: where the selection places the instant it pins.
  final int value;

  /// What assistive technologies read the slider as.
  final String label;

  /// What a stop reads, on the line above the track and as the slider's
  /// value: its moment and its offset from the clock's reading.
  final String Function(int value) readout;

  /// The word at a path, which a labelled tick carries.
  final String Function(String path) tickWord;

  /// Called with each stop a reader lets the thumb go on.
  final ValueChanged<int> onReleased;

  @override
  State<TimeSlider> createState() => _TimeSliderState();
}

/// A step of the thumb by [stops], which an arrow key asks for.
final class _StepIntent extends Intent {
  const _StepIntent(this.stops);

  final int stops;
}

/// The keys that step the thumb while the keyboard's focus stands on it.
const Map<ShortcutActivator, Intent> _stepKeys = {
  SingleActivator(LogicalKeyboardKey.arrowLeft): _StepIntent(-1),
  SingleActivator(LogicalKeyboardKey.arrowDown): _StepIntent(-1),
  SingleActivator(LogicalKeyboardKey.arrowRight): _StepIntent(1),
  SingleActivator(LogicalKeyboardKey.arrowUp): _StepIntent(1),
};

final class _TimeSliderState extends State<TimeSlider> {
  /// The stop the thumb is dragged to, or `null` while no drag holds it.
  int? _dragged;

  /// The stop the thumb was let go on last, until the slider is drawn again
  /// with the stop the selection places it at: the stop a step moves from,
  /// so two steps a frame takes move two stops.
  int? _released;

  bool _isRingShown = false;

  bool get _isHeld => widget.window.start == null;

  /// The stop the thumb stands at: where a drag holds it, else the
  /// selection's.
  int get _shown => _dragged ?? widget.value;

  /// The stop a step moves from.
  int get _base => _released ?? widget.value;

  @override
  void didUpdateWidget(TimeSlider oldWidget) {
    super.didUpdateWidget(oldWidget);
    _released = null;
    if (_isHeld) _dragged = null;
  }

  /// The stop nearest [dx], across a track [width] wide.
  int _stopAt(double dx, double width) {
    final reach = width - 2 * _inset;
    if (reach <= 0) return widget.value;
    final fraction = ((dx - _inset) / reach).clamp(0.0, 1.0);
    return (fraction * widget.window.maxValue).round();
  }

  /// Lets the thumb go on [value], held to the track.
  void _release(int value) {
    if (_dragged != null) setState(() => _dragged = null);
    if (_isHeld) return;
    final stop = value.clamp(0, widget.window.maxValue);
    _released = stop;
    widget.onReleased(stop);
  }

  void _drag(int value) {
    if (_isHeld || value == _dragged) return;
    setState(() => _dragged = value);
  }

  void _showRing(bool shown) {
    if (shown == _isRingShown || !mounted) return;
    setState(() => _isRingShown = shown);
  }

  @override
  Widget build(BuildContext context) {
    final tokens = MountayaScope.tokensOf(context);
    final scheme = MountayaScope.schemeOf(context);
    final window = widget.window;
    final isHeld = _isHeld;
    final shown = _shown;
    final value = _base;
    final ticks = timeSliderTicks(window);
    final canIncrease = !isHeld && value < window.maxValue;
    final canDecrease = !isHeld && value > 0;
    final ink = tokenColor(tokens.panelFg, scheme);
    final dimmed = tokenColor(tokens.dimmed, scheme);
    final live = tokenColor(
      isHeld ? tokens.controlFgDisabled : tokens.accent,
      scheme,
    );
    final painter = _TrackPainter(
      maxValue: window.maxValue,
      nowValue: window.nowValue,
      value: shown,
      ticks: [for (final tick in ticks) tick.value],
      track: tokenColor(tokens.panelBorder, scheme),
      fill: live,
      tick: dimmed,
      thumb: tokenColor(tokens.panelBg, scheme),
    );
    final track = LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        return GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTapUp: isHeld
              ? null
              : (details) => _release(_stopAt(details.localPosition.dx, width)),
          onHorizontalDragStart: isHeld
              ? null
              : (details) => _drag(_stopAt(details.localPosition.dx, width)),
          onHorizontalDragUpdate: isHeld
              ? null
              : (details) => _drag(_stopAt(details.localPosition.dx, width)),
          onHorizontalDragEnd: isHeld
              ? null
              : (details) => _release(_dragged ?? widget.value),
          onHorizontalDragCancel: isHeld
              ? null
              : () {
                  if (_dragged != null) setState(() => _dragged = null);
                },
          child: SizedBox(
            width: width,
            height: touchTarget(defaultTargetPlatform),
            child: CustomPaint(painter: painter),
          ),
        );
      },
    );
    // The ring's box stands whether or not it draws, so the track it holds
    // is never mounted again as the focus highlight flips, which a touch
    // does as it lands, and the gesture it began is never lost.
    final ringed = DecoratedBox(
      position: DecorationPosition.foreground,
      decoration: _isRingShown
          ? BoxDecoration(
              border: Border.all(
                color: tokenColor(tokens.focusRing, scheme),
                width: _ringWidth,
              ),
              borderRadius: const BorderRadius.all(
                Radius.circular(_thumbRadius),
              ),
            )
          : const BoxDecoration(),
      child: track,
    );
    return Semantics(
      slider: true,
      enabled: !isHeld,
      label: widget.label,
      value: widget.readout(shown),
      increasedValue: canIncrease ? widget.readout(value + 1) : null,
      decreasedValue: canDecrease ? widget.readout(value - 1) : null,
      onIncrease: canIncrease ? () => _release(_base + 1) : null,
      onDecrease: canDecrease ? () => _release(_base - 1) : null,
      excludeSemantics: true,
      child: FocusableActionDetector(
        enabled: !isHeld,
        mouseCursor: isHeld ? MouseCursor.defer : SystemMouseCursors.click,
        shortcuts: _stepKeys,
        actions: {
          _StepIntent: CallbackAction<_StepIntent>(
            onInvoke: (intent) {
              if (!isHeld) _release(_base + intent.stops);
              return null;
            },
          ),
        },
        onShowFocusHighlight: _showRing,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              widget.readout(shown),
              textAlign: TextAlign.center,
              maxLines: 2,
              style: TextStyle(color: ink, fontSize: 12),
            ),
            ringed,
            SizedBox(
              height: _labelHeight,
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final reach = constraints.maxWidth - 2 * _inset;
                  return Stack(
                    clipBehavior: Clip.none,
                    children: [
                      for (final tick in ticks)
                        if (tick.word case final word?)
                          Positioned(
                            left: _inset + reach * tick.value / window.maxValue,
                            top: 0,
                            child: FractionalTranslation(
                              translation: const Offset(-0.5, 0),
                              child: Text(
                                widget.tickWord(word),
                                style: TextStyle(color: dimmed, fontSize: 11),
                              ),
                            ),
                          ),
                    ],
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// The painter of the slider's track, its fill from the stop of the clock's
/// reading to the thumb, its ticks and its thumb.
final class _TrackPainter extends CustomPainter {
  _TrackPainter({
    required this.maxValue,
    required this.nowValue,
    required this.value,
    required this.ticks,
    required this.track,
    required this.fill,
    required this.tick,
    required this.thumb,
  });

  final int maxValue;
  final int nowValue;
  final int value;
  final List<int> ticks;
  final Color track;
  final Color fill;
  final Color tick;
  final Color thumb;

  @override
  void paint(Canvas canvas, Size size) {
    final middle = size.height / 2;
    final reach = size.width - 2 * _inset;
    double x(int stop) =>
        _inset + (maxValue == 0 ? 0 : reach * stop / maxValue);
    const half = _trackThickness / 2;
    const corner = Radius.circular(half);
    canvas.drawRRect(
      RRect.fromLTRBR(
        _inset,
        middle - half,
        size.width - _inset,
        middle + half,
        corner,
      ),
      Paint()..color = track,
    );
    final from = x(nowValue);
    final to = x(value);
    canvas.drawRRect(
      RRect.fromLTRBR(
        math.min(from, to),
        middle - half,
        math.max(from, to),
        middle + half,
        corner,
      ),
      Paint()..color = fill,
    );
    final marks = Paint()..color = tick;
    for (final stop in ticks) {
      canvas.drawRect(
        Rect.fromLTWH(x(stop) - 0.75, middle + half + 3, 1.5, 5),
        marks,
      );
    }
    final centre = Offset(to, middle);
    canvas
      ..drawCircle(centre, _thumbRadius, Paint()..color = thumb)
      ..drawCircle(
        centre,
        _thumbRadius,
        Paint()
          ..color = fill
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2,
      );
  }

  @override
  bool shouldRepaint(_TrackPainter oldDelegate) =>
      oldDelegate.maxValue != maxValue ||
      oldDelegate.nowValue != nowValue ||
      oldDelegate.value != value ||
      !listEquals(oldDelegate.ticks, ticks) ||
      oldDelegate.track != track ||
      oldDelegate.fill != fill ||
      oldDelegate.tick != tick ||
      oldDelegate.thumb != thumb;
}
