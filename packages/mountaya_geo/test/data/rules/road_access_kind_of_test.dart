/// `geo.data.road-access-kinds` holds the table and the rule over REST's
/// values; these hold the Data API's spelling to the same answers, and the
/// table to the wire's own vocabulary.
library;

import 'package:mountaya_client/data_schema.dart' as data_schema;
import 'package:mountaya_client/rest_schema.dart' as rest_schema;
import 'package:mountaya_geo/mountaya_geo.dart';
import 'package:test/test.dart';

void main() {
  test("the table is keyed by REST's own values", () {
    expect(
      roadAccessValueKinds[rest_schema.RoadAccessRestrictionType.private],
      RoadAccessKind.private,
    );
    expect(
      roadAccessValueKinds.containsKey(
        rest_schema.RoadAccessRestrictionType.forestry,
      ),
      isTrue,
    );
    expect(
      roadAccessValueKinds[rest_schema.RoadAccessRestrictionType.forestry],
      isNull,
    );
  });

  test("the Data API's values read as REST's, capitals folded", () {
    expect(
      roadAccessKindOfDataApi(const [
        data_schema.RoadAccessRestrictionType.private,
        data_schema.RoadAccessRestrictionType.permit,
      ]),
      RoadAccessKind.private,
    );
    expect(
      roadAccessKindOfDataApi(const [
        data_schema.RoadAccessRestrictionType.permissive,
      ]),
      isNull,
    );
    expect(roadAccessKindOfDataApi(const []), isNull);
  });

  // `CONTRACT-GAPS.md`: the ASCII capitals are folded and nothing else, with
  // no trimming and no normalisation, as both native SDKs read a value.
  test('only the ASCII capitals fold, and nothing is trimmed', () {
    expect(
      roadAccessKindOf(const [
        rest_schema.RoadAccessRestrictionType('PRIVATE'),
      ]),
      RoadAccessKind.private,
    );
    for (final value in [
      'PR\u0130VATE',
      '\uff30\uff32\uff29\uff36\uff21\uff34\uff25',
      ' private',
      'private ',
    ]) {
      expect(
        roadAccessKindOf([rest_schema.RoadAccessRestrictionType(value)]),
        RoadAccessKind.restricted,
        reason: value,
      );
      expect(
        roadAccessKindOfDataApi([data_schema.RoadAccessRestrictionType(value)]),
        RoadAccessKind.restricted,
        reason: value,
      );
    }
  });

  test('a value no table names shows as restricted, on either surface', () {
    expect(
      roadAccessKindOf(const [rest_schema.RoadAccessRestrictionType('toll')]),
      RoadAccessKind.restricted,
    );
    expect(
      roadAccessKindOfDataApi(const [
        data_schema.RoadAccessRestrictionType('TOLL'),
      ]),
      RoadAccessKind.restricted,
    );
  });
}
