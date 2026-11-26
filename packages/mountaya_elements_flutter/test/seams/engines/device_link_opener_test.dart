import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mountaya_elements_flutter/src/seams/engines/device_link_opener.dart';

/// The channel the native side answers an address on.
const String _channel =
    'dev.flutter.pigeon.mountaya_elements_flutter.LinkHostApi.openUrl';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  const codec = StandardMessageCodec();

  test(
    'hands the native side the address, answering what it answers',
    () async {
      final asked = <Object?>[];
      final messenger =
          TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
      messenger.setMockMessageHandler(_channel, (message) async {
        asked.add((codec.decodeMessage(message) as List<Object?>).single);
        return codec.encodeMessage([true]);
      });
      addTearDown(() => messenger.setMockMessageHandler(_channel, null));
      expect(await DeviceLinkOpener().open('https://mountaya.com/'), isTrue);
      expect(asked, ['https://mountaya.com/']);
    },
  );

  test('answers false where no native side answers', () async {
    expect(await DeviceLinkOpener().open('https://mountaya.com/'), isFalse);
  });
}
