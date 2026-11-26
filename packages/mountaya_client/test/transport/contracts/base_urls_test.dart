import 'package:mountaya_client/mountaya_client.dart';
import 'package:test/test.dart';

void main() {
  test('an absolute override moves its own surface alone', () {
    final origins = BaseUrls(tiles: Uri.parse('https://tiles.example.test/t'));
    expect(origins.tiles, Uri.parse('https://tiles.example.test/t'));
    expect(origins.rest, BaseUrls.standard.rest);
    expect(origins.data, BaseUrls.standard.data);
    expect(BaseUrls.standard.rest, Uri.parse('https://api.mountaya.com'));
    expect(BaseUrls.standard.tiles, Uri.parse('https://tiles.mountaya.com'));
    expect(BaseUrls.standard.data, Uri.parse('https://data.mountaya.com'));
  });

  test('an override with no scheme is refused on every surface, unquoted', () {
    for (final written in ['/proxy/t', 'proxy.example.test', '//proxy.test']) {
      final relative = Uri.parse(written);
      for (final build in <BaseUrls Function()>[
        () => BaseUrls(rest: relative),
        () => BaseUrls(tiles: relative),
        () => BaseUrls(data: relative),
      ]) {
        expect(
          build,
          throwsA(
            isA<ConfigurationException>().having(
              (refusal) => refusal.message,
              'message',
              isNot(contains(written)),
            ),
          ),
          reason: written,
        );
      }
    }
  });
}
