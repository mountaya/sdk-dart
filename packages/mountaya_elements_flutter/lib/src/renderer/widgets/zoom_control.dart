import 'package:flutter/widgets.dart';
import 'package:mountaya_geo/mountaya_geo.dart';

import '../../map/engines/map_engine.dart';
import '../rules/scope_word.dart';
import 'control_button.dart';
import 'control_chip.dart';
import 'glyph.dart';
import 'map_state_builder.dart';
import 'mountaya_scope.dart';

/// A map's zoom in and zoom out, one chip, zoom in above zoom out, each a
/// step of the camera (`map.camera.control-moves`).
///
/// ```dart
/// ZoomControl(map: map)
/// ```
///
/// Each half drives [map], `MapEngine.zoomIn` and `MapEngine.zoomOut`,
/// unless the app hands a handler in its place, [onZoomInTap] or
/// [onZoomOutTap], which a press then calls alone; a half with neither a map
/// nor a handler is inert. A step eases the camera, and moves it at once
/// where the reader turned animations off (`MediaQuery.disableAnimationsOf`).
/// Each half follows the map's zoom window whoever answers its press: zoom in
/// is disabled while the camera stands at the window's ceiling, and zoom out
/// at its floor (Geo's `zoomLimitReached` and `zoomControlsDisabled`).
/// [enabled] false disables both.
///
/// Its words are the scope's, `controls.zoomIn` and `controls.zoomOut`
/// naming each half and the `tooltips` describing it, each replaced by
/// [strings] where it names the word's path; its glyphs are the scope's
/// control set, and its colours the scope's tokens.
final class ZoomControl extends StatelessWidget {
  /// The zoom pair of [map].
  const ZoomControl({
    super.key,
    this.map,
    this.enabled = true,
    this.onZoomInTap,
    this.onZoomOutTap,
    this.strings,
  });

  /// The map the halves step, or `null` for none.
  final MapEngine? map;

  /// Whether either half may be pressed at all.
  final bool enabled;

  /// Called on a press on zoom in, in place of the map's step, where the app
  /// hands one.
  final VoidCallback? onZoomInTap;

  /// Called on a press on zoom out, in place of the map's step, where the app
  /// hands one.
  final VoidCallback? onZoomOutTap;

  /// Words replacing the scope's, keyed by their path, `controls.zoomIn`.
  final Map<String, String>? strings;

  @override
  Widget build(BuildContext context) {
    final set = MountayaScope.of(context).controlGlyphs;
    return MapStateBuilder<List<ZoomStep>>(
      map: map,
      select: (state) => zoomControlsDisabled(
        zoomLimitReached(state.camera.zoom, state.zoomBounds),
      ),
      builder: (context, disabled) {
        final steps = disabled ?? const <ZoomStep>[];
        final reducesMotion =
            MediaQuery.maybeDisableAnimationsOf(context) ?? false;
        final map = this.map;
        final zoomIn =
            onZoomInTap ??
            (map == null
                ? null
                : () => (map..reducesMotion = reducesMotion).zoomIn());
        final zoomOut =
            onZoomOutTap ??
            (map == null
                ? null
                : () => (map..reducesMotion = reducesMotion).zoomOut());
        return ControlChip(
          children: [
            ControlButton(
              label: scopeWord(context, 'controls.zoomIn', strings),
              help: scopeWord(context, 'tooltips.zoomIn.description', strings),
              enabled: enabled && !steps.contains(ZoomStep.zoomIn),
              onTap: zoomIn,
              face: (color) => Glyph(
                name: 'zoom-in',
                set: set,
                size: controlGlyphSize,
                color: color,
              ),
            ),
            ControlButton(
              label: scopeWord(context, 'controls.zoomOut', strings),
              help: scopeWord(context, 'tooltips.zoomOut.description', strings),
              enabled: enabled && !steps.contains(ZoomStep.zoomOut),
              onTap: zoomOut,
              face: (color) => Glyph(
                name: 'zoom-out',
                set: set,
                size: controlGlyphSize,
                color: color,
              ),
            ),
          ],
        );
      },
    );
  }
}
