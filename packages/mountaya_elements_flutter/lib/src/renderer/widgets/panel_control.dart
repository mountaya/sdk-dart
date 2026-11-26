import 'package:flutter/widgets.dart';

import '../contracts/map_panel.dart';
import 'control_chip.dart';
import 'panel_toggle.dart';

/// A control that opens a panel of its own beside it, floating over the map,
/// and closes it again: a panel of the app's own, as the layers,
/// points-of-interest and preferences toggles of `MapControls` open theirs.
///
/// ```dart
/// MapControls(map: map, zoom: true, children: [
///   PanelControl(
///     panel: const MapPanel('filters'),
///     label: 'Filters',
///     glyph: 'controls',
///     child: const HutFilters(),
///   ),
/// ])
/// ```
///
/// In a control stack it opens its panel in place of any other the stack
/// holds open, so one panel is open at a time, the stack's own and the app's
/// alike; anywhere else it holds its own. Its panel keeps to the map's safe
/// area and stands below the watermark's frame where it would reach over it:
/// in a stack, the map's own, which the stack reads from the map's view; on
/// its own, where it drives no map, the safe area of the overlay the panel
/// opens in and the frame measured from that safe area's top-left corner,
/// held as a map whose organization's read waits holds it. Its button is
/// held while the panel is open, and read so by assistive technologies.
/// [label] names it, and [help] says what a press does. A press outside the
/// panel closes it. [enabled] false disables it, as a stack disabled around
/// it does.
final class PanelControl extends StatelessWidget {
  /// The control of [panel], named [label], drawing [glyph] of the scope's
  /// control set, which opens [child].
  const PanelControl({
    super.key,
    required this.panel,
    required this.label,
    required this.glyph,
    this.help = '',
    this.enabled = true,
    required this.child,
  });

  /// The panel's name, one of the stack's or the app's own.
  final MapPanel panel;

  /// What assistive technologies read the control as.
  final String label;

  /// The role of the glyph of the scope's control set the control draws.
  final String glyph;

  /// What a press does, as assistive technologies read it.
  final String help;

  /// Whether it may be pressed at all.
  final bool enabled;

  /// The panel, drawn while it is open.
  final Widget child;

  @override
  Widget build(BuildContext context) => ControlChip(
    children: [
      PanelToggle(
        panel: panel,
        label: label,
        glyph: glyph,
        help: help,
        enabled: enabled,
        child: child,
      ),
    ],
  );
}
