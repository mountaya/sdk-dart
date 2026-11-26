/// The compass direction an aspect faces, one of eight, as the readout names
/// it beside the bearing (`geo.terrain.aspect-cardinal`).
///
/// [id] is the contract's spelling, `N` to `NW`, the key the word
/// `readout.aspects` holds each direction's name under.
enum AspectCardinal {
  /// North: the sector from 337.5 to 22.5 degrees.
  north('N'),

  /// North-East: the sector from 22.5 to 67.5 degrees.
  northEast('NE'),

  /// East: the sector from 67.5 to 112.5 degrees.
  east('E'),

  /// South-East: the sector from 112.5 to 157.5 degrees.
  southEast('SE'),

  /// South: the sector from 157.5 to 202.5 degrees.
  south('S'),

  /// South-West: the sector from 202.5 to 247.5 degrees.
  southWest('SW'),

  /// West: the sector from 247.5 to 292.5 degrees.
  west('W'),

  /// North-West: the sector from 292.5 to 337.5 degrees.
  northWest('NW');

  const AspectCardinal(this.id);

  /// The contract's spelling of the direction, `N`, `NE` and so on.
  final String id;
}
