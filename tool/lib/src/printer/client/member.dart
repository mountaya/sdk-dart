import '../model/printer_error.dart';
import '../text/dart_text.dart';
import 'dart_file.dart';
import 'shape.dart';

/// How a property of a printed class is present on the wire.
enum Presence {
  /// A member always present, never null: a `required` named parameter.
  required,

  /// A member always present, possibly null: a `required` named parameter of a
  /// nullable type.
  requiredNullable,

  /// A member left out or present: an optional named parameter whose `null` is
  /// left out.
  optional,

  /// A member left out, a value, or `null`, on a type a request sends: a setter written in a
  /// cascade.
  threeStates,

  /// A value the type fixes and writes itself.
  constant,
}

/// One property of a printed class.
final class Member {
  /// A property named [name], as the wire spells it.
  Member({
    required this.name,
    required this.shape,
    required this.presence,
    required this.doc,
    this.constant,
    this.deprecation,
    this.overrides = false,
  }) {
    if (!DartText.isMemberName(name)) {
      throw PrinterError('`$name` is no name Dart can spell');
    }
    if (reservedMembers.contains(name) || Prefixed.names.contains(name)) {
      throw PrinterError(
        '`$name` is a name the printed class uses for its own',
      );
    }
    if (presence == Presence.constant && constant == null) {
      throw PrinterError('`$name` is fixed with no value');
    }
  }

  /// The names a printed class declares or reads of its own, which no property may take.
  static const Set<String> reservedMembers = {
    'fromJson',
    'toJson',
    'hashCode',
    'runtimeType',
    'noSuchMethod',
    'toString',
    'toMultipart',
    'withPage',
    'toRequestBody',
  };

  /// The name, which is the Dart name too.
  final String name;

  /// The Dart shape the member's value takes.
  final Shape shape;

  /// How it is present.
  final Presence presence;

  /// The doc comment the member is printed with, from the contract's prose.
  final String doc;

  /// The value it is fixed to, for a [Presence.constant] property.
  final String? constant;

  /// The message of its `@Deprecated`, where the contract deprecates it.
  final String? deprecation;

  /// Whether it implements an interface's getter.
  final bool overrides;

  /// Whether its value may be null.
  bool get nullable =>
      presence == Presence.requiredNullable ||
      presence == Presence.optional ||
      presence == Presence.threeStates;

  /// The Dart type the member is declared with, nullable where its value may be null.
  String get type => shape.spelled(nullable: nullable);

  /// Whether it is a constructor parameter.
  bool get isParameter =>
      presence != Presence.threeStates && presence != Presence.constant;

  /// The private field a three-state property is stored in.
  String get storage => '_$name';
}

/// The sentence a three-state property's documentation carries.
const String threeStatesDoc =
    'It has three states. Left unassigned, it is not sent, and a value already '
    'stored is left as it is. Assigned a value, it is sent. Assigned `null`, it '
    'is sent as `null`, which clears a stored value. It is a setter, written in '
    'a cascade after the type is built.';
