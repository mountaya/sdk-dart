import 'package:mountaya_client/data_schema.dart' as data_schema;

/// The Data API's answer to a matrix request: a grid per metric, a row per
/// source and a column per destination.
///
/// The type is the printed one, aliased here so a consumer names it from the
/// layers topic (SPEC.md section 3).
typedef MatrixResult = data_schema.MatrixResult;
