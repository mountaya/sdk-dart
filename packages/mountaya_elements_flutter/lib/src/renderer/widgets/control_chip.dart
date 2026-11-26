import 'package:flutter/widgets.dart';
import 'package:mountaya_geo/mountaya_geo.dart';

import '../rules/token_color.dart';
import 'mountaya_scope.dart';

/// The radius of a chip's corners, in logical pixels.
const double _chipRadius = 8;

/// The chip a map's controls stand on, one control or a flush group of them,
/// top to bottom: its ground the `control-bg` token under the scheme in
/// force, a rounded square, or a disc for the compass, lifted off the map by
/// a shadow in the `control-shadow` colours, each of its layers in turn.
final class ControlChip extends StatelessWidget {
  /// A chip holding [children], top to bottom, round where [isRound].
  const ControlChip({super.key, this.isRound = false, required this.children});

  /// Whether the chip is a disc rather than a rounded square.
  final bool isRound;

  /// The controls on the chip, top to bottom.
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final tokens = MountayaScope.tokensOf(context);
    final scheme = MountayaScope.schemeOf(context);
    final shadows = themeTokenValue(tokens.controlShadow, scheme);
    final radius = isRound ? null : BorderRadius.circular(_chipRadius);
    return DecoratedBox(
      decoration: BoxDecoration(
        color: tokenColor(tokens.controlBg, scheme),
        borderRadius: radius,
        shape: isRound ? BoxShape.circle : BoxShape.rectangle,
        boxShadow: [
          for (var index = 0; index < shadows.length; index += 1)
            BoxShadow(
              color: hexColor(shadows[index]),
              offset: Offset(0, index + 1),
              blurRadius: 2.0 * (index + 1),
            ),
        ],
      ),
      child: ClipPath(
        clipper: ShapeBorderClipper(
          shape: isRound
              ? const CircleBorder()
              : const RoundedRectangleBorder(
                  borderRadius: BorderRadius.all(Radius.circular(_chipRadius)),
                ),
        ),
        child: Column(mainAxisSize: MainAxisSize.min, children: children),
      ),
    );
  }
}
