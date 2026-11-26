import 'package:flutter/widgets.dart';

import '../contracts/map_panel.dart';

/// The control stack a control stands in (`MapControls`): the panel it holds
/// open, which every panel control under it opens in place of any other,
/// whether the controls under it may be pressed at all, where the map stands,
/// whose edge cuts a panel, the map's safe area, which every panel opened
/// under it keeps to, and the watermark's frame, which none lays over.
///
/// Each is a rect in the box its [child] fills, the box `MapControls` is laid
/// out in, so a panel control under it lays its panel out against the map,
/// read into that box, rather than against the overlay the panel opens in.
final class ControlStack extends InheritedWidget {
  /// The stack holding [openPanel], its controls pressable where
  /// [isEnabled], its panels inside [safeArea] of [map] and clear of
  /// [keepClear], over [child].
  const ControlStack({
    super.key,
    required this.openPanel,
    required this.isEnabled,
    this.map,
    this.safeArea,
    this.keepClear,
    required super.child,
  });

  /// The panel the stack holds open, `null` for none.
  final ValueNotifier<MapPanel?> openPanel;

  /// Whether the controls under the stack may be pressed.
  final bool isEnabled;

  /// Where the map stands in the box [child] fills, whose edge cuts a panel
  /// that cannot stand clear of the frame inside it, or `null` where the box
  /// is the map's space itself.
  final Rect? map;

  /// The map's safe area in the box [child] fills, which every panel opened
  /// under the stack keeps to, or `null` for the whole box.
  final Rect? safeArea;

  /// The watermark's frame in the box [child] fills, which no panel opened
  /// under the stack lays over, or `null` while the map keeps none clear.
  final Rect? keepClear;

  /// The stack around [context], or `null` outside any.
  static ControlStack? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<ControlStack>();

  /// Whether the controls at [context] may be pressed: `false` under a stack
  /// its app disabled, whatever a control's own flag says.
  static bool isEnabledAt(BuildContext context) =>
      maybeOf(context)?.isEnabled ?? true;

  @override
  bool updateShouldNotify(ControlStack oldWidget) =>
      !identical(openPanel, oldWidget.openPanel) ||
      isEnabled != oldWidget.isEnabled ||
      map != oldWidget.map ||
      safeArea != oldWidget.safeArea ||
      keepClear != oldWidget.keepClear;
}
