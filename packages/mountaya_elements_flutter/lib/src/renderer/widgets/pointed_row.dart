import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

import '../rules/token_color.dart';
import '../rules/touch_target.dart';
import 'mountaya_scope.dart';
import 'tap_target.dart';

/// One row of a data element's table: its [child], the cells side by side, on a frame the
/// platform's touch target high (`touchTarget`), lit in `table-row-hover` while the table points
/// at it or [isHighlighted], bordered under in `table-border`, pressed as a whole by a tap or by
/// Enter or Space from a hardware keyboard, told whether a hovering pointer stands over it, and
/// read by assistive technologies as one button, selected while it is lit.
///
/// It reads what the table points at from [pointed] itself and draws again only where that comes
/// to stand, or stops standing, for [rowKey], so a pointer moving from one row to the next draws
/// those two rows again and no other, and never the cells, which the table builds once. [enabled]
/// false neither presses it nor tells it of a pointer. A row that goes while a pointer stands over
/// it, which tells no exit, tells [onHover] `false` once the frame is built, so what the table
/// points at on the map is let go.
final class PointedRow extends StatefulWidget {
  /// The row of [rowKey], lit while [pointed] holds it, drawing [child].
  const PointedRow({
    super.key,
    required this.rowKey,
    required this.pointed,
    required this.onTap,
    required this.onHover,
    this.isHighlighted = false,
    this.enabled = true,
    required this.child,
  });

  /// The key of the row, which [pointed] holds while the table points at it.
  final String rowKey;

  /// The key of the row the table points at, `null` for none.
  final ValueListenable<String?> pointed;

  /// Whether the row is lit whatever the table points at.
  final bool isHighlighted;

  /// Whether the row may be pressed and pointed at.
  final bool enabled;

  /// Called on each press.
  final VoidCallback onTap;

  /// Called with `true` as a hovering pointer comes over the row, and `false` as it
  /// leaves.
  final ValueChanged<bool> onHover;

  /// The row's cells.
  final Widget child;

  @override
  State<PointedRow> createState() => _PointedRowState();
}

final class _PointedRowState extends State<PointedRow> {
  bool _isPointed = false;

  /// Whether a hovering pointer stands over the row, as it was last told to [PointedRow.onHover].
  bool _isHovered = false;

  @override
  void initState() {
    super.initState();
    _isPointed = widget.pointed.value == widget.rowKey;
    widget.pointed.addListener(_pointedChanged);
  }

  @override
  void didUpdateWidget(PointedRow oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!identical(oldWidget.pointed, widget.pointed)) {
      oldWidget.pointed.removeListener(_pointedChanged);
      widget.pointed.addListener(_pointedChanged);
    }
    _isPointed = widget.pointed.value == widget.rowKey;
    // A row turned off is told of no pointer, and its table lets go itself.
    if (!widget.enabled) _isHovered = false;
  }

  @override
  void dispose() {
    widget.pointed.removeListener(_pointedChanged);
    if (_isHovered) {
      // A region that goes tells no exit, and the table is never told during a build: it is told
      // once the frame is built.
      final onHover = widget.onHover;
      WidgetsBinding.instance.addPostFrameCallback((_) => onHover(false));
    }
    super.dispose();
  }

  void _hovered(bool isOver) {
    _isHovered = isOver;
    widget.onHover(isOver);
  }

  void _pointedChanged() {
    final isPointed = widget.pointed.value == widget.rowKey;
    if (isPointed == _isPointed) return;
    setState(() => _isPointed = isPointed);
  }

  @override
  Widget build(BuildContext context) {
    final tokens = MountayaScope.tokensOf(context);
    final scheme = MountayaScope.schemeOf(context);
    final isLit = _isPointed || widget.isHighlighted;
    final enabled = widget.enabled;
    return MergeSemantics(
      child: Semantics(
        button: true,
        enabled: enabled,
        selected: isLit,
        child: MouseRegion(
          onEnter: enabled ? (_) => _hovered(true) : null,
          onExit: enabled ? (_) => _hovered(false) : null,
          child: TapTarget(
            onTap: widget.onTap,
            enabled: enabled,
            child: Container(
              constraints: BoxConstraints(
                minHeight: touchTarget(defaultTargetPlatform),
              ),
              padding: const EdgeInsets.symmetric(vertical: 6),
              decoration: BoxDecoration(
                color: isLit ? tokenColor(tokens.tableRowHover, scheme) : null,
                border: Border(
                  bottom: BorderSide(
                    color: tokenColor(tokens.tableBorder, scheme),
                  ),
                ),
              ),
              child: widget.child,
            ),
          ),
        ),
      ),
    );
  }
}
