import '../../data/contracts/road_access_kind.dart';

/// The namespace a restricted stretch's glyph opens with in the marker set.
const String _roadAccessGlyphPrefix = 'road-access-';

/// The name of the glyph a restricted stretch of [kind] is marked with, the
/// warning its icon carries (`geo.icons.resolution`).
///
/// It is `road-access-` then the kind's id, spelled as the contract spells it
/// (`geo.data.road-access-kinds`), so `permit` is `road-access-permit` and
/// `local-access` is `road-access-local-access`. The marker set holds one for
/// every kind.
String roadAccessGlyph(RoadAccessKind kind) =>
    '$_roadAccessGlyphPrefix${kind.id}';
