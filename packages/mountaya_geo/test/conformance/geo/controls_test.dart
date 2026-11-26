import 'dart:async';

import 'package:mountaya_geo/mountaya_geo.dart';
import 'package:mountaya_tool/conformance.dart';
import 'package:test/test.dart';

/// What a refused fix, or a read that fails, completes with.
final class _Refused implements Exception {
  const _Refused(this.reason);

  final String reason;

  @override
  String toString() => 'Refused($reason)';
}

/// One map a locate control stands over, every read and fix it is sent held
/// in its [_LocateMaps].
final class _LocateMap implements GeolocateControlTarget {
  _LocateMap(this.name, this.maps);

  final String name;
  final _LocateMaps maps;

  @override
  Future<List<double>> locate() {
    final fix = Completer<List<double>>();
    maps.fixes.add((name, fix));
    return fix.future;
  }

  @override
  Future<bool> isLocationRefused() {
    final read = Completer<bool>();
    maps.reads.add((name, read));
    return read.future;
  }
}

/// The maps a case names, every permission read and every fix numbered from
/// 0 in the order sent, across maps, and held until a step settles it.
final class _LocateMaps {
  final Map<String, _LocateMap> _named = {};
  final List<(String, Completer<bool>)> reads = [];
  final List<(String, Completer<List<double>>)> fixes = [];

  /// The map [name] names, made the first time it is named.
  _LocateMap map(String name) =>
      _named.putIfAbsent(name, () => _LocateMap(name, this));

  /// Answers the read [read] with the standing permission [answer].
  void answer(int read, String answer) {
    if (read < 0 || read >= reads.length || reads[read].$2.isCompleted) {
      fail('the permission read $read was never sent, or answered');
    }
    final held = reads[read].$2;
    switch (answer) {
      case 'denied':
        held.complete(true);
      case 'granted' || 'prompt' || 'unknown':
        held.complete(false);
      case 'fails':
        held.completeError(const _Refused('the seam could not say'));
      default:
        fail('`$answer` is no permission');
    }
  }

  /// Settles the fix [fix] with [answer], `located` or the reason it was
  /// refused.
  void settle(int fix, String answer) {
    if (fix < 0 || fix >= fixes.length || fixes[fix].$2.isCompleted) {
      fail('the fix $fix was never sent, or answered');
    }
    final held = fixes[fix].$2;
    switch (answer) {
      case 'located':
        held.complete([6.86, 45.83]);
      case 'denied' || 'no_api' || 'unavailable':
        held.completeError(_Refused(answer));
      default:
        fail('`$answer` is no fix answer');
    }
  }

  /// Answers everything still held, so nothing waits for ever once a case
  /// ends.
  void release() {
    for (final (_, read) in reads) {
      if (!read.isCompleted) read.complete(false);
    }
    for (final (_, fix) in fixes) {
      if (!fix.isCompleted) fix.completeError(const _Refused('released'));
    }
  }
}

String _text(Map<String, Object?> step, String key) => switch (step[key]) {
  final String value => value,
  final other => fail('`$key` is no text: $other'),
};

int _whole(Map<String, Object?> step, String key) => switch (step[key]) {
  final int value => value,
  final double value when value == value.truncateToDouble() => value.toInt(),
  final other => fail('`$key` is no whole number: $other'),
};

void main() {
  conformance('geo.controls.geolocate-state', (c) async {
    final maps = _LocateMaps();
    final engine = GeolocateControlEngine();
    var reported = 0;
    final snapshots = <Object?>[];
    final steps = switch (c.inputMap['steps']) {
      final List<Object?> steps => steps,
      final other => fail('`steps` is no list: $other'),
    };
    try {
      for (final item in steps) {
        final step = switch (item) {
          final Map<String, Object?> step => step,
          final other => fail('a step is no object: $other'),
        };
        switch (_text(step, 'step')) {
          case 'map':
            engine.configure(switch (step['map']) {
              final String name => maps.map(name),
              _ => null,
            });
          case 'press':
            unawaited(
              engine.locate().then<void>(
                (_) {},
                onError: (Object _) => reported += 1,
              ),
            );
          case 'fix':
            maps.settle(_whole(step, 'fix'), _text(step, 'answer'));
          case 'permission':
            maps.answer(_whole(step, 'read'), _text(step, 'answer'));
          case final other:
            fail('`$other` is no step');
        }
        await pumpEventQueue();
        final state = engine.state;
        snapshots.add({
          'blocked': state.isBlocked,
          'busy': state.isBusy,
          'live': state.isLive,
          'reported': reported,
        });
      }
    } finally {
      engine.close();
      maps.release();
      await pumpEventQueue();
    }
    expectAgrees({
      'fixes': [for (final (name, _) in maps.fixes) name],
      'reads': [for (final (name, _) in maps.reads) name],
      'snapshots': snapshots,
    }, c.expect);
  });
}
