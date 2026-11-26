import '../contracts/aspect_cardinal.dart';

/// The degrees of one direction's sector.
const double aspectSectorDegrees = 45;

/// The compass direction a slope falling towards [degrees] faces
/// (`geo.terrain.aspect-cardinal`): the direction whose 45-degree sector,
/// centred on its own heading, holds the bearing.
///
/// The bearing is folded into [0, 360) by whole turns first, so -45 is
/// north-west and 810 east. A bearing on the edge between two sectors names
/// the one clockwise of it, 22.5 north-east and 337.5 north. A bearing that
/// is no finite number names none, `null`.
AspectCardinal? aspectCardinal(double degrees) {
  if (!degrees.isFinite) return null;
  final folded = degrees % 360;
  // Half a sector on, each sector starts at a whole multiple of its width.
  final sector = ((folded + aspectSectorDegrees / 2) / aspectSectorDegrees)
      .floor();
  return AspectCardinal.values[sector % AspectCardinal.values.length];
}
