import 'package:flutter/widgets.dart';

import '../rules/token_color.dart';
import 'mountaya_scope.dart';

/// The heading of a section of a panel, in the `dimmed` token under the
/// scheme in force, read by assistive technologies as a heading.
final class PanelHeading extends StatelessWidget {
  /// A heading reading [text].
  const PanelHeading({super.key, required this.text});

  /// The heading's text.
  final String text;

  @override
  Widget build(BuildContext context) => Semantics(
    header: true,
    child: Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Text(
        text,
        style: TextStyle(
          color: tokenColor(
            MountayaScope.tokensOf(context).dimmed,
            MountayaScope.schemeOf(context),
          ),
          fontSize: 12,
          fontWeight: FontWeight.w600,
        ),
      ),
    ),
  );
}
