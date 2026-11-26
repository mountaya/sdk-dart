/// `map.icons.stripe-pattern` holds the colours the map draws; these hold the
/// rule to answering one colour a kind, every kind, from Geo itself.
library;

import 'package:mountaya_geo/mountaya_geo.dart';
import 'package:test/test.dart';

void main() {
  test('every kind is drawn in a colour of its own', () {
    final colors = {
      for (final kind in RoadAccessKind.values) kind: roadAccessColor(kind).hex,
    };
    expect(colors, hasLength(RoadAccessKind.values.length));
    expect(colors.values.toSet(), hasLength(RoadAccessKind.values.length));
    expect(colors[RoadAccessKind.forbidden], '#e03131');
    expect(colors[RoadAccessKind.localAccess], '#0c8599');
  });
}
