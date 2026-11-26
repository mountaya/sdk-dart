import 'package:flutter/widgets.dart';

import '../rules/scope_word.dart';
import 'control_button.dart';
import 'control_chip.dart';
import 'glyph.dart';
import 'mountaya_scope.dart';

/// The control that asks the app to open directions for what the map shows.
///
/// ```dart
/// DirectionsControl(onTap: () => setState(() => guiding = true))
/// ```
///
/// It drives nothing of the map's, so its handler is required: what
/// directions open, a panel or a screen, is the app's and cannot be
/// guessed. It is live whether or not the map has loaded, and [enabled]
/// false disables it. Its words are the scope's, `controls.directions` naming
/// it and `tooltips.directions` describing it, each replaced by [strings]
/// where it names the word's path.
final class DirectionsControl extends StatelessWidget {
  /// The control calling [onTap] on each press.
  const DirectionsControl({
    super.key,
    required this.onTap,
    this.enabled = true,
    this.strings,
  });

  /// Called on each press.
  final VoidCallback onTap;

  /// Whether it may be pressed at all.
  final bool enabled;

  /// Words replacing the scope's, keyed by their path, `controls.directions`.
  final Map<String, String>? strings;

  @override
  Widget build(BuildContext context) => ControlChip(
    children: [
      ControlButton(
        label: scopeWord(context, 'controls.directions', strings),
        help: scopeWord(context, 'tooltips.directions.description', strings),
        enabled: enabled,
        onTap: onTap,
        face: (color) => Glyph(
          name: 'directions',
          set: MountayaScope.of(context).controlGlyphs,
          size: controlGlyphSize,
          color: color,
        ),
      ),
    ],
  );
}
