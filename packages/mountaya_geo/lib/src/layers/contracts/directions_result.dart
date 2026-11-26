import 'package:mountaya_client/data_schema.dart' as data_schema;

/// The Data API's answer to a directions request: its routes, in order.
///
/// The type is the printed one, aliased here so a consumer names it from the
/// layers topic (SPEC.md section 3).
typedef DirectionsResult = data_schema.DirectionsResult;
