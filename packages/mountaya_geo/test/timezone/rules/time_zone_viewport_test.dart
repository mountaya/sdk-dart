import 'package:mountaya_geo/mountaya_geo.dart';
import 'package:test/test.dart';

/// The contract states `geo.timezone.viewport`'s table in its fixture's
/// constants, `zoneViewports` and `reportedZoneNames`, which the conformance
/// runner holds value for value; these are the edges its description names.
void main() {
  test('every zone of a country answers a viewport, not only the cases', () {
    for (final zone in ['Europe/Berlin', 'America/New_York', 'Asia/Shanghai']) {
      expect(timeZoneViewport(zone), isNotNull, reason: zone);
    }
  });

  test('a link no runtime reports and a zone of no country answer none', () {
    for (final zone in ['US/Pacific', 'Etc/UTC', 'Antarctica/Casey', 'UTC']) {
      expect(timeZoneViewport(zone), isNull, reason: zone);
    }
  });

  test('a name a runtime reports in another form answers by its own zone', () {
    expect(timeZoneViewport('Europe/Kyiv'), timeZoneViewport('Europe/Kiev'));
    expect(
      timeZoneViewport('America/Toronto'),
      timeZoneViewport('America/Montreal'),
    );
    expect(
      timeZoneViewport('Asia/Ho_Chi_Minh'),
      timeZoneViewport('Asia/Saigon'),
    );
    expect(timeZoneViewport('Europe/Kyiv'), isNotNull);
  });

  test('Macquarie Island, filed under Antarctica, opens on Australia', () {
    expect(
      timeZoneViewport('Antarctica/Macquarie'),
      const MapViewport(center: [133.7751, -25.2744], zoom: 3),
    );
  });

  // `CONTRACT-GAPS.md` asks whether letter case and white space around a name
  // are read: a name matches exactly, letter case included.
  test('a name is matched exactly, letter case and white space included', () {
    expect(timeZoneViewport('Europe/Zurich'), isNotNull);
    for (final zone in [
      'europe/zurich',
      'EUROPE/ZURICH',
      ' Europe/Zurich',
      'Europe/Zurich ',
      'Europe/Zurich\n',
      'asia/calcutta',
    ]) {
      expect(timeZoneViewport(zone), isNull, reason: zone);
    }
  });
}
