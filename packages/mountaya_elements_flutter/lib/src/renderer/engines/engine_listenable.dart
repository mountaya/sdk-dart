import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:mountaya_geo/mountaya_geo.dart';

/// An [Engine]'s state as a [ValueListenable] (SPEC.md section 8), for a
/// `ValueListenableBuilder` or a painter's `repaint:`.
///
/// It reads the engine's `state` first, so the first frame draws what the engine holds, where a
/// `StreamBuilder` given no `initialData` draws nothing. It listens to the engine's `subscribe()` stream only
/// while something listens to it, and stops when the last listener leaves. It never closes the
/// engine: the engine's owner does.
final class EngineListenable<S> extends ChangeNotifier
    implements ValueListenable<S> {
  /// A listenable over [engine].
  EngineListenable(this.engine);

  /// The engine whose state this reads.
  final Engine<S> engine;

  StreamSubscription<S>? _subscription;

  @override
  S get value => engine.state;

  @override
  void addListener(VoidCallback listener) {
    final first = !hasListeners;
    super.addListener(listener);
    if (first) {
      _subscription = engine.subscribe().listen((_) => notifyListeners());
    }
  }

  @override
  void removeListener(VoidCallback listener) {
    super.removeListener(listener);
    if (!hasListeners) _stop();
  }

  @override
  void dispose() {
    _stop();
    super.dispose();
  }

  void _stop() {
    final subscription = _subscription;
    _subscription = null;
    if (subscription != null) unawaited(subscription.cancel());
  }
}

/// An adapter reading an [Engine]'s state as a [ValueListenable].
extension EngineValueListenable<S> on Engine<S> {
  /// This engine's state as a [ValueListenable], which follows [Engine.subscribe] while it has
  /// listeners.
  ValueListenable<S> asValueListenable() => EngineListenable<S>(this);
}
