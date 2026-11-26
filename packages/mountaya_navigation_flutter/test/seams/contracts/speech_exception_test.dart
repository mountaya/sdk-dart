import 'package:flutter_test/flutter_test.dart';
import 'package:mountaya_navigation_flutter/mountaya_navigation_flutter.dart';

void main() {
  test('each failure says what happened and ends on what to do', () {
    expect(
      const SpeechException(
        SpeechExceptionKind.engineUnavailable,
        detail: 'TextToSpeech started with status -1',
      ).message,
      allOf(
        contains('did not start'),
        contains('(TextToSpeech started with status -1)'),
        contains('NavigationVoice'),
      ),
    );
    expect(
      const SpeechException(SpeechExceptionKind.audioRefused).message,
      allOf(contains('said'), contains('UIBackgroundModes')),
    );
    expect(
      const SpeechException(SpeechExceptionKind.audioRefused).message,
      isNot(contains('(')),
    );
  });

  test('a failure this build does not know is named by its kind', () {
    final later = const SpeechException('voiceLost' as SpeechExceptionKind);

    expect(later.message, contains('(voiceLost)'));
    expect(later.toString(), startsWith('SpeechException(voiceLost): '));
  });

  test('two are equal where they hold one kind and one detail', () {
    const refused = SpeechException(
      SpeechExceptionKind.audioRefused,
      detail: 'NSOSStatusErrorDomain 561017449',
    );

    expect(
      refused,
      const SpeechException(
        SpeechExceptionKind.audioRefused,
        detail: 'NSOSStatusErrorDomain 561017449',
      ),
    );
    expect(
      refused.hashCode,
      const SpeechException(
        SpeechExceptionKind.audioRefused,
        detail: 'NSOSStatusErrorDomain 561017449',
      ).hashCode,
    );
    expect(
      refused,
      isNot(const SpeechException(SpeechExceptionKind.audioRefused)),
    );
  });
}
