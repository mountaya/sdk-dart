import 'package:mountaya_tool/src/coverage/rules/declares_published_name.dart';
import 'package:mountaya_tool/src/coverage/rules/read_declared_api.dart';
import 'package:test/test.dart';

final _api = readDeclaredApi([
  '''
library package:mountaya_client/mountaya_client.dart
  abstract final class MountayaException implements Exception
    getter String? get idempotencyKey
  final class ApiException extends MountayaException
    field int status
  final class PoiStyle
    constructor PoiStyle({required String color})
    constructor PoiStyle.chaining(List<PoiStyle> styles)
    static field PoiStyle standard
  final class ProfileTotals
    field double ascent
  extension StreamReading on Stream<int>
    method Stream<int> readingAsUser(String userId)
  typedef DirectionsResult = DirectionsResult
  typedef RouteResult = DirectionsResult
  typedef GeoJson = Map<String, Object?>
  function bool isApiException(Object? value)
  function bool isMountayaException(Object? value)
  function double haversineMeters(List<double> a, List<double> b)
  getter List<String> get livelyPalette
''',
  '''
library package:mountaya_client/data_schema.dart
  final class DirectionsResult
    field List<DirectionsRoute>? routes
''',
]);

void main() {
  group('declaresPublishedName', () {
    test('finds a type, a function and a constant table by its exact name', () {
      expect(declaresPublishedName(_api, 'PoiStyle'), isTrue);
      expect(declaresPublishedName(_api, 'GeoJson'), isTrue);
      expect(declaresPublishedName(_api, 'haversineMeters'), isTrue);
      expect(declaresPublishedName(_api, 'livelyPalette'), isTrue);
      expect(declaresPublishedName(_api, ''), isFalse);
    });

    test('reads no spelling but the one the baseline prints', () {
      // The registry records this SDK's own spelling, so neither an acronym's case nor the
      // contract's `Error` stands for the name Dart declares.
      expect(declaresPublishedName(_api, 'POIStyle'), isFalse);
      expect(declaresPublishedName(_api, 'GeoJSON'), isFalse);
      expect(declaresPublishedName(_api, 'ApiError'), isFalse);
      expect(declaresPublishedName(_api, 'ApiError.status'), isFalse);
      expect(declaresPublishedName(_api, 'isApiError'), isFalse);
      expect(declaresPublishedName(_api, 'haversinemeters'), isFalse);
      expect(declaresPublishedName(_api, 'ApiException'), isTrue);
      expect(declaresPublishedName(_api, 'ApiException.status'), isTrue);
      expect(declaresPublishedName(_api, 'isApiException'), isTrue);
      expect(
        declaresPublishedName(_api, 'MountayaException.idempotencyKey'),
        isTrue,
      );
    });

    test('never lets a type satisfy a function, nor a function a type', () {
      expect(declaresPublishedName(_api, 'profileTotals'), isFalse);
      expect(declaresPublishedName(_api, 'HaversineMeters'), isFalse);
    });

    test(
      'finds a member under its own type, a named constructor among them',
      () {
        expect(declaresPublishedName(_api, 'PoiStyle.standard'), isTrue);
        expect(declaresPublishedName(_api, 'PoiStyle.chaining'), isTrue);
        expect(declaresPublishedName(_api, 'PoiStyle.Standard'), isFalse);
        expect(declaresPublishedName(_api, 'PoiStyle.color'), isFalse);
        expect(declaresPublishedName(_api, 'ProfileTotals.ascent'), isTrue);
        expect(
          declaresPublishedName(_api, 'ApiException.idempotencyKey'),
          isFalse,
        );
      },
    );

    test('reads a typedef\'s members off the type it names', () {
      expect(declaresPublishedName(_api, 'DirectionsResult.routes'), isTrue);
      expect(declaresPublishedName(_api, 'RouteResult.routes'), isTrue);
      expect(declaresPublishedName(_api, 'RouteResult.steps'), isFalse);
      expect(declaresPublishedName(_api, 'DirectionsResult.steps'), isFalse);
    });

    test('never reads an extension as a type', () {
      expect(declaresPublishedName(_api, 'StreamReading'), isFalse);
      expect(
        declaresPublishedName(_api, 'StreamReading.readingAsUser'),
        isFalse,
      );
    });
  });
}
