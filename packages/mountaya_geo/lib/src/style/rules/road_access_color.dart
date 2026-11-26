import '../../data/contracts/road_access_kind.dart';
import '../contracts/hex_color.dart';

/// The colour a restricted stretch of [kind] is drawn in: its stripes along a
/// route and the disc its warning icon stands on (`map.icons.stripe-pattern`).
///
/// It is Geo's, renderer-free, as both native SDKs keep it, so an app drawing
/// its own map stripes a stretch in the colour Mountaya's map does. A kind the
/// vocabulary gains is a case this rule does not compile without, never a
/// stretch drawn in no colour.
HexColor roadAccessColor(RoadAccessKind kind) => switch (kind) {
  RoadAccessKind.forbidden => const HexColor(hex: '#e03131'),
  RoadAccessKind.private => const HexColor(hex: '#e8590c'),
  RoadAccessKind.permit => const HexColor(hex: '#9c36b5'),
  RoadAccessKind.service => const HexColor(hex: '#1971c2'),
  RoadAccessKind.localAccess => const HexColor(hex: '#0c8599'),
  RoadAccessKind.restricted => const HexColor(hex: '#495057'),
};
