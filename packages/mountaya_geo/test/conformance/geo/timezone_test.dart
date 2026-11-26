import 'package:mountaya_geo/mountaya_geo.dart';
import 'package:mountaya_tool/conformance.dart';
import 'package:test/test.dart';

Map<String, Object?> _map(Object? json) => switch (json) {
  final Map<String, Object?> members => members,
  _ => fail('expected an object, found $json'),
};

/// A viewport as the fixture writes one, or `null` where none is answered.
Map<String, Object?>? _written(MapViewport? viewport) => viewport == null
    ? null
    : {'center': viewport.center, 'zoom': viewport.zoom};

void main() {
  // The fixture's table is held whole on every case, through the published
  // rule alone: each zone of `zoneViewports` answers its viewport, and each
  // name of `reportedZoneNames` answers the viewport of the zone it stands
  // for, which the table must hold.
  conformance('geo.timezone.viewport', (c) {
    final constants = c.fixture.constants;
    if (constants == null) fail('the fixture declares no constants');
    final unread = constants.keys.toSet().difference(const {
      'reportedZoneNames',
      'zoneViewports',
    });
    if (unread.isNotEmpty) fail('the runner reads no constant $unread');
    final viewports = _map(constants['zoneViewports']);
    expectAgrees(
      {
        for (final zone in viewports.keys)
          zone: _written(timeZoneViewport(zone)),
      },
      viewports,
      reason: 'the constant zoneViewports',
    );
    final reported = _map(constants['reportedZoneNames']);
    for (final MapEntry(key: name, value: zone) in reported.entries) {
      if (zone is! String || !viewports.containsKey(zone)) {
        fail('`$name` answers as `$zone`, which is no zone of zoneViewports');
      }
      expectAgrees(
        _written(timeZoneViewport(name)),
        viewports[zone],
        reason: 'the constant reportedZoneNames: `$name` answers as `$zone`',
      );
    }
    final zone = c.inputMap['timeZone'];
    if (zone is! String) fail('`timeZone` is no string: $zone');
    expectAgrees(_written(timeZoneViewport(zone)), c.expect);
  });
}
