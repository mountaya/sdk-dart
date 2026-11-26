/// Whether [position] names a place: it states a longitude and a latitude,
/// its first two values, and both are finite numbers.
///
/// An altitude is no part of the place, so a position with none still names
/// one. It is the one statement of the rule every Geo rule reads a position
/// by: a position written short, or with a longitude or a latitude that is
/// `NaN` or infinite, names none.
bool namesPlace(List<double> position) =>
    position.length >= 2 && position[0].isFinite && position[1].isFinite;
