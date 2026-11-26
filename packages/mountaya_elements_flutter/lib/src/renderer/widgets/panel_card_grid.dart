import 'package:flutter/widgets.dart';

/// The space between two cards of a panel's grid, across and down, in logical pixels.
const double _cardGap = 8;

/// A panel's cards laid out [columns] a row, sharing the panel's width, a row short of cards
/// keeping its empty columns so every card of the grid is one width.
final class PanelCardGrid extends StatelessWidget {
  /// The grid of [children], [columns] a row.
  const PanelCardGrid({
    super.key,
    required this.columns,
    required this.children,
  });

  /// How many cards a row holds.
  final int columns;

  /// The cards, in the order they read, row by row.
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      for (var start = 0; start < children.length; start += columns)
        Padding(
          padding: EdgeInsets.only(top: start == 0 ? 0 : _cardGap),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              for (var column = 0; column < columns; column += 1) ...[
                if (column > 0) const SizedBox(width: _cardGap),
                Expanded(
                  child: start + column < children.length
                      ? children[start + column]
                      : const SizedBox.shrink(),
                ),
              ],
            ],
          ),
        ),
    ],
  );
}
