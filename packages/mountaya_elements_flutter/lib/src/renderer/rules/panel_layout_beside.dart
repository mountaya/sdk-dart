import 'dart:math' as math;

import 'package:flutter/painting.dart' show Rect;
import 'package:mountaya_geo/mountaya_geo.dart' show PanelLayout, panelLayoutOf;

/// The room a panel filling a narrow map keeps from each edge of the map's
/// safe area, in logical pixels, the control stack's own.
const double panelFillInset = 10;

/// How the panel a toggle standing at [toggle] opens is laid out over [area],
/// the map's safe area, both rects in one space.
///
/// It is Geo's `panelLayoutOf` over the safe area. A toggle whose centre
/// stands in the area's upper half opens its panel down from it, the panel's
/// top inset the toggle's top in the area, never above it; one in the lower
/// half, as an app's own panel control may stand, opens it with no top inset,
/// so the panel rises inside the area as tall as the area holds. A panel that
/// fills a narrow map is [panelFillInset] in from both of the area's sides,
/// its width the area's less twice that, never below 0.
PanelLayout panelLayoutBeside({required Rect toggle, required Rect area}) {
  final top = toggle.top - area.top;
  final layout = panelLayoutOf(
    mapWidth: area.width,
    mapHeight: area.height,
    topInset: toggle.center.dy - area.top <= area.height / 2
        ? math.max(0, top)
        : 0,
  );
  if (!layout.fills) return layout;
  return PanelLayout(
    width: math.max(0, area.width - 2 * panelFillInset),
    fills: true,
    maxHeight: layout.maxHeight,
    pictureHeight: layout.pictureHeight,
  );
}
