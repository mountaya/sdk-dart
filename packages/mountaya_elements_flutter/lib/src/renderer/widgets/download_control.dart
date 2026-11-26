import 'package:flutter/widgets.dart';

import '../rules/scope_word.dart';
import 'control_button.dart';
import 'control_chip.dart';
import 'glyph.dart';
import 'mountaya_scope.dart';

/// The control that asks the app to export what the map shows, an itinerary the
/// app holds, as a file.
///
/// ```dart
/// DownloadControl(onTap: () => setState(() => exporting = true))
/// ```
///
/// It drives nothing of the map's, so its handler is required: what a
/// download opens, a sheet, a share or a file, is the app's and cannot be
/// guessed. It is live whether or not the map has loaded, and [enabled]
/// false disables it. Its words are the scope's, `controls.download` naming
/// it and `tooltips.download` describing it, each replaced by [strings]
/// where it names the word's path.
final class DownloadControl extends StatelessWidget {
  /// The control calling [onTap] on each press.
  const DownloadControl({
    super.key,
    required this.onTap,
    this.enabled = true,
    this.strings,
  });

  /// Called on each press.
  final VoidCallback onTap;

  /// Whether it may be pressed at all.
  final bool enabled;

  /// Words replacing the scope's, keyed by their path, `controls.download`.
  final Map<String, String>? strings;

  @override
  Widget build(BuildContext context) => ControlChip(
    children: [
      ControlButton(
        label: scopeWord(context, 'controls.download', strings),
        help: scopeWord(context, 'tooltips.download.description', strings),
        enabled: enabled,
        onTap: onTap,
        face: (color) => Glyph(
          name: 'download',
          set: MountayaScope.of(context).controlGlyphs,
          size: controlGlyphSize,
          color: color,
        ),
      ),
    ],
  );
}
