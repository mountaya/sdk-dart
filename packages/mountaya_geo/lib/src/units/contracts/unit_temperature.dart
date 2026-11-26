import 'package:mountaya_client/rest_schema.dart' as rest_schema;

/// The scale a temperature is stated in, as the wire spells it: `celsius` or
/// `fahrenheit`.
///
/// The type is the printed one, aliased here so a consumer names it from the
/// units topic (SPEC.md section 3). It is an open vocabulary: a value this
/// build has never seen reads as the default its formatter names.
typedef UnitTemperature = rest_schema.UnitTemperature;
