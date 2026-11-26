import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

import '../rules/token_color.dart';
import '../rules/touch_target.dart';
import 'mountaya_scope.dart';
import 'tap_target.dart';

/// One row of a panel: its [label], in `panel-fg`, and beside it what the row
/// shows, a tick, a lock or a glyph, drawn by [accessory] in the colour it is
/// handed; pressed as a whole, the platform's touch target high
/// (`touchTarget`), and read by assistive technologies as selected while it is
/// checked.
///
/// A hardware keyboard presses it too, Tab moving the focus onto it and Enter
/// or Space pressing it.
final class PanelRow extends StatelessWidget {
  /// A row reading [label], checked where [isChecked], whose press calls
  /// [onTap].
  const PanelRow({
    super.key,
    required this.label,
    required this.isChecked,
    required this.onTap,
    this.accessory,
  });

  /// The row's text.
  final String label;

  /// Whether the row is checked.
  final bool isChecked;

  /// Called on each press.
  final VoidCallback onTap;

  /// Called to draw what the row shows beside its label, in the colour it is handed.
  final Widget Function(Color color)? accessory;

  @override
  Widget build(BuildContext context) {
    final ink = tokenColor(
      MountayaScope.tokensOf(context).panelFg,
      MountayaScope.schemeOf(context),
    );
    final beside = accessory;
    return Semantics(
      button: true,
      selected: isChecked,
      label: label,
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
              if (beside != null) ...[const SizedBox(width: 8), beside(ink)],
            ],
          ),
        ),
      ),
    );
  }
}
