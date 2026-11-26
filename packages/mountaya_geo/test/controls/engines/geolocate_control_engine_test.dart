import 'dart:async';

import 'package:mountaya_geo/mountaya_geo.dart';
import 'package:test/test.dart';

/// A map whose permission read and fix answer at once, the fix failing with
/// [failure] where one is given.
final class _Map implements GeolocateControlTarget {
  _Map({required this.refused, this.failure});

  final bool refused;
  final Object? failure;

  @override
  Future<bool> isLocationRefused() async => refused;

  @override
  Future<List<double>> locate() async {
    if (failure case final failure?) throw failure;
    return [6.86, 45.83];
  }
}

/// A map whose fix answers only once [fix] completes.
final class _HeldMap implements GeolocateControlTarget {
  final Completer<List<double>> fix = Completer<List<double>>();

  @override
  Future<bool> isLocationRefused() async => false;

  @override
  Future<List<double>> locate() => fix.future;
}

void main() {
  test('states is told each change once, in order, and closes', () async {
    final engine = GeolocateControlEngine(map: _Map(refused: true));
    final told = <GeolocateControlState>[];
    final done = Completer<void>();
    final listening = engine.subscribe().listen(
      told.add,
      onDone: done.complete,
    );
    addTearDown(listening.cancel);
    await pumpEventQueue();
    await engine.locate();
    await pumpEventQueue();
    // A map that answers as the one before asks nothing to be told again.
    engine.configure(engine.state.isLive ? _Map(refused: true) : null);
    await pumpEventQueue();
    engine.close();
    await done.future;
    expect(told, const [
      GeolocateControlState(isBlocked: true, isLive: true),
      GeolocateControlState(isBusy: true, isBlocked: true, isLive: true),
      GeolocateControlState(isBlocked: true, isLive: true),
      GeolocateControlState(isLive: true),
      GeolocateControlState(isBlocked: true, isLive: true),
    ]);
  });

  test('a closed engine is inert and keeps its state', () async {
    final engine = GeolocateControlEngine(map: _Map(refused: false))..close();
    final before = engine.state;
    await engine.locate();
    engine.configure(null);
    await pumpEventQueue();
    expect(engine.state, before);
  });

  test('locate completes as the fix settles, with what a failed one failed '
      'with', () async {
    final failure = StateError('no signal');
    final engine = GeolocateControlEngine(
      map: _Map(refused: false, failure: failure),
    );
    addTearDown(engine.close);
    await expectLater(engine.locate(), throwsA(same(failure)));
    expect(engine.state.isBusy, isFalse);
    await expectLater(GeolocateControlEngine().locate(), completes);
  });

  test('a fix settling after the engine closed completes quietly', () async {
    final map = _HeldMap();
    final engine = GeolocateControlEngine(map: map);
    final located = engine.locate();
    engine.close();
    map.fix.completeError(StateError('no signal'));
    await expectLater(located, completes);
  });
}
