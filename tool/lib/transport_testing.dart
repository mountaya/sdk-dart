/// What the tests of the client's two units share, `mountaya_client`'s and `mountaya_admin`'s
/// (SPEC.md section 9): the client a transport runner scripts in place of the network, on
/// `fake_async`'s time; the operations it declares from the contract's `sdk/model.json`; the facts
/// gate's reading of a declaration and of the model alike; and instances of the contract's types
/// built from the model.
///
/// Everything here is written against the core's public library and `package:http`, so a runner
/// of either unit reads it, and the unit that holds a capability's runner is the one whose
/// operations its fixture calls.
library;

export 'src/conformance/transport/model_facts.dart';
export 'src/conformance/transport/model_instances.dart';
export 'src/conformance/transport/model_operations.dart';
export 'src/conformance/transport/scripted.dart';
