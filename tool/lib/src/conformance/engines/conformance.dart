import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:test/test.dart';

import '../contracts/contract_checkout.dart';
import '../contracts/fixture.dart';
import '../contracts/registry.dart';
import '../contracts/tolerance.dart';
import '../rules/numbers.dart';

/// Registers one test per case of the fixture that proves [id], named `"<id> · <case>"`.
///
/// [body] runs a case and fails the test where the SDK disagrees with it. Where the contract
/// checkout is absent the capability registers one skipped test, unless the run requires the
/// checkout (`MOUNTAYA_REQUIRE_SCHEMAS`), where it registers one failing test. An id the
/// registry does not name fails, since a runner for a dropped id proves a rule the contract does
/// not declare. `MOUNTAYA_CONFORMANCE_ONLY`, a comma-separated list of ids, narrows a run. [timeout] is each case's own, for a runner that
/// plays a case through a renderer whose first case compiles far more than the test runner's
/// default allows for on a loaded machine; every other runner takes the runner's default.
void conformance(
  String id,
  FutureOr<void> Function(FixtureCase c) body, {
  Timeout? timeout,
}) {
  final only = Platform.environment['MOUNTAYA_CONFORMANCE_ONLY'];
  if (only != null && only.trim().isNotEmpty) {
    final ids = only.split(',').map((value) => value.trim()).toSet();
    if (!ids.contains(id)) return;
  }
  final checkout = ContractCheckout.locate();
  if (checkout == null) {
    if (ContractCheckout.isRequired) {
      test('$id · contract checkout', () {
        fail(
          'the schemas checkout is absent; set MOUNTAYA_SCHEMAS_DIR or check it out beside',
        );
      });
    } else {
      test(
        '$id · contract checkout',
        () {},
        skip: 'the schemas checkout is absent',
      );
    }
    return;
  }
  final entry = Registry.load(checkout).entry(id);
  if (entry == null) {
    test('$id · registry', () => fail('the registry names no capability $id'));
    return;
  }
  final fixture = _read(checkout, entry.fixture);
  if (fixture.capability != id) {
    test(
      '$id · fixture',
      () => fail('${entry.fixture} proves ${fixture.capability}, not $id'),
    );
    return;
  }
  for (final c in fixture.cases) {
    test('$id · ${c.name}', () => body(c), timeout: timeout);
  }
}

/// The fixture that proves [id], for a runner that reads it outside [conformance].
Fixture loadFixture(String id) {
  final checkout = ContractCheckout.locate();
  if (checkout == null) throw StateError('the schemas checkout is absent');
  final entry = Registry.load(checkout).entry(id);
  if (entry == null) throw StateError('the registry names no capability $id');
  return _read(checkout, entry.fixture);
}

final Map<String, Fixture> _fixtures = {};

Fixture _read(ContractCheckout checkout, String relative) =>
    _fixtures.putIfAbsent(p.join(checkout.sdk, 'fixtures', relative), () {
      final path = p.join(checkout.sdk, 'fixtures', relative);
      final document =
          jsonDecode(File(path).readAsStringSync()) as Map<String, Object?>;
      final cases = <FixtureCase>[];
      final fixture = Fixture(
        capability: document['capability'] as String,
        description: document['description'] as String,
        cases: cases,
        raw: decodeNumbers(document) as Map<String, Object?>,
        constants:
            decodeNumbers(document['constants']) as Map<String, Object?>?,
        tolerance: Tolerance.read(document['tolerance']),
        defaults: decodeNumbers(document['defaults']) as Map<String, Object?>?,
      );
      for (final item in document['cases'] as List<Object?>) {
        final map = item as Map<String, Object?>;
        cases.add(
          FixtureCase(
            fixture: fixture,
            name: map['name'] as String,
            input: decodeNumbers(map['input']),
            expect: decodeNumbers(map['expect']),
            description: map['description'] as String?,
          ),
        );
      }
      return fixture;
    });
