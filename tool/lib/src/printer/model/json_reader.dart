import 'printer_error.dart';

/// A reader of one JSON object of the model, naming where it sits in every
/// refusal.
///
/// A key the reader is not asked for is ignored, as the model's format asks: a key the contract
/// adds decodes in a printer written before it.
final class JsonReader {
  /// A reader over [json], found at [path].
  JsonReader(this.json, this.path);

  /// The reader of a whole document, which must be an object.
  factory JsonReader.root(Object? json, String path) =>
      JsonReader(_object(json, path), path);

  /// The object read.
  final Map<String, Object?> json;

  /// Where the object sits in the model, for refusals.
  final String path;

  /// Whether the object carries [key] with a value other than `null`.
  bool has(String key) => json[key] != null;

  /// The raw value at [key], as JSON decoded it.
  Object? raw(String key) => json[key];

  /// The string at [key], which must be present.
  String string(String key) => switch (json[key]) {
    final String value => value,
    final other => throw PrinterError(
      '$path.$key: expected a string, found ${_kind(other)}',
    ),
  };

  /// The string at [key], or `null` where it is absent.
  String? optionalString(String key) => has(key) ? string(key) : null;

  /// The boolean at [key], which must be present.
  bool boolean(String key) => switch (json[key]) {
    final bool value => value,
    final other => throw PrinterError(
      '$path.$key: expected a boolean, found ${_kind(other)}',
    ),
  };

  /// The boolean at [key], or `null` where it is absent.
  bool? optionalBool(String key) => has(key) ? boolean(key) : null;

  /// The integer at [key], which must be present.
  int integer(String key) => switch (json[key]) {
    final int value => value,
    final double value when value == value.truncateToDouble() => value.toInt(),
    final other => throw PrinterError(
      '$path.$key: expected an integer, found ${_kind(other)}',
    ),
  };

  /// The integer at [key], or `null` where it is absent.
  int? optionalInt(String key) => has(key) ? integer(key) : null;

  /// The object at [key], which must be present.
  JsonReader object(String key) =>
      JsonReader(_object(json[key], '$path.$key'), '$path.$key');

  /// The object at [key], or `null` where it is absent.
  JsonReader? optionalObject(String key) => has(key) ? object(key) : null;

  /// The objects of the array at [key], which must be present.
  List<JsonReader> objects(String key) {
    final list = _list(json[key], '$path.$key');
    return [
      for (var i = 0; i < list.length; i++)
        JsonReader(_object(list[i], '$path.$key[$i]'), '$path.$key[$i]'),
    ];
  }

  /// The objects of the array at [key], or an empty list where it is absent.
  List<JsonReader> optionalObjects(String key) =>
      has(key) ? objects(key) : const [];

  /// The strings of the array at [key], which must be present.
  List<String> strings(String key) {
    final list = _list(json[key], '$path.$key');
    return [
      for (var i = 0; i < list.length; i++)
        switch (list[i]) {
          final String value => value,
          final other => throw PrinterError(
            '$path.$key[$i]: expected a string, found ${_kind(other)}',
          ),
        },
    ];
  }

  /// The strings of the array at [key], or an empty list where it is absent.
  List<String> optionalStrings(String key) =>
      has(key) ? strings(key) : const [];

  /// The raw values of the array at [key], which must be present.
  List<Object?> values(String key) => _list(json[key], '$path.$key');

  /// A refusal naming this object's [key].
  PrinterError refuse(String message, [String? key]) =>
      PrinterError('${key == null ? path : '$path.$key'}: $message');

  static Map<String, Object?> _object(Object? value, String path) =>
      switch (value) {
        final Map<String, Object?> map => map,
        final other => throw PrinterError(
          '$path: expected an object, found ${_kind(other)}',
        ),
      };

  static List<Object?> _list(Object? value, String path) => switch (value) {
    final List<Object?> list => list,
    final other => throw PrinterError(
      '$path: expected an array, found ${_kind(other)}',
    ),
  };

  static String _kind(Object? value) => switch (value) {
    null => 'nothing',
    String() => 'a string',
    bool() => 'a boolean',
    num() => 'a number',
    List<Object?>() => 'an array',
    Map<String, Object?>() => 'an object',
    _ => 'a ${value.runtimeType}',
  };
}
