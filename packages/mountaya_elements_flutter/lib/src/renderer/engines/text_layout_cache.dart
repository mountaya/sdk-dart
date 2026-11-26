import 'package:flutter/painting.dart';

/// How many laid out texts a cache holds before it lets them all go and starts again.
const int _capacity = 128;

/// Texts laid out once and kept for the next reading: a row that measures the same labels at every
/// build, the names of a profile's places under its distance scale, lays each out once per style,
/// text scale and direction rather than once per build.
///
/// A text is kept under its words, its style, the text scale it is laid out under and its
/// direction, so a reader changing their text scale lays it out again at the new scale. It holds
/// at most a hundred and twenty-eight, and lets every one go as it takes one more, so a cache
/// living as long as a widget does never grows with the itineraries it showed. The widget that
/// made it calls [dispose] as it goes.
final class TextLayoutCache {
  final Map<_TextKey, TextPainter> _painters = {};

  /// How many laid out texts the cache holds.
  int get length => _painters.length;

  /// [text] in [style], laid out on one line under [textScaler] in [textDirection], laid out once
  /// and answered again for the same four.
  TextPainter layout(
    String text,
    TextStyle style, {
    TextScaler textScaler = TextScaler.noScaling,
    TextDirection textDirection = TextDirection.ltr,
  }) {
    final key = (
      text: text,
      style: style,
      textScaler: textScaler,
      textDirection: textDirection,
    );
    if (_painters[key] case final held?) return held;
    if (_painters.length >= _capacity) _release();
    return _painters[key] = TextPainter(
      text: TextSpan(text: text, style: style),
      textDirection: textDirection,
      textScaler: textScaler,
      maxLines: 1,
    )..layout();
  }

  /// Lets every laid out text go, for good where the widget that made the cache goes.
  void dispose() => _release();

  void _release() {
    for (final painter in _painters.values) {
      painter.dispose();
    }
    _painters.clear();
  }
}

/// What a laid out text is kept under.
typedef _TextKey = ({
  String text,
  TextStyle style,
  TextScaler textScaler,
  TextDirection textDirection,
});
