import 'dart:async';

import '../../state/contracts/engine.dart';
import '../contracts/geolocate_control_state.dart';
import '../contracts/geolocate_control_target.dart';

/// The state of a control that centres a map on the device
/// (`geo.controls.geolocate-state`): whether a fix is out, whether location
/// stands refused, and whether a press has a map to ask.
///
/// - **Busy from a press until its fix settles.** Each press asks the map for
///   one fix, and the control is busy while any fix it asked for is out, a
///   map replaced meanwhile included.
/// - **Live after a refusal.** A refusal changes nothing a press needs, so the
///   control stays pressable: a disabled control offers no way back, where a
///   live one can say where the setting is and be pressed again once it
///   changed.
/// - **Blocked only on the permission's word.** The standing permission is
///   read through the map, which prompts nobody, when the control comes to
///   stand over a map and again once each fix asked of that map settles while
///   it still stands over it, and the control says location is blocked while
///   the latest read answers refused. A fix that timed out or found no signal
///   fails with location still allowed, and is no refusal of the permission.
///   A read that fails says nothing is refused, one that never answers leaves
///   what was said as it stood, an answer from an earlier read or from a map
///   the control no longer stands over lands nowhere, and a control standing
///   over another map, or none, says nothing is blocked until its permission
///   is read.
///
/// ```dart
/// final control = GeolocateControlEngine(map: map);
/// try {
///   await control.locate();
/// } on Object catch (error) {
///   shown = error;
/// }
/// ```
///
/// It reads the permission as soon as it is handed a map, by its constructor
/// as by [configure], and keeps no time: it only awaits the futures its map
/// hands it. [subscribe]'s stream is told a state only where it differs from the one
/// before it. Closing the engine cancels nothing it asked for and lands
/// nothing more; a closed engine is inert. The engine is closed by whoever
/// constructed it, and it closes no map it was handed.
final class GeolocateControlEngine implements Engine<GeolocateControlState> {
  /// A control standing over [map], or over none, which reads [map]'s
  /// permission at once.
  GeolocateControlEngine({GeolocateControlTarget? map})
    : _map = map,
      _state = GeolocateControlState(isLive: map != null) {
    _readPermission();
  }

  final StreamController<GeolocateControlState> _states =
      StreamController<GeolocateControlState>.broadcast();

  GeolocateControlState _state;

  /// The map the control stands over, or `null` for none.
  GeolocateControlTarget? _map;

  /// How many fixes the control asked for are still out.
  int _fixesOut = 0;

  /// The number of the latest permission read, the one alone whose answer
  /// lands.
  int _latestRead = 0;

  bool _closed = false;

  /// What the control shows now.
  @override
  GeolocateControlState get state => _state;

  /// Every change of [state], in order, as a broadcast stream: a listener is
  /// told the changes after it subscribes, never the state it subscribed on,
  /// so a reader takes [state] first.
  @override
  Stream<GeolocateControlState> subscribe() => _states.stream;

  /// Stands the control over [map], or over none.
  ///
  /// The map it already stands over changes nothing; another one, `null`
  /// included, drops every read still out, says nothing is blocked, and reads
  /// the new map's permission. A fix still out stays the control's own.
  void configure(GeolocateControlTarget? map) {
    if (_closed || identical(map, _map)) return;
    _map = map;
    _latestRead += 1;
    _commit(GeolocateControlState(isBusy: _state.isBusy, isLive: map != null));
    _readPermission();
  }

  /// Asks the map the control stands over for one fix, and completes once it
  /// settles; with no map, and on a closed engine, it asks nothing and
  /// completes at once.
  ///
  /// Once the fix settles the permission is read again through that map,
  /// while the control still stands over it, and a fix that failed completes
  /// with what the map failed with, unless the engine was closed by then,
  /// which completes it quietly.
  Future<void> locate() async {
    final map = _map;
    if (map == null || _closed) return;
    _fixesOut += 1;
    _commit(
      GeolocateControlState(
        isBusy: true,
        isBlocked: _state.isBlocked,
        isLive: _state.isLive,
      ),
    );
    (Object, StackTrace)? failure;
    try {
      await map.locate();
    } on Object catch (error, stack) {
      failure = (error, stack);
    }
    if (_closed) return;
    _fixesOut -= 1;
    _commit(
      GeolocateControlState(
        isBusy: _fixesOut > 0,
        isBlocked: _state.isBlocked,
        isLive: _state.isLive,
      ),
    );
    // A fix that settled may have changed the standing answer: a prompt the
    // reader refused now stands refused, and a setting they changed back
    // stands allowed.
    if (identical(map, _map)) _readPermission();
    if (failure case (final error, final stack)) {
      Error.throwWithStackTrace(error, stack);
    }
  }

  /// Stops the engine for good: no answer lands after it, no failure is handed
  /// on, and every later command does nothing.
  ///
  /// The state stays as it was, and [subscribe]'s stream is closed.
  @override
  void close() {
    if (_closed) return;
    _closed = true;
    _latestRead += 1;
    _map = null;
    unawaited(_states.close());
  }

  /// Reads the standing permission of the map the control stands over, and
  /// writes its answer while the read is still the latest.
  void _readPermission() {
    final map = _map;
    if (map == null || _closed) return;
    _latestRead += 1;
    unawaited(_settleRead(map, _latestRead));
  }

  Future<void> _settleRead(GeolocateControlTarget map, int read) async {
    bool isRefused;
    try {
      isRefused = await map.isLocationRefused();
    } on Object {
      isRefused = false;
    }
    if (_closed || _latestRead != read) return;
    _commit(
      GeolocateControlState(
        isBusy: _state.isBusy,
        isBlocked: isRefused,
        isLive: _state.isLive,
      ),
    );
  }

  /// Holds [next] and tells [subscribe]'s stream, where it differs from the state held.
  void _commit(GeolocateControlState next) {
    if (next == _state) return;
    _state = next;
    if (!_states.isClosed) _states.add(next);
  }
}
