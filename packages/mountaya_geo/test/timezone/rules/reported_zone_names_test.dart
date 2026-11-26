import 'package:mountaya_geo/src/timezone/rules/reported_zone_names.dart';
import 'package:mountaya_geo/src/timezone/rules/zone_viewports.dart';
import 'package:test/test.dart';

void main() {
  test('a name a runtime reports in another form is no zone of the table', () {
    for (final name in reportedZoneNames.keys) {
      expect(zoneViewports.containsKey(name), isFalse, reason: name);
    }
  });

  test('every name a runtime reports answers a zone the table holds', () {
    for (final MapEntry(key: name, value: zone) in reportedZoneNames.entries) {
      expect(zoneViewports.containsKey(zone), isTrue, reason: '$name: $zone');
    }
  });
}
