import 'dart:math' as math;

import '../../generated/element_layout.dart';
import '../contracts/panel_layout.dart';

/// How a panel the controls open, the layers, points-of-interest or
/// preferences panel, is laid out over a map [mapWidth] by [mapHeight]
/// logical pixels, its top edge [topInset] below the map's
/// (`geo.panels.layout`).
///
/// A panel is `ElementLayout.panelWidth` wide, and fills the width its corner
/// leaves on a map no wider than `ElementLayout.panelNarrowMapWidth`. Its
/// height is capped at the map's less its top inset, and on that narrow map
/// less `ElementLayout.panelNarrowBottomInset` as well, the room the embed
/// keeps under it there, never below 0. A layer card's picture is
/// `ElementLayout.panelPictureHeight` tall, and
/// `ElementLayout.panelPictureHeightNarrow` on the narrow map. The inset is
/// each platform's own, since it follows the controls a panel opens beside.
PanelLayout panelLayoutOf({
  required double mapWidth,
  required double mapHeight,
  required double topInset,
}) {
  final narrow = mapWidth <= ElementLayout.panelNarrowMapWidth;
  final room =
      mapHeight -
      topInset -
      (narrow ? ElementLayout.panelNarrowBottomInset : 0);
  return PanelLayout(
    width: narrow ? null : ElementLayout.panelWidth,
    fills: narrow,
    maxHeight: math.max(0, room),
    pictureHeight: narrow
        ? ElementLayout.panelPictureHeightNarrow
        : ElementLayout.panelPictureHeight,
  );
}
