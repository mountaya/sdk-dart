/// What Trail shows of a navigation: the controls that start and end it, and where it stands.
library;

import 'package:flutter/widgets.dart';

import 'words.dart';

/// Trail's accent, which a pressed control and a switch turned on are drawn in.
const Color trailAccent = Color(0xff1c7ed6);

/// The top of Trail's sheet: Replay and Start while no navigation runs; the instruction of the
/// maneuver ahead, the distance, time and arrival left, and Stop while one does; and the arrival,
/// with Stop, once the traveller has arrived.
///
/// Each is found by its accessibility identifier.
class NavigationPanel extends StatelessWidget {
  /// The panel for a navigation that [isRunning] or [hasArrived], or neither.
  const NavigationPanel({
    super.key,
    required this.isRunning,
    required this.hasArrived,
    required this.instruction,
    required this.progress,
    required this.replaying,
    required this.canStart,
    required this.onReplayToggled,
    required this.onStart,
    required this.onStop,
  });

  /// Whether a navigation runs, from Start until Stop.
  final bool isRunning;

  /// Whether the traveller has arrived at the end of the route, which stays shown until Stop.
  final bool hasArrived;

  /// The sentence of the maneuver ahead, the departure's before the first position is read, or
  /// `null` before a route lands.
  final String? instruction;

  /// The distance and the time left and the arrival time, or `null` before a position is read.
  final String? progress;

  /// Whether Replay is on, so the next navigation walks the route rather than reading the device.
  final bool replaying;

  /// Whether Start can start one: the itinerary to follow is known.
  final bool canStart;

  /// Called when the reader turned Replay on or off.
  final ValueChanged<bool> onReplayToggled;

  /// Called when the reader pressed Start.
  final VoidCallback onStart;

  /// Called when the reader pressed Stop.
  final VoidCallback onStop;

  @override
  Widget build(BuildContext context) {
    final style = DefaultTextStyle.of(context).style;
    if (!isRunning) {
      return Row(
        children: [
          Expanded(
            child: _ReplaySwitch(value: replaying, onToggled: onReplayToggled),
          ),
          const SizedBox(width: 12),
          _Control(
            identifier: 'trail.start',
            label: Words.start,
            enabled: canStart,
            onTap: onStart,
          ),
        ],
      );
    }
    final said = instruction;
    final left = progress;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              if (hasArrived)
                Semantics(
                  identifier: 'trail.arrived',
                  container: true,
                  child: Text(
                    Words.arrived,
                    style: style.copyWith(
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                )
              else if (said != null)
                Semantics(
                  identifier: 'trail.instruction',
                  container: true,
                  liveRegion: true,
                  child: Text(
                    said,
                    style: style.copyWith(
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              if (!hasArrived && left != null)
                Padding(
                  padding: const EdgeInsets.only(top: 4),
                  child: Text(
                    left,
                    style: style.copyWith(
                      fontSize: 14,
                      color: const Color(0xff495057),
                    ),
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(width: 12),
        _Control(
          identifier: 'trail.stop',
          label: Words.stop,
          enabled: true,
          onTap: onStop,
        ),
      ],
    );
  }
}

/// A button: [label] on the accent, 48 logical pixels tall, the touch target both platforms
/// name.
class _Control extends StatelessWidget {
  const _Control({
    required this.identifier,
    required this.label,
    required this.enabled,
    required this.onTap,
  });

  final String identifier;
  final String label;
  final bool enabled;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Semantics(
    identifier: identifier,
    button: true,
    enabled: enabled,
    container: true,
    excludeSemantics: true,
    label: label,
    onTap: enabled ? onTap : null,
    child: GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: enabled ? onTap : null,
      child: Container(
        constraints: const BoxConstraints(minWidth: 96, minHeight: 48),
        alignment: Alignment.center,
        padding: const EdgeInsets.symmetric(horizontal: 20),
        decoration: BoxDecoration(
          color: enabled ? trailAccent : const Color(0xffadb5bd),
          borderRadius: BorderRadius.circular(24),
        ),
        child: Text(
          label,
          style: DefaultTextStyle.of(context).style.copyWith(
            color: const Color(0xffffffff),
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    ),
  );
}

/// The Replay switch: its word and a track whose thumb stands right, on the accent, while
/// [value].
class _ReplaySwitch extends StatelessWidget {
  const _ReplaySwitch({required this.value, required this.onToggled});

  final bool value;
  final ValueChanged<bool> onToggled;

  @override
  Widget build(BuildContext context) => Semantics(
    identifier: 'trail.replay',
    toggled: value,
    container: true,
    excludeSemantics: true,
    label: Words.replay,
    onTap: () => onToggled(!value),
    child: GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () => onToggled(!value),
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 48),
        child: Row(
          children: [
            DecoratedBox(
              decoration: BoxDecoration(
                color: value ? trailAccent : const Color(0xffced4da),
                borderRadius: BorderRadius.circular(14),
              ),
              child: SizedBox(
                width: 48,
                height: 28,
                child: Align(
                  alignment: value
                      ? Alignment.centerRight
                      : Alignment.centerLeft,
                  child: const Padding(
                    padding: EdgeInsets.all(3),
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        color: Color(0xffffffff),
                        shape: BoxShape.circle,
                      ),
                      child: SizedBox(width: 22, height: 22),
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 10),
            const Text(Words.replay),
          ],
        ),
      ),
    ),
  );
}
