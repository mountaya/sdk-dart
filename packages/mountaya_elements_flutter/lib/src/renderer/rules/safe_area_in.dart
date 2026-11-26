import 'dart:math' as math;

import 'package:flutter/painting.dart' show EdgeInsets, Rect, Size;

/// The part of [box] the device leaves visible, its safe area, in [box]'s own
/// logical pixels from its top-left corner: the window of [window] less
/// [padding], the system status bar, a notch or display cutout and every
/// other inset the operating system reports for its bars and the display,
/// never the on-screen keyboard, met with the box.
///
/// [padding] is measured from the window's edges, as the view's own
/// `viewPadding` states it, and [box] is where the box stands in the window, so the insets
/// reach only the part of the box they cover: a box drawn full bleed under
/// the status bar starts its safe area below it, one laid out below the bar
/// or inside a `SafeArea` starts it at its own corner. The safe area never
/// leaves the box, and is empty where the insets cover it whole.
Rect safeAreaIn(EdgeInsets padding, {required Size window, required Rect box}) {
  final width = math.max(0.0, box.width);
  final height = math.max(0.0, box.height);
  final left = (padding.left - box.left).clamp(0.0, width);
  final top = (padding.top - box.top).clamp(0.0, height);
  final right = (window.width - padding.right - box.left).clamp(left, width);
  final bottom = (window.height - padding.bottom - box.top).clamp(top, height);
  return Rect.fromLTRB(left, top, right, bottom);
}
