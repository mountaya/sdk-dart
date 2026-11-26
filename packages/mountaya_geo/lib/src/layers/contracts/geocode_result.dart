import 'package:mountaya_client/data_schema.dart' as data_schema;

/// The Data API's geocoded places, in the order it ranks them.
///
/// The type is the printed one, aliased here so a consumer names it from the
/// layers topic (SPEC.md section 3).
typedef GeocodeResult = data_schema.GeocodeResult;
