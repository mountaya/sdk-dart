import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:mountaya_consumer_app/sdk.dart';

/// The elements plugin's native side reads the time zone the device keeps, the one fact of the
/// reader's clock Dart cannot read, and `formatDateTime` writes an instant in it (SPEC.md
/// section 8).
///
/// A simulator and an emulator each keep a zone the tz database names.
void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets(
    'the device answers the IANA name of its zone, which writes an instant',
    (tester) async {
      final zone = await deviceTimeZone();
      expect(zone, isNotNull, reason: 'the platform names the zone it keeps');
      expect(zone, matches(RegExp(r'^[A-Za-z_+\-0-9]+(/[A-Za-z_+\-0-9]+)*$')));
      final written = formatDateTime(
        DateTime.utc(2026, 3, 14, 12),
        'en-US',
        zone ?? '',
        timeLength: TimeLength.short,
      );
      expect(written, isNotNull, reason: 'the tz database holds `$zone`');
      // Asked again, it reads the platform again and answers the same zone.
      expect(await deviceTimeZone(), zone);
    },
  );
}
