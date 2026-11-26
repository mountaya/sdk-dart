import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:mountaya_geo/mountaya_geo.dart';

import '../../map/engines/map_engine.dart';
import '../engines/engine_listenable.dart';
import '../rules/scope_word.dart';
import 'control_button.dart';
import 'control_chip.dart';
import 'glyph.dart';
import 'mountaya_scope.dart';

/// A control that centres a map on the device, framing the box a fix's accuracy
/// spans (`map.camera.locate`), and says what its fix and the standing
/// permission say.
///
/// ```dart
/// GeolocateControl(map: map, onError: (error) => setState(() => failed = error))
/// ```
///
/// It shows a `GeolocateControlEngine` standing over [map], which it makes
/// and closes: drawn in the `accent` from a press until every fix it asked
/// for settles, and live after a refusal, since a live control can say where
/// the setting is and be pressed again once it changed. It never asks the
/// reader for location access: while the standing permission, read without
/// prompting when it comes to stand over a map and again once each fix
/// settles, answers refused, the action it reads out says location is
/// blocked and to allow it in the settings
/// (`tooltips.geolocate.deniedDescription`); a fix that found no signal
/// keeps the ordinary one.
///
/// A press asks the map for one fix, unless the app hands [onTap] in its
/// place, which a press then calls alone, for an app that runs its own flow,
/// a prompt of its own among it; [isLocating] then says when its fix is out,
/// since the control tracks only its own. The camera eases to the fix, and
/// moves at once where the reader turned animations off
/// (`MediaQuery.disableAnimationsOf`). [onError] is handed each fix of
/// the control's that fails, the map's `MapException` naming the reason.
/// With neither a map nor a handler it is inert, and [enabled] false
/// disables it. Its words are the scope's, `controls.geolocate` naming it
/// and `tooltips.geolocate` describing it, each replaced by [strings] where
/// it names the word's path.
final class GeolocateControl extends StatefulWidget {
  /// The locate control of [map].
  const GeolocateControl({
    super.key,
    this.map,
    this.enabled = true,
    this.isLocating,
    this.onTap,
    this.onError,
    this.strings,
  });

  /// The map a press locates on, or `null` for none.
  final MapEngine? map;

  /// Whether it may be pressed at all.
  final bool enabled;

  /// Whether the app's own fix is out, where the app runs its own flow, or
  /// `null` for the control's word.
  final bool? isLocating;

  /// Called on a press, in place of the map's fix, where the app hands one.
  final VoidCallback? onTap;

  /// Called with each fix of the control's that fails.
  final void Function(Object error)? onError;

  /// Words replacing the scope's, keyed by their path, `controls.geolocate`.
  final Map<String, String>? strings;

  @override
  State<GeolocateControl> createState() => _GeolocateControlState();
}

final class _GeolocateControlState extends State<GeolocateControl> {
  GeolocateControlEngine? _engine;
  EngineListenable<GeolocateControlState>? _states;

  @override
  void initState() {
    super.initState();
    final engine = GeolocateControlEngine(map: widget.map);
    _engine = engine;
    _states = EngineListenable<GeolocateControlState>(engine);
  }

  @override
  void didUpdateWidget(GeolocateControl oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!identical(oldWidget.map, widget.map)) {
      _engine?.configure(widget.map);
    }
  }

  @override
  void dispose() {
    _states?.dispose();
    _engine?.close();
    super.dispose();
  }

  void _press() {
    if (widget.onTap case final onTap?) {
      onTap();
      return;
    }
    widget.map?.reducesMotion =
        MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    final located = _engine?.locate();
    if (located == null) return;
    // Nobody awaits the fix: a failed one is handed to the control's handler,
    // and dropped where it has none, as a press settles nothing else.
    unawaited(
      located.then<void>(
        (_) {},
        onError: (Object error) {
          if (mounted) widget.onError?.call(error);
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final states = _states;
    if (states == null) return const SizedBox.shrink();
    return ValueListenableBuilder<GeolocateControlState>(
      valueListenable: states,
      builder: (context, state, _) => ControlChip(
        children: [
          ControlButton(
            label: scopeWord(context, 'controls.geolocate', widget.strings),
            help: scopeWord(
              context,
              state.isBlocked
                  ? 'tooltips.geolocate.deniedDescription'
                  : 'tooltips.geolocate.description',
              widget.strings,
            ),
            enabled: widget.enabled,
            isBusy: widget.isLocating ?? state.isBusy,
            onTap: widget.map != null || widget.onTap != null ? _press : null,
            face: (color) => Glyph(
              name: 'geolocate',
              set: MountayaScope.of(context).controlGlyphs,
              size: controlGlyphSize,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}
