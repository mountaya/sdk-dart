import 'dart:ui' as ui;

import 'package:flutter_test/flutter_test.dart';
import 'package:mountaya_elements_flutter/src/seams/engines/device_language.dart';

void main() {
  test('a zone states the device\'s language in place of the platform\'s', () {
    expect(withDeviceLanguage('fr-CH', deviceLanguage), 'fr-CH');
    expect(withDeviceLanguage(null, deviceLanguage), isNull);
    // The innermost zone's statement stands.
    expect(
      withDeviceLanguage('de', () => withDeviceLanguage('it', deviceLanguage)),
      'it',
    );
  });

  test('outside a stating zone it reads the platform\'s first locale, and '
      'none where the platform names no language', () {
    final tag = ui.PlatformDispatcher.instance.locale.toLanguageTag();
    expect(deviceLanguage(), tag == 'und' ? isNull : tag);
  });
}
