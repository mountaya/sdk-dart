import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

import '../rules/token_color.dart';
import '../rules/touch_target.dart';
import 'glyph.dart';
import 'mountaya_scope.dart';
import 'tap_target.dart';

/// The corners of a card, in logical pixels.
const double _cardRadius = 6;

/// The side of a card's mark, in logical pixels.
const double _markSize = 12;

/// One card of a panel's picture grid: the picture the host hands for its
/// entry above the entry's name, or the name alone where the host hands none,
/// so a card never draws a broken picture.
///
/// A card the selection holds is edged in the `accent` token, twice as thick
/// as another's `panel-border` edge, and marks its name with a tick; a card
/// out of the viewer's reach marks it with its lock in place of any tick, its
/// name in the `dimmed` token. It is pressed as a whole, at least the
/// platform's touch target high (`touchTarget`), and from a hardware keyboard
/// by Enter or Space, a ring in the `focus-ring` token standing around it
/// while the keyboard's focus does (`TapTarget`). Assistive technologies read
/// it as a button of one choice among its grid's, selected while it is
/// checked, named by its name and, where it is locked, by [lockedLabel].
final class PanelCard extends StatelessWidget {
  /// A card reading [label], checked where [isChecked], whose press calls
  /// [onTap].
  const PanelCard({
    super.key,
    required this.label,
    required this.isChecked,
    required this.onTap,
    this.picture,
    this.pictureHeight,
    this.minHeight,
    this.isLocked = false,
    this.lockedLabel = '',
  });

  /// The entry's name.
  final String label;

  /// Whether the selection holds the entry.
  final bool isChecked;

  /// Called on each press, a locked card's included.
  final VoidCallback onTap;

  /// The picture the host hands for the entry, or `null` for its name alone.
  final ImageProvider<Object>? picture;

  /// The height the picture is drawn at, in logical pixels, as the panel's
  /// layout states it, or `null` for four thirds of its width.
  final double? pictureHeight;

  /// The least height the card stands at, in logical pixels, as the panel's
  /// layout states a card's, or `null` for the platform's touch target.
  final double? minHeight;

  /// Whether the entry is out of the viewer's reach.
  final bool isLocked;

  /// The word saying an entry is locked, which assistive technologies read
  /// after a locked card's name.
  final String lockedLabel;

  @override
  Widget build(BuildContext context) {
    final tokens = MountayaScope.tokensOf(context);
    final scheme = MountayaScope.schemeOf(context);
    final ink = tokenColor(tokens.panelFg, scheme);
    final edge = isChecked
        ? tokenColor(tokens.accent, scheme)
        : tokenColor(tokens.panelBorder, scheme);
    final drawn = picture;
    final mark = isLocked
        ? 'locked'
        : isChecked
        ? 'check'
        : null;
    return Semantics(
      button: true,
      selected: isChecked,
      inMutuallyExclusiveGroup: true,
      label: isLocked && lockedLabel.isNotEmpty
          ? '$label, $lockedLabel'
          : label,
      excludeSemantics: true,
      onTap: onTap,
      child: TapTarget(
        onTap: onTap,
        borderRadius: const BorderRadius.all(Radius.circular(_cardRadius)),
        minSize: Size(
          0,
          math.max(minHeight ?? 0, touchTarget(defaultTargetPlatform)),
        ),
        child: DecoratedBox(
          decoration: BoxDecoration(
            border: Border.all(color: edge, width: isChecked ? 2 : 1),
            borderRadius: const BorderRadius.all(Radius.circular(_cardRadius)),
          ),
          child: Padding(
            // The content stands where it stood as the edge thickens.
            padding: EdgeInsets.all(isChecked ? 3 : 4),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (drawn != null)
                  ClipRRect(
                    borderRadius: const BorderRadius.all(Radius.circular(4)),
                    child: _PictureFrame(
                      height: pictureHeight,
                      child: Image(
                        image: drawn,
                        fit: BoxFit.cover,
                        excludeFromSemantics: true,
                        errorBuilder: (context, error, stack) =>
                            const SizedBox.shrink(),
                      ),
                    ),
                  ),
                Padding(
                  padding: EdgeInsets.only(
                    top: drawn == null ? 0 : 4,
                    left: 2,
                    right: 2,
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          label,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: isLocked
                                ? tokenColor(tokens.dimmed, scheme)
                                : ink,
                            fontSize: 12,
                            fontWeight: isChecked
                                ? FontWeight.w600
                                : FontWeight.w400,
                          ),
                        ),
                      ),
                      if (mark != null) ...[
                        const SizedBox(width: 4),
                        Glyph(name: mark, size: _markSize, color: ink),
                      ],
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// A card's picture at the layout's [height], or at four thirds of its width where the layout
/// states none.
final class _PictureFrame extends StatelessWidget {
  const _PictureFrame({required this.height, required this.child});

  /// The height the layout states for a picture, or `null` where it states none.
  final double? height;

  /// The picture framed.
  final Widget child;

  @override
  Widget build(BuildContext context) => switch (height) {
    final height? => SizedBox(height: height, child: child),
    null => AspectRatio(aspectRatio: 4 / 3, child: child),
  };
}
