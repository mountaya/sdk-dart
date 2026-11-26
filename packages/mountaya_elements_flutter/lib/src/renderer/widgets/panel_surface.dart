import 'package:flutter/widgets.dart';
import 'package:mountaya_geo/mountaya_geo.dart';

import '../rules/token_color.dart';
import 'mountaya_scope.dart';
import 'panel_frame.dart';

/// The tallest a panel is drawn before its sections scroll where no toggle
/// lays it out over a map, in logical pixels.
const double _panelMaxHeight = 420;

/// The surface a control's panel is drawn on, laid out as the embed's panel is,
/// Geo's `panelLayoutOf`: `ElementLayout.panelWidth` wide, or the width its
/// corner leaves on a narrow map, its height capped at the map's less its top
/// inset, as its toggle's `PanelFrame` states them, its ground `panel-bg` and
/// its edge `panel-border`, each under the scheme in force.
///
/// It opens under a title row naming it, [title], which stays put while its
/// sections, top to bottom, scroll where they are taller than it holds. Its
/// text is `panel-fg` unless a row says otherwise.
final class PanelSurface extends StatelessWidget {
  /// A surface titled [title] holding [children], top to bottom.
  const PanelSurface({super.key, this.title, required this.children});

  /// The panel's name, its control's word, in the title row, or `null` for
  /// no title row.
  final String? title;

  /// The panel's sections, top to bottom.
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final tokens = MountayaScope.tokensOf(context);
    final scheme = MountayaScope.schemeOf(context);
    final frame = PanelFrame.maybeOf(context);
    final width = frame == null
        ? ElementLayout.panelWidth
        : frame.width ?? double.infinity;
    final heading = title;
    final body = SingleChildScrollView(
      padding: const EdgeInsets.all(12),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (var index = 0; index < children.length; index += 1) ...[
            if (index > 0) const SizedBox(height: 12),
            children[index],
          ],
        ],
      ),
    );
    return ConstrainedBox(
      constraints: BoxConstraints(
        minWidth: width.isFinite ? width : 0,
        maxWidth: width,
        maxHeight: frame?.maxHeight ?? _panelMaxHeight,
      ),
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: tokenColor(tokens.panelBg, scheme),
          border: Border.all(color: tokenColor(tokens.panelBorder, scheme)),
          borderRadius: const BorderRadius.all(Radius.circular(8)),
        ),
        child: DefaultTextStyle(
          style: TextStyle(
            color: tokenColor(tokens.panelFg, scheme),
            fontSize: 14,
          ),
          child: heading == null
              ? body
              : Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Semantics(
                      header: true,
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(12, 12, 12, 0),
                        child: Text(
                          heading,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),
                    Flexible(child: body),
                  ],
                ),
        ),
      ),
    );
  }
}
