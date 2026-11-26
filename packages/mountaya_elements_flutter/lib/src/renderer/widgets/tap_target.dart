import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import '../rules/token_color.dart';
import 'mountaya_scope.dart';

/// The width of the ring a target draws while the keyboard's focus stands on it, in logical
/// pixels.
const double _ringWidth = 2;

/// The keys that press a target holding the keyboard's focus, as a platform's own buttons answer
/// them, mapped here so a target answers them under any app, a `WidgetsApp` or none.
const Map<ShortcutActivator, Intent> _pressKeys = {
  SingleActivator(LogicalKeyboardKey.enter): ActivateIntent(),
  SingleActivator(LogicalKeyboardKey.numpadEnter): ActivateIntent(),
  SingleActivator(LogicalKeyboardKey.space): ActivateIntent(),
};

/// What a reader presses: a tap anywhere on its hit area, or Enter or Space from a hardware
/// keyboard while it holds the keyboard's focus, which Tab moves onto it.
///
/// Its hit area is at least [minSize], whatever [child] draws, its drawing centred in it, so a
/// chip drawn smaller than the touch target is still pressed across the whole target. While the
/// keyboard's focus stands on it, a ring two logical pixels wide is painted over its drawing's
/// edge in the `focus-ring` token under the scheme in force, following [borderRadius]; focus a
/// pointer or a finger gives never shows it, as Flutter's highlight mode tells the two apart. A
/// pointer over it shows the platform's click cursor while it can be pressed.
///
/// [enabled] false, or no [onTap], neither presses it nor lets the keyboard's focus stand on it.
/// It states nothing to assistive technologies beyond whether it can be focused: the widget around
/// it names it, its role and its action.
final class TapTarget extends StatefulWidget {
  /// A target calling [onTap] on each press, drawing [child].
  const TapTarget({
    super.key,
    required this.onTap,
    this.enabled = true,
    this.focusNode,
    this.minSize = Size.zero,
    this.borderRadius = BorderRadius.zero,
    required this.child,
  });

  /// Called on each press, or `null` for a target nothing answers.
  final VoidCallback? onTap;

  /// Whether the target may be pressed.
  final bool enabled;

  /// The node the keyboard's focus stands on, the target's own where `null`.
  final FocusNode? focusNode;

  /// The least size of the hit area, in logical pixels.
  final Size minSize;

  /// The corners of the ring drawn while the keyboard's focus stands on the target.
  final BorderRadius borderRadius;

  /// What the target draws.
  final Widget child;

  @override
  State<TapTarget> createState() => _TapTargetState();
}

final class _TapTargetState extends State<TapTarget> {
  bool _isRingShown = false;

  void _showRing(bool shown) {
    if (shown == _isRingShown || !mounted) return;
    setState(() => _isRingShown = shown);
  }

  @override
  Widget build(BuildContext context) {
    final onTap = widget.onTap;
    final isEnabled = widget.enabled && onTap != null;
    Widget drawn = widget.child;
    if (_isRingShown) {
      drawn = DecoratedBox(
        position: DecorationPosition.foreground,
        decoration: BoxDecoration(
          border: Border.all(
            color: tokenColor(
              MountayaScope.tokensOf(context).focusRing,
              MountayaScope.schemeOf(context),
            ),
            width: _ringWidth,
          ),
          borderRadius: widget.borderRadius,
        ),
        child: drawn,
      );
    }
    final minSize = widget.minSize;
    if (minSize.width > 0 || minSize.height > 0) {
      drawn = ConstrainedBox(
        constraints: BoxConstraints(
          minWidth: minSize.width,
          minHeight: minSize.height,
        ),
        child: Center(widthFactor: 1, heightFactor: 1, child: drawn),
      );
    }
    return FocusableActionDetector(
      enabled: isEnabled,
      focusNode: widget.focusNode,
      mouseCursor: isEnabled ? SystemMouseCursors.click : MouseCursor.defer,
      shortcuts: _pressKeys,
      actions: {
        ActivateIntent: CallbackAction<ActivateIntent>(
          onInvoke: (_) {
            if (isEnabled) onTap();
            return null;
          },
        ),
      },
      onShowFocusHighlight: _showRing,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: isEnabled ? onTap : null,
        child: drawn,
      ),
    );
  }
}
