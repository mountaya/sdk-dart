import 'package:mountaya_client/rest_schema.dart' as rest_schema;

import '../../style/contracts/hex_color.dart';

/// The neutral grey a stretch no classification names paints a profile's
/// classification bar in, the `unclassified`
/// `geo/profile-classification-colors.json` declares, the one [surfaceColors]
/// and `wayTypeColors` give `unknown` alike.
const HexColor unclassifiedColor = HexColor(hex: '#94a3b8');

/// The colour each surface paints a profile's surface bar in, the `surfaces`
/// `geo/profile-classification-colors.json` declares: slate and stone greys
/// for hard surfaces, browns and ambers for loose ground and greens for
/// vegetation, a fixed scale rather than theme tokens, so a legend reads the
/// same under every brand.
const Map<rest_schema.SurfaceType, HexColor> surfaceColors = {
  rest_schema.SurfaceType('asphalt'): HexColor(hex: '#334155'),
  rest_schema.SurfaceType('cobblestone'): HexColor(hex: '#a8a29e'),
  rest_schema.SurfaceType('compacted-gravel'): HexColor(hex: '#b45309'),
  rest_schema.SurfaceType('concrete'): HexColor(hex: '#64748b'),
  rest_schema.SurfaceType('dirt'): HexColor(hex: '#92400e'),
  rest_schema.SurfaceType('fine-gravel'): HexColor(hex: '#ca8a04'),
  rest_schema.SurfaceType('grass'): HexColor(hex: '#22c55e'),
  rest_schema.SurfaceType('grass-paver'): HexColor(hex: '#65a30d'),
  rest_schema.SurfaceType('gravel'): HexColor(hex: '#d4a574'),
  rest_schema.SurfaceType('ground'): HexColor(hex: '#78716c'),
  rest_schema.SurfaceType('ice'): HexColor(hex: '#bfdbfe'),
  rest_schema.SurfaceType('metal'): HexColor(hex: '#71717a'),
  rest_schema.SurfaceType('paved'): HexColor(hex: '#475569'),
  rest_schema.SurfaceType('paving-stones'): HexColor(hex: '#6b7280'),
  rest_schema.SurfaceType('sand'): HexColor(hex: '#fbbf24'),
  rest_schema.SurfaceType('unknown'): unclassifiedColor,
  rest_schema.SurfaceType('unpaved'): HexColor(hex: '#d97706'),
  rest_schema.SurfaceType('wood'): HexColor(hex: '#a16207'),
  rest_schema.SurfaceType('woodchips'): HexColor(hex: '#854d0e'),
};

/// The colour a stretch of [surface] paints a profile's surface bar in
/// (`geo.profile.classification-colors`), [unclassifiedColor] for one the
/// table does not name, as it is for `unknown`, since the vocabulary is open
/// and a surface a later contract adds still paints.
HexColor surfaceColor(rest_schema.SurfaceType surface) =>
    surfaceColors[surface] ?? unclassifiedColor;
