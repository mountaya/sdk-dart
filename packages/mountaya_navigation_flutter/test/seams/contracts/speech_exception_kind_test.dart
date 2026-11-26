import 'package:flutter_test/flutter_test.dart';
import 'package:mountaya_navigation_flutter/mountaya_navigation_flutter.dart';

void main() {
  test('each kind is spelled as sdk-kotlin and sdk-swift spell theirs', () {
    expect(
      [
        SpeechExceptionKind.engineUnavailable,
        SpeechExceptionKind.audioRefused,
      ].map((kind) => kind.value),
      ['engineUnavailable', 'audioRefused'],
    );
  });

  test('a switch over the kinds ends in a default arm, which a kind a later '
      'build adds reaches', () {
    String read(SpeechExceptionKind kind) => switch (kind) {
      SpeechExceptionKind.audioRefused => 'refused',
      _ => 'other',
    };

    expect(read(SpeechExceptionKind.audioRefused), 'refused');
    expect(read('voiceLost' as SpeechExceptionKind), 'other');
  });
}
