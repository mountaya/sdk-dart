import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

import '../rules/token_color.dart';
import '../rules/touch_target.dart';
import 'control_stack.dart';
import 'mountaya_scope.dart';
import 'tap_target.dart';

/// The side of the glyph on a control's face, in logical pixels.
const double controlGlyphSize = 20;

/// One button of a map's controls: a square the platform's touch target across, 48
/// density-independent pixels on Android and 44 points on iOS (`touchTarget`), its face drawn in
/// the elements' tokens under the scheme in force, named to assistive technologies by [label],
/// what a press does read out as [help].
///
/// Its face is drawn in `control-fg`, in `accent` while what it asked for is out, and in
/// `control-fg-disabled` while it is disabled, by its own flag or a stack's around it, and handed
/// to [face] as the colour to draw in. Its ground is the chip's around it, `control-bg-hover`
/// while a pointer hovers over it or its panel is open. A hardware keyboard presses it too, Tab
/// moving the focus onto it and Enter or Space pressing it, a ring in `control-bg-hover` standing
/// around it while the focus does; [focusNode] is the node the focus stands on, the button's own
/// where `null`. It draws no look of a design system's.
final class ControlButton extends StatefulWidget {
  /// A button named [label] whose press calls [onTap], drawing [face].
  const ControlButton({
    super.key,
    required this.label,
    required this.onTap,
    required this.face,
    this.help = '',
    this.enabled = true,
    this.isBusy = false,
    this.isHeld = false,
    this.focusNode,
  });

  /// What assistive technologies read the button as.
  final String label;

  /// What a press does, as assistive technologies read it.
  final String help;

  /// Called on each press, or `null` for a button nothing answers.
  final VoidCallback? onTap;

  /// Whether the button may be pressed, where a stack around it lets it.
  final bool enabled;

  /// Whether what the button asked for is out.
  final bool isBusy;

  /// Whether the button is held, its panel open.
  final bool isHeld;

  /// The node the keyboard's focus stands on, the button's own where `null`.
  final FocusNode? focusNode;

  /// Called to draw the button's face in the colour it is handed.
  final Widget Function(Color color) face;

  @override
  State<ControlButton> createState() => _ControlButtonState();
}

final class _ControlButtonState extends State<ControlButton> {
  bool _isHovered = false;

  @override
  Widget build(BuildContext context) {
    final tokens = MountayaScope.tokensOf(context);
    final scheme = MountayaScope.schemeOf(context);
    final onTap = widget.onTap;
    final isEnabled =
        widget.enabled && onTap != null && ControlStack.isEnabledAt(context);
    final ink = tokenColor(switch ((isEnabled, widget.isBusy)) {
      (false, _) => tokens.controlFgDisabled,
      (true, true) => tokens.accent,
      (true, false) => tokens.controlFg,
    }, scheme);
    final ground = (_isHovered && isEnabled) || widget.isHeld
        ? tokenColor(tokens.controlBgHover, scheme)
        : null;
    return Semantics(
      button: true,
      enabled: isEnabled,
      selected: widget.isHeld ? true : null,
      label: widget.label,
      hint: widget.help.isEmpty ? null : widget.help,
      excludeSemantics: true,
      onTap: isEnabled ? onTap : null,
      child: MouseRegion(
        onEnter: (_) => setState(() => _isHovered = true),
        onExit: (_) => setState(() => _isHovered = false),
        child: TapTarget(
          onTap: onTap,
          enabled: isEnabled,
          focusNode: widget.focusNode,
          child: SizedBox.square(
            dimension: touchTarget(defaultTargetPlatform),
            child: ColoredBox(
              color: ground ?? const Color(0x00000000),
              child: Center(child: widget.face(ink)),
            ),
          ),
        ),
      ),
    );
  }
}
