import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mountaya_elements_flutter/src/renderer/rules/touch_target.dart';

void main() {
  test(
    '44 points on Apple\'s platforms, 48 density-independent pixels on others',
    () {
      expect(touchTarget(TargetPlatform.iOS), 44);
      expect(touchTarget(TargetPlatform.macOS), 44);
      expect(touchTarget(TargetPlatform.android), 48);
      expect(touchTarget(TargetPlatform.fuchsia), 48);
      expect(touchTarget(TargetPlatform.linux), 48);
      expect(touchTarget(TargetPlatform.windows), 48);
    },
  );
}
