import 'package:meta/meta.dart';
import 'package:mountaya_client/mountaya_client.dart' show GeoJsonGeometry;

/// What a data element writes to the map beside it for what a reader points at: where its
/// cursor marker stands, `null` for no marker, and the stretch lit on the map's emphasis slot,
/// `null` for none, keyed by the row it stands for so a stretch already lit is not sent again.
@immutable
final class MapTarget {
  /// A target pinning the marker at [lngLat] and lighting [stretch], the row [stretchKey]'s.
  const MapTarget({this.lngLat, this.stretch, this.stretchKey});

  /// Where the cursor marker stands, `[longitude, latitude]`, or `null` for no marker.
  final List<double>? lngLat;

  /// The stretch lit on the map's emphasis slot, or `null` for none.
  final GeoJsonGeometry? stretch;

  /// The key of the row the stretch stands for, which tells one stretch from another without
  /// comparing their lines.
  final String? stretchKey;
}
