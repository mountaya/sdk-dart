import 'package:mountaya_client/data_schema.dart' as data_schema;
import 'package:mountaya_geo/mountaya_geo.dart';
import 'package:test/test.dart';

/// `geo.search.rows` states no case of a result with no identity; this holds
/// the answer `CONTRACT-GAPS.md` gives for it.
void main() {
  test('a collection with no id is no row', () {
    expect(
      collectionRow(
        const data_schema.CollectionSearchResult(name: 'Alpine huts'),
        'alp',
      ),
      isNull,
    );
    expect(
      collectionRow(
        const data_schema.CollectionSearchResult(
          id: 'c-1',
          name: 'Alpine huts',
        ),
        'alp',
      )?.id,
      'collection:c-1',
    );
  });
}
