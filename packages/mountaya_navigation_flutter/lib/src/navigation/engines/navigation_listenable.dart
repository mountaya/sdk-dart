import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:mountaya_geo/mountaya_geo.dart';

/// A [NavigationEngine]'s state as a [ValueListenable] (SPEC.md section 8), for a
/// `ValueListenableBuilder` or a painter's `repaint:`.
///
/// It reads the engine's `state` first, so the first frame draws what the engine holds, and
/// listens to its `subscribe()` stream only while something listens to it. It never closes the
/// engine: the engine's owner does.
final class NavigationListenable extends ChangeNotifier
    implements ValueListenable<NavigationState> {
  /// A listenable over [engine].
  NavigationListenable(this.engine);

  /// The engine whose state this reads.
  final NavigationEngine<Object?> engine;

  StreamSubscription<NavigationState>? _subscription;

  @override
  NavigationState get value => engine.state;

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

/// An adapter reading a [NavigationEngine]'s state as a [ValueListenable].
///
/// It is declared on [NavigationEngine] rather than on every engine, so an app that also imports
/// `mountaya_elements_flutter`, whose `asValueListenable()` reads any engine, takes this one for a
/// navigation engine, the more specific of the two, with no ambiguity.
extension NavigationEngineValueListenable<Request>
    on NavigationEngine<Request> {
  /// This engine's state as a [ValueListenable], which follows its states while it has listeners.
  ValueListenable<NavigationState> asValueListenable() =>
      NavigationListenable(this);
}
