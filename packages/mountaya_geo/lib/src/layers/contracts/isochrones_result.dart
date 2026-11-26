import 'package:mountaya_client/data_schema.dart' as data_schema;

/// The Data API's answer to an isochrones request: its bands, in the order
/// they nest.
///
/// The type is the printed one, aliased here so a consumer names it from the
/// layers topic (SPEC.md section 3).
typedef IsochronesResult = data_schema.IsochronesResult;
