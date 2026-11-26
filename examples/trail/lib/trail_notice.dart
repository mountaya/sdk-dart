/// A notice standing where Trail cannot show what it would.
library;

import 'package:flutter/widgets.dart';

/// A line of [text] on a card, standing where Trail cannot show what it would: the map and the
/// search with no publishable key, or a map the API refused.
class TrailNotice extends StatelessWidget {
  /// A notice saying [text], found by [identifier] where the journey looks for it.
  const TrailNotice({super.key, required this.text, this.identifier});

  /// What the notice says.
  final String text;

  /// The accessibility identifier the journey finds it by, `trail.notice`, or `null` for none.
  final String? identifier;

  @override
  Widget build(BuildContext context) => Semantics(
    identifier: identifier,
    container: true,
    child: DecoratedBox(
      decoration: BoxDecoration(
        color: const Color(0xfffff4e6),
        border: Border.all(color: const Color(0xffffa94d)),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Text(text),
      ),
    ),
  );
}
