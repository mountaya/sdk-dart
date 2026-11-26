import 'package:mountaya_client/data_schema.dart' as data_schema;

/// A matrix request: its activity, its locations, the sources and the
/// destinations among them, and its metrics.
///
/// The type is the printed one, aliased here so a consumer names it from the
/// layers topic (SPEC.md section 3).
typedef MatrixInput = data_schema.MatrixInput;
