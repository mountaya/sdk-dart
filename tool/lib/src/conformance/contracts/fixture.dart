import 'tolerance.dart';

/// A fixture of the contract: the golden file one capability is proven by.
final class Fixture {
  /// A fixture as read, its numbers decoded.
  Fixture({
    required this.capability,
    required this.description,
    required this.cases,
    required this.raw,
    this.constants,
    this.tolerance,
    this.defaults,
  });

  /// The capability id the fixture proves.
  final String capability;

  /// What the fixture says it proves.
  final String description;

  /// Every case, in the fixture's order.
  final List<FixtureCase> cases;

  /// The constants the rule reads, which travel in the fixture.
  final Map<String, Object?>? constants;

  /// The tolerance numbers are compared within, or `null` for an exact comparison.
  final Tolerance? tolerance;

  /// The defaults a case's input is read over, where the fixture states them.
  final Map<String, Object?>? defaults;

  /// The whole document, for the members only one fixture carries (`schedules`, `opens`,
  /// `copy`, `units`).
  final Map<String, Object?> raw;
}

/// One case of a [Fixture]: its name, the input a runner hands the rule and what it expects back.
final class FixtureCase {
  /// A case as read.
  FixtureCase({
    required this.fixture,
    required this.name,
    required this.input,
    required this.expect,
    this.description,
  });

  /// The fixture the case belongs to.
  final Fixture fixture;

  /// The case's name, which the test is named after.
  final String name;

  /// The case's input, its numbers decoded.
  final Object? input;

  /// What the case expects, its numbers decoded.
  final Object? expect;

  /// What the case says it shows, where it says.
  final String? description;

  /// The input as a map, for the cases whose input is one.
  Map<String, Object?> get inputMap => input as Map<String, Object?>;

  /// The expectation as a map, for the cases whose expectation is one.
  Map<String, Object?> get expectMap => expect as Map<String, Object?>;
}
