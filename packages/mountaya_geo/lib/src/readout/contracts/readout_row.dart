/// The rows of a map's readout, a closed family (`geo.readout.rows`).
library;

import 'package:meta/meta.dart';
import 'package:mountaya_client/data_schema.dart' as data_schema;
import 'package:mountaya_client/rest_schema.dart' as rest_schema;

import '../../geodesy/rules/geo_equals.dart';
import 'readout_measure.dart';
import 'readout_reading.dart';
import 'readout_window.dart';

part 'readout_band_row.dart';
part 'readout_coordinates_row.dart';
part 'readout_instant_row.dart';
part 'readout_poi_row.dart';
part 'readout_terrain_row.dart';
part 'readout_zone_row.dart';
part 'readout_zoom_in_row.dart';

/// One row of the readout a right-click or a long press opens on a map
/// (`geo.readout.rows`), as a model the readout draws: a point of interest, a
/// band of the classic overlay, the terrain, the overlay's moment, the
/// coordinates, a note to zoom in, or a zone.
///
/// `readoutRows` answers them in that order, each only where the map holds it.
///
/// Every word a row names is the path of an elements' word, which the scope
/// in force resolves.
@immutable
sealed class ReadoutRow {
  const ReadoutRow();

  /// The contract's spelling of the row, `poi`, `band`, `terrain`, `instant`,
  /// `coordinates`, `zoom-in` or `zone`.
  String get row;
}
