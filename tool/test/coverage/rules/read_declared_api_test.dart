import 'package:mountaya_tool/src/coverage/contracts/declared_api.dart';
import 'package:mountaya_tool/src/coverage/rules/read_declared_api.dart';
import 'package:test/test.dart';

const _baseline = '''
# The public API of mountaya_example, printed from the analyzer by tool/api_baseline.dart.

library package:mountaya_example/mountaya_example.dart
  final class ApiException extends MountayaException
    constructor ApiException(int status, {Object? cause})
    constructor ApiException.of(int status)
    field int status
    getter String? get code
    method String toString()
    method bool ==(Object other)
  enum ActingUser
    value required
    value optional
  final class EventRecord<E>
    constructor EventRecord<E>({required E data, String? event})
    field E data
    static field EventRecord<Never> empty
    static method EventRecord<T> of<T>(T data, {String Function(T)? name})
  extension EventStreamReading<E> on Stream<EventRecord<E>>
    method EventStream<E> readingAsUser(String userId)
  extension type WebhookSignatureReason(String value)
    field String value
    static field WebhookSignatureReason signature
  final class Body
    setter set description(String? value)
  typedef FieldSelection = Map<String, Object?>
  typedef DirectionsResult = DirectionsResult
  typedef CookieSource = String? Function(Uri)
  abstract interface class SessionTokenSource
    getter SessionSnapshot get snapshot
  function Map<String, Object?> verify(Object rawBody, {Duration tolerance = const Duration(seconds: 300), DateTime? now})
  function List<InfoBand<T>> buildInfoBands<S, T>(List<S> segments, {required Geometry? Function(S) geometry})
  getter int get defaultPageSize
  setter set onlySetter(int value)
  variable String mutableName
''';

void main() {
  late DeclaredApi api;
  setUp(() => api = readDeclaredApi([_baseline]));

  DeclaredType type(String name) =>
      api.types.singleWhere((type) => type.name == name);

  test('reads each type with its kind', () {
    expect(
      {for (final type in api.types) type.name: type.kind},
      {
        'ApiException': 'class',
        'ActingUser': 'enum',
        'EventRecord': 'class',
        'EventStreamReading': 'extension',
        'WebhookSignatureReason': 'extension type',
        'Body': 'class',
        'FieldSelection': 'typedef',
        'DirectionsResult': 'typedef',
        'CookieSource': 'typedef',
        'SessionTokenSource': 'class',
      },
    );
  });

  test('reads a member of every kind, a named constructor by its name', () {
    expect(type('ApiException').members, {
      'of',
      'status',
      'code',
      'toString',
      '==',
    });
    expect(type('ActingUser').members, {'required', 'optional'});
    expect(type('EventRecord').members, {'data', 'empty', 'of'});
    expect(type('WebhookSignatureReason').members, {'value', 'signature'});
    expect(type('Body').members, {'description'});
    expect(type('SessionTokenSource').members, {'snapshot'});
  });

  test('reads what a typedef stands for, and nothing for a function type', () {
    expect(type('FieldSelection').aliasOf, 'Map');
    expect(type('DirectionsResult').aliasOf, 'DirectionsResult');
    expect(type('CookieSource').aliasOf, isNull);
    expect(type('ApiException').aliasOf, isNull);
  });

  test('reads every top-level function, constant and variable', () {
    expect(api.functions, {
      'verify',
      'buildInfoBands',
      'defaultPageSize',
      'onlySetter',
      'mutableName',
    });
  });

  test('reads a signature\'s name past its type parameters and defaults', () {
    expect(
      signatureName('void Function(int) handlerOf(String name)'),
      'handlerOf',
    );
    expect(
      signatureName('Future<Map<String, Object?>> load<T>(T a, [int b = 1])'),
      'load',
    );
    expect(signatureName('bool ==(Object other)'), '==');
    expect(signatureName('Name.named({int a = 0})'), 'Name.named');
    expect(signatureName('int get value'), isNull);
  });

  test('reads several baselines as one', () {
    final both = readDeclaredApi([
      _baseline,
      'library package:other/other.dart\n  final class Other\n    field int count\n',
    ]);
    expect(both.types.map((type) => type.name), contains('Other'));
    expect(both.types.singleWhere((type) => type.name == 'Other').members, {
      'count',
    });
  });
}
