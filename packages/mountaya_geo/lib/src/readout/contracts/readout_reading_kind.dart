/// What one reading of a readout's terrain row states (`geo.readout.rows`).
enum ReadoutReadingKind {
  /// The terrain's altitude, in meters, under `readout.altitude`.
  altitude('altitude'),

  /// Its slope, in degrees, under `readout.slope`.
  slope('slope'),

  /// Its aspect, a bearing, under `readout.aspect`.
  aspect('aspect');

  const ReadoutReadingKind(this.id);

  /// The contract's spelling of the reading.
  final String id;
}
