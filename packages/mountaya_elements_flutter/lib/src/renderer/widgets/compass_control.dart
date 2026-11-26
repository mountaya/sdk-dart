import 'package:flutter/widgets.dart';

import '../../map/engines/map_engine.dart';
import '../rules/scope_word.dart';
import 'compass_rose.dart';
import 'control_button.dart';
import 'control_chip.dart';
import 'map_state_builder.dart';

/// A control that turns a map back to north and level, and reads its bearing:
/// its rose turns against the camera's bearing so it keeps pointing north
/// (`map.camera.control-moves`).
///
/// ```dart
/// CompassControl(map: map)
/// ```
///
/// A press drives [map], `MapEngine.resetNorth`, unless the app hands [onTap]
/// in its place, which a press then calls alone; with neither a map nor a
/// handler it is inert, and its rose points up. The reset eases the camera,
/// and moves it at once where the reader turned animations off
/// (`MediaQuery.disableAnimationsOf`). [enabled] false disables it.
/// Its words are the scope's, `controls.compass` naming it and
/// `tooltips.compass` describing it, each replaced by [strings] where it
/// names the word's path.
final class CompassControl extends StatelessWidget {
  /// The compass of [map].
  const CompassControl({
    super.key,
    this.map,
    this.enabled = true,
    this.onTap,
    this.strings,
  });

  /// The map the compass turns and reads, or `null` for none.
  final MapEngine? map;

  /// Whether it may be pressed at all.
  final bool enabled;

  /// Called on a press, in place of the map's reset, where the app hands one.
  final VoidCallback? onTap;

  /// Words replacing the scope's, keyed by their path, `controls.compass`.
  final Map<String, String>? strings;

  @override
  Widget build(BuildContext context) {
    final map = this.map;
    final reducesMotion = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    return MapStateBuilder<double>(
      map: map,
      select: (state) => state.camera.bearing,
      builder: (context, bearing) => ControlChip(
        isRound: true,
        children: [
          ControlButton(
            label: scopeWord(context, 'controls.compass', strings),
            help: scopeWord(context, 'tooltips.compass.description', strings),
            enabled: enabled,
            onTap:
                onTap ??
                (map == null
                    ? null
                    : () => (map..reducesMotion = reducesMotion).resetNorth()),
            face: (_) => CompassRose(bearing: bearing ?? 0),
          ),
        ],
      ),
    );
  }
}
