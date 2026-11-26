import 'package:mountaya_client/rest_schema.dart' show WaypointIcon;
import 'package:mountaya_geo/mountaya_geo.dart';
import 'package:test/test.dart';

/// `geo.icons.resolution` writes its colours as `#3b82f6` and `#3B82F6`; these hold the colours
/// `CONTRACT-GAPS.md` answers past them, as both native SDKs answer them: one leading `#` dropped,
/// the ASCII capitals folded, and every other character kept as written.
void main() {
  test('a colour with no `#` is read as written', () {
    expect(
      waypointSpriteId(WaypointIcon.hut, '3B82F6'),
      'section-icon-hut-3b82f6',
    );
  });

  test('one leading `#` is dropped, and a second one kept', () {
    expect(
      waypointSpriteId(WaypointIcon.hut, '##3b82f6'),
      'section-icon-hut-#3b82f6',
    );
  });

  test('a `#` inside the colour is kept', () {
    expect(
      waypointSpriteId(WaypointIcon.hut, '3b#82F6'),
      'section-icon-hut-3b#82f6',
    );
  });

  test('a letter outside ASCII is kept as written', () {
    expect(
      waypointSpriteId(WaypointIcon.hut, '#3B82F\u0130'),
      'section-icon-hut-3b82f\u0130',
    );
    expect(
      waypointSpriteId(WaypointIcon.hut, '#3B82F\uff26'),
      'section-icon-hut-3b82f\uff26',
    );
  });

  test('a mark after the `#` is kept, the `#` alone dropped', () {
    expect(
      waypointSpriteId(WaypointIcon.hut, '#\u03013B82F6'),
      'section-icon-hut-\u03013b82f6',
    );
  });
}
