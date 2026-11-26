import '../contracts/pixel_padding.dart';
import 'ground_meters_per_pixel.dart';
import 'held_within.dart';

/// The ground length of one degree of arc on the Web Mercator sphere, its
/// circumference over a turn.
const double _metersPerDegreeWebMercator = webMercatorCircumferenceMeters / 360;

/// [bounds], `[west, south, east, north]` in degrees, grown outward by
/// [padding] in screen pixels at [zoom] and [centerLatitude]: the ground the
/// box and its insets cover together when the box is framed with that padding
/// at that zoom (`geo.camera.pixel-padding`).
///
/// A pixel spans the ground resolution of 512-pixel tiles,
/// `groundMetersPerPixel`, read in the degree of the same sphere: a pixel of
/// longitude is the same span of degrees at every latitude,
/// `360 / (512 × 2^zoom)`, and a pixel of latitude that span times the cosine
/// of the centre latitude, which is held within the Web Mercator limit so the
/// resolution stays positive. The edges move as written, so an east edge past
/// 180 grows past it. A zoom that is no finite number spans no ground per
/// pixel, so the box comes back as it is written; a box that is not four
/// numbers answers four `NaN`s.
List<double> boundsWithPixelPadding(
  List<double> bounds,
  PixelPadding padding,
  double zoom,
  double centerLatitude,
) {
  if (bounds.length != 4) {
    return const [double.nan, double.nan, double.nan, double.nan];
  }
  final latitude = heldWithin(
    centerLatitude,
    -webMercatorMaxLatitude,
    webMercatorMaxLatitude,
  );
  final longitudePerPixel =
      groundMetersPerPixel(zoom, 0) / _metersPerDegreeWebMercator;
  final latitudePerPixel =
      groundMetersPerPixel(zoom, latitude) / _metersPerDegreeWebMercator;
  final [west, south, east, north] = bounds;
  return [
    west - padding.left * longitudePerPixel,
    south - padding.bottom * latitudePerPixel,
    east + padding.right * longitudePerPixel,
    north + padding.top * latitudePerPixel,
  ];
}
