import 'dart:async';

import 'package:fake_async/fake_async.dart';
import 'package:mountaya_client/data_schema.dart' as data_schema;
import 'package:mountaya_client/mountaya_client.dart';
import 'package:mountaya_geo/mountaya_geo.dart';
import 'package:test/test.dart';

/// A search over [sent], each request it asks held open, for the one branch of places.
SearchEngine _search(List<String> sent, {SearchPause? pause}) {
  Future<data_schema.SearchResult> fetch(
    data_schema.SearchInput input,
    AbortSignal signal,
  ) {
    sent.add(input.query);
    return Completer<data_schema.SearchResult>().future;
  }

  final configuration = SearchConfiguration(
    fetch: fetch,
    targets: const [data_schema.SearchTarget.places],
  );
  return pause == null
      ? SearchEngine(configuration: configuration)
      : SearchEngine(configuration: configuration, pause: pause);
}

void main() {
  test('a pause below zero is no pause, as the search it would set up is '
      'refused', () {
    for (final below in const [
      Duration(microseconds: -1),
      Duration(milliseconds: -150),
    ]) {
      expect(SearchPause.of(below), isNull, reason: '$below');
    }
  });

  test('a pause of zero or more is held as it was given', () {
    for (final length in const [
      Duration.zero,
      Duration(microseconds: 1),
      Duration(milliseconds: 600),
    ]) {
      expect(SearchPause.of(length)?.duration, length);
    }
  });

  test('the standard pause is the 150 ms of searchTypingPause', () {
    expect(SearchPause.standard.duration, const Duration(milliseconds: 150));
    expect(SearchPause.standard.duration, searchTypingPause);
    expect(SearchPause.of(searchTypingPause), SearchPause.standard);
    expect(SearchPause.of(Duration.zero), isNot(SearchPause.standard));
  });

  test('a search given a pause of zero asks a round as the query is typed', () {
    fakeAsync((async) {
      final sent = <String>[];
      final search = _search(
        sent,
        pause: SearchPause.of(Duration.zero) ?? fail('zero is a pause'),
      );
      search.setQuery('chamonix');
      async.flushMicrotasks();
      expect(sent, ['chamonix']);
      search.close();
    });
  });

  test('a search given no pause waits the standard one', () {
    fakeAsync((async) {
      final sent = <String>[];
      final search = _search(sent);
      search.setQuery('chamonix');
      async.elapse(
        SearchPause.standard.duration - const Duration(microseconds: 1),
      );
      expect(sent, isEmpty);
      async.elapse(const Duration(microseconds: 1));
      expect(sent, ['chamonix']);
      search.close();
    });
  });
}
