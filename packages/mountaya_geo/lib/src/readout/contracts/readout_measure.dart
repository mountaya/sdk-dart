/// What a readout's band is written in (`geo.readout.rows`), each by the
/// formatter of `geo.profile.unit-formatting` named after it.
enum ReadoutMeasure {
  /// A temperature, in degrees Celsius: `formatTemperature`.
  temperature('temperature'),

  /// A relative humidity, in percent: `formatHumidity`.
  humidity('humidity'),

  /// A snowfall or a depth of snow, in centimeters: `formatSnowfall`.
  snowfall('snowfall'),

  /// A distance, in meters: `formatDistance`.
  distance('distance'),

  /// A speed, in kilometers per hour: `formatSpeed`.
  speed('speed');

  const ReadoutMeasure(this.id);

  /// The contract's spelling of the measure.
  final String id;
}
