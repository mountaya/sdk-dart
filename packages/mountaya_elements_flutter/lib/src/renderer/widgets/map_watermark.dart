import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:mountaya_geo/mountaya_geo.dart';

import '../../seams/engines/device_link_opener.dart';
import 'artwork_drawing.dart';
import 'mountaya_scope.dart';

/// The Mountaya watermark a map draws in the top-left corner of its safe area
/// as Geo's `organizationWatermark` places [mark]: the artwork `watermark`,
/// its top-left corner past [corner], the safe area's, by the mark's inset, so
/// the empty margin the drawing keeps round the mark falls outside it.
///
/// A press opens Mountaya's site in the reader's language outside the
/// application, in the device's browser, through the link opener, and
/// assistive technologies read it as a link named by the word
/// `watermark.label`. It publishes nothing that hides, removes or replaces
/// it: the map draws it whatever its host does.
final class MapWatermark extends StatelessWidget {
  /// The watermark [mark] places, from the safe area's corner [corner].
  const MapWatermark({
    super.key,
    required this.mark,
    this.corner = Offset.zero,
  });

  /// Where the mark stands from the safe area's corner, what it links to and
  /// the word it is read as.
  final Watermark mark;

  /// The top-left corner of the map's safe area, in the map's logical pixels.
  final Offset corner;

  @override
  Widget build(BuildContext context) {
    final label = MountayaScope.of(context).word(mark.label);
    return Positioned(
      left: corner.dx + mark.left,
      top: corner.dy + mark.top,
      width: mark.width,
      height: mark.height,
      child: Semantics(
        link: true,
        label: label,
        excludeSemantics: true,
        onTap: _open,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: _open,
          child: ArtworkDrawing(
            name: mark.drawing,
            width: mark.width,
            height: mark.height,
          ),
        ),
      ),
    );
  }

  void _open() => unawaited(DeviceLinkOpener().open(mark.href));
}
