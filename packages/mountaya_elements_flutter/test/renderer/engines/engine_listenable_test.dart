import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:mountaya_elements_flutter/src/renderer/engines/engine_listenable.dart';
import 'package:mountaya_geo/mountaya_geo.dart';

final class _Counter implements Engine<int> {
  final StreamController<int> _states = StreamController<int>.broadcast();
  int _state = 0;

  bool get isListened => _states.hasListener;

  void increment() => _states.add(++_state);

  @override
  int get state => _state;

  @override
  Stream<int> subscribe() => _states.stream;

  @override
  void close() => unawaited(_states.close());
}

void main() {
  test(
    'reads the state first, and follows it only while listened to',
    () async {
      final engine = _Counter()..increment();
      final listenable = engine.asValueListenable();
      expect(listenable.value, 1);
      expect(engine.isListened, isFalse);
      var told = 0;
      void listener() => told++;
      listenable.addListener(listener);
      expect(engine.isListened, isTrue);
      engine.increment();
      await Future<void>.delayed(Duration.zero);
      expect(told, 1);
      expect(listenable.value, 2);
      listenable.removeListener(listener);
      expect(engine.isListened, isFalse);
      engine.close();
    },
  );
}
