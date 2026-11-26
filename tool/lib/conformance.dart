/// The conformance harness: the contract's registry and fixtures, read from the `schemas`
/// checkout, and the one way a runner registers its cases (SPEC.md section 9).
///
/// A runner lives in the tests of the package that owns the capability, under
/// `test/conformance/`, and calls [conformance] once per capability:
///
/// ```dart
/// void main() {
///   conformance('geo.geodesy.haversine', (c) {
///     final input = c.input as Map<String, Object?>;
///     expectAgrees(haversineMeters(...), c.expect, tolerance: c.fixture.tolerance);
///   });
/// }
/// ```
///
/// Each case becomes one test named `"<id> · <case>"`, which is what the report reads.
library;

export 'src/conformance/contracts/contract_checkout.dart' show ContractCheckout;
export 'src/conformance/contracts/fixture.dart' show Fixture, FixtureCase;
export 'src/conformance/contracts/registry.dart' show Registry, RegistryEntry;
export 'src/conformance/contracts/tolerance.dart' show Tolerance, ToleranceKind;
export 'src/conformance/engines/conformance.dart' show conformance, loadFixture;
export 'src/conformance/rules/agreement.dart'
    show agrees, disagreement, expectAgrees;
export 'src/conformance/rules/numbers.dart' show decodeNumbers;
