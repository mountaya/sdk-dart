import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:mountaya_geo/mountaya_geo.dart';

import '../rules/token_color.dart';
import '../rules/touch_target.dart';
import 'mountaya_scope.dart';
import 'tap_target.dart';

/// The corners of the control, in logical pixels.
const double _radius = 6;

/// The room between the control's edge and its segments, in logical pixels.
const double _inset = 2;

/// A panel's segmented control: one segment for each of [categories], side
/// by side and each as wide, the one [open] names raised in `panel-bg` with
/// its name in `panel-fg`, every other sunk into the control's
/// `control-bg-hover` ground with its name in `dimmed`.
///
/// A press on a segment hands its slug to [onSelected], the open one's
/// included. Each segment is at least the platform's touch target high
/// (`touchTarget`) and pressed from a hardware keyboard by Enter or Space,
/// a ring in the `focus-ring` token standing around it while the keyboard's
/// focus does (`TapTarget`); assistive technologies read each as a button of
/// one choice among the control's, selected while it is open.
final class PanelSegments extends StatelessWidget {
  /// The control over [categories], [open] raised, each press handed to
  /// [onSelected].
  const PanelSegments({
    super.key,
    required this.categories,
    required this.open,
    required this.onSelected,
  });

  /// The segments, in order, each a category's slug and name.
  final List<LayersPanelCategory> categories;

  /// The slug of the segment raised, or `null` for none.
  final String? open;

  /// Called with the slug of each segment pressed.
  final ValueChanged<String> onSelected;

  @override
  Widget build(BuildContext context) {
    final tokens = MountayaScope.tokensOf(context);
    final scheme = MountayaScope.schemeOf(context);
    final target = touchTarget(defaultTargetPlatform);
    return DecoratedBox(
      decoration: BoxDecoration(
        color: tokenColor(tokens.controlBgHover, scheme),
        borderRadius: const BorderRadius.all(Radius.circular(_radius)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(_inset),
        child: Row(
          children: [
            for (final category in categories)
              Expanded(
                child: _Segment(
                  category: category,
                  isOpen: category.slug == open,
                  height: target - 2 * _inset,
                  onTap: () => onSelected(category.slug),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// One segment of a [PanelSegments].
final class _Segment extends StatelessWidget {
  const _Segment({
    required this.category,
    required this.isOpen,
    required this.height,
    required this.onTap,
  });

  final LayersPanelCategory category;
  final bool isOpen;
  final double height;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final tokens = MountayaScope.tokensOf(context);
    final scheme = MountayaScope.schemeOf(context);
    return Semantics(
      button: true,
      selected: isOpen,
      inMutuallyExclusiveGroup: true,
      label: category.name,
      excludeSemantics: true,
      onTap: onTap,
      child: TapTarget(
        onTap: onTap,
        borderRadius: const BorderRadius.all(Radius.circular(_radius - 1)),
        child: ConstrainedBox(
          constraints: BoxConstraints(minHeight: height),
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: isOpen ? tokenColor(tokens.panelBg, scheme) : null,
              border: isOpen
                  ? Border.all(color: tokenColor(tokens.panelBorder, scheme))
                  : null,
              borderRadius: const BorderRadius.all(
                Radius.circular(_radius - 1),
              ),
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 6),
              child: Center(
                child: Text(
                  category.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: tokenColor(
                      isOpen ? tokens.panelFg : tokens.dimmed,
                      scheme,
                    ),
                    fontSize: 12,
                    fontWeight: isOpen ? FontWeight.w600 : FontWeight.w400,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
