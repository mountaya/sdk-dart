import '../contracts/elevation_encoding.dart';

/// The height [pixel] of an elevation tile stands for, in meters, by the
/// [encoding] its source's TileJSON names (`geo.terrain.elevation-decode`):
/// `mapbox` where it names none, `null`.
///
/// [pixel] is the pixel's red, green and blue channels, each from 0 to 255,
/// and an alpha channel after them, which neither encoding reads. Under
/// `mapbox` the height is -10000 + (R × 65536 + G × 256 + B) × 0.1, and under
/// `terrarium` R × 256 + G + B / 256 - 32768. An encoding is compared whole,
/// `Mapbox` being none of them, and any other reads no height, `null`, as
/// does a pixel of fewer than three channels.
double? decodeElevation(List<int> pixel, {ElevationEncoding? encoding}) {
  if (pixel.length < 3) return null;
  return decodeElevationChannels(
    pixel[0],
    pixel[1],
    pixel[2],
    encoding ?? ElevationEncoding.mapbox,
  );
}

/// The height the channels [red], [green] and [blue] stand for under
/// [encoding], as [decodeElevation] reads a pixel, with no list built.
double? decodeElevationChannels(
  int red,
  int green,
  int blue,
  ElevationEncoding encoding,
) => switch (encoding) {
  ElevationEncoding.mapbox => -10000 + (red * 65536 + green * 256 + blue) * 0.1,
  ElevationEncoding.terrarium => red * 256 + green + blue / 256 - 32768,
  _ => null,
};
