import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mountaya_elements_flutter/mountaya_elements_flutter.dart';

/// The channel the native side answers the time zone on.
const String _channel =
    'dev.flutter.pigeon.mountaya_elements_flutter.TimeZoneHostApi.readTimeZone';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  const codec = StandardMessageCodec();
  final messenger =
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;

  void answer(Object? Function() reading) {
    messenger.setMockMessageHandler(
      _channel,
      (message) async => codec.encodeMessage([reading()]),
    );
    addTearDown(() => messenger.setMockMessageHandler(_channel, null));
  }

  test('answers the name the native side reads, afresh at each call', () async {
    var zone = 'Europe/Paris';
    answer(() => zone);
    expect(await deviceTimeZone(), 'Europe/Paris');
    zone = 'America/Denver';
    expect(await deviceTimeZone(), 'America/Denver');
  });

  test('answers null where the platform names no zone', () async {
    answer(() => null);
    expect(await deviceTimeZone(), isNull);
    answer(() => '');
    expect(await deviceTimeZone(), isNull);
  });

  test(
    'answers null, throwing nothing, where no native side answers',
    () async {
      expect(await deviceTimeZone(), isNull);
    },
  );

  test(
    'a zone states the device\'s time zone in place of the platform\'s',
    () async {
      answer(() => 'Europe/Paris');
      expect(
        await withDeviceTimeZone('Asia/Tokyo', deviceTimeZone),
        'Asia/Tokyo',
      );
      expect(await withDeviceTimeZone(null, deviceTimeZone), isNull);
      // The innermost zone's statement stands.
      expect(
        await withDeviceTimeZone(
          'Asia/Tokyo',
          () => withDeviceTimeZone('Pacific/Auckland', deviceTimeZone),
        ),
        'Pacific/Auckland',
      );
    },
  );
}
