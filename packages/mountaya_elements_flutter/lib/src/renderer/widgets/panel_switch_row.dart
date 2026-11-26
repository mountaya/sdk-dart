import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

import '../rules/token_color.dart';
import '../rules/touch_target.dart';
import 'glyph.dart';
import 'mountaya_scope.dart';
import 'tap_target.dart';

/// The width of a switch's track, in logical pixels.
const double _trackWidth = 34;

/// The height of a switch's track, in logical pixels.
const double _trackHeight = 20;

/// The side of a switch's knob, in logical pixels.
const double _knobSize = 16;

/// The side of a locked row's mark, in logical pixels.
const double _markSize = 14;

/// One row of a panel that turns its entry on and off by itself: its [label],
/// in `panel-fg`, and beside it a switch, its track in the `accent` token
/// while the entry is on and in `control-fg-disabled` while it is off, its
/// knob in `panel-bg`; or, for an entry out of the viewer's reach, its lock
/// and the word saying so in place of the switch.
///
/// It is pressed as a whole, the platform's touch target high
/// (`touchTarget`), and from a hardware keyboard by Enter or Space, a ring in
/// the `focus-ring` token standing around it while the keyboard's focus does
/// (`TapTarget`). Assistive technologies read it as a switch, on or off,
/// named by its label, and a locked row as a button named by its label and
/// the word saying it is locked.
final class PanelSwitchRow extends StatelessWidget {
  /// A row reading [label], on where [isOn], whose press calls [onTap].
  const PanelSwitchRow({
    super.key,
    required this.label,
    required this.isOn,
    required this.onTap,
    this.isLocked = false,
    this.lockedLabel = '',
  });

  /// The entry's name.
  final String label;

  /// Whether the entry is on.
  final bool isOn;

  /// Called on each press, a locked row's included.
  final VoidCallback onTap;

  /// Whether the entry is out of the viewer's reach, which shows its lock in
  /// place of the switch.
  final bool isLocked;

  /// The word saying an entry is locked, drawn beside a locked row's lock.
  final String lockedLabel;

  @override
  Widget build(BuildContext context) {
    final tokens = MountayaScope.tokensOf(context);
    final scheme = MountayaScope.schemeOf(context);
    final ink = tokenColor(tokens.panelFg, scheme);
    return Semantics(
      button: isLocked,
      toggled: isLocked ? null : isOn,
      label: isLocked && lockedLabel.isNotEmpty
          ? '$label, $lockedLabel'
          : label,
      excludeSemantics: true,
      onTap: onTap,
      child: TapTarget(
        onTap: onTap,
        borderRadius: const BorderRadius.all(Radius.circular(4)),
        child: ConstrainedBox(
          constraints: BoxConstraints(
            minHeight: touchTarget(defaultTargetPlatform),
          ),
          child: Row(
            children: [
              Expanded(
                child: Text(label, style: TextStyle(color: ink, fontSize: 14)),
              ),
              const SizedBox(width: 8),
              if (isLocked)
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      lockedLabel,
                      style: TextStyle(color: ink, fontSize: 12),
                    ),
                    const SizedBox(width: 4),
                    Glyph(name: 'locked', size: _markSize, color: ink),
                  ],
                )
              else
                SizedBox(
                  width: _trackWidth,
                  height: _trackHeight,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: tokenColor(
                        isOn ? tokens.accent : tokens.controlFgDisabled,
                        scheme,
                      ),
                      borderRadius: const BorderRadius.all(
                        Radius.circular(_trackHeight / 2),
                      ),
                    ),
                    child: Align(
                      alignment: isOn
                          ? AlignmentDirectional.centerEnd
                          : AlignmentDirectional.centerStart,
                      child: Padding(
                        padding: const EdgeInsets.all(
                          (_trackHeight - _knobSize) / 2,
                        ),
                        child: SizedBox.square(
                          dimension: _knobSize,
                          child: DecoratedBox(
                            decoration: BoxDecoration(
                              color: tokenColor(tokens.panelBg, scheme),
                              shape: BoxShape.circle,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
