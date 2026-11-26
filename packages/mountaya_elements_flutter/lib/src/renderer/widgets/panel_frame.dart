import 'package:flutter/widgets.dart';
import 'package:mountaya_geo/mountaya_geo.dart';

/// How the panel under it is laid out over its map, Geo's `panelLayoutOf`
/// as the toggle that opens it reads the map: its
/// width, or the width its corner leaves on a narrow map, its height's cap
/// and its layer cards' picture height.
final class PanelFrame extends InheritedWidget {
  /// The frame [layout] over [child].
  const PanelFrame({super.key, required this.layout, required super.child});

  /// The panel's layout.
  final PanelLayout layout;

  /// The frame around [context], or `null` outside any, as a panel drawn
  /// under its toggle with no overlay is.
  static PanelLayout? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<PanelFrame>()?.layout;

  @override
  bool updateShouldNotify(PanelFrame oldWidget) => layout != oldWidget.layout;
}
