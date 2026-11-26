import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:mountaya_admin/admin_schema.dart' as admin_schema;
import 'package:mountaya_admin/mountaya_admin.dart';
import 'package:mountaya_client/mountaya_client.dart';
import 'package:mountaya_client/rest_schema.dart' as rest_schema;
import 'package:test/test.dart';

/// The printed walk of a paged listing (`transport.pagination.walk`): the method named `walk`
/// before its operation's name, which sends the operation's typed query on every page and answers
/// each row as its printed type.
///
/// The listing is the admin unit's `getOrganizationMembers`, three pages of two members, each page
/// named by the cursor that asks for it, its rows of the core's `OrganizationRole` beside the
/// unit's own types.
void main() {
  test(
    'walks every page, sending the typed query on each and reading every row as its type',
    () async {
      final listing = _Listing();
      final members = await listing.client.admin.members
          .walkGetOrganizationMembers(
            organization_id: 'org_1',
            query: const admin_schema.GetOrganizationMembersQuery(
              role: rest_schema.OrganizationRole.admin,
              limit: 7,
            ),
            pageSize: 2,
          )
          .toList();
      expect(
        [for (final member in members) member.user_id],
        ['usr_0', 'usr_1', 'usr_2', 'usr_3', 'usr_4', 'usr_5'],
      );
      expect(members.first.role, rest_schema.OrganizationRole.admin);
      expect(members.first.joined_at, DateTime.utc(2026, 11, 1));
      expect(listing.requests, hasLength(3));
      expect([
        for (final url in listing.requests) url.path,
      ], everyElement('/v1/organizations/org_1/members'));
      expect(
        [for (final url in listing.requests) url.queryParameters['cursor']],
        [null, 'c1', 'c2'],
      );
      expect([
        for (final url in listing.requests) url.queryParameters['limit'],
      ], everyElement('2'));
      expect([
        for (final url in listing.requests) url.queryParameters['role'],
      ], everyElement('admin'));
      await listing.client.close();
    },
  );

  test(
    'resumes from the cursor its query holds, and stops at its ceiling on requests',
    () async {
      final listing = _Listing();
      final members = await listing.client.admin.members
          .walkGetOrganizationMembers(
            organization_id: 'org_1',
            query: const admin_schema.GetOrganizationMembersQuery(cursor: 'c1'),
            maxPages: 1,
          )
          .toList();
      expect(
        [for (final member in members) member.user_id],
        ['usr_2', 'usr_3'],
      );
      expect(
        [for (final url in listing.requests) url.queryParameters['cursor']],
        ['c1'],
      );
      expect(
        listing.requests.single.queryParameters['limit'],
        '${PageWalk.defaultPageSize}',
      );
      await listing.client.close();
    },
  );

  test('refuses a page size out of its range before any request', () async {
    final listing = _Listing();
    await expectLater(
      listing.client.admin.members.walkGetOrganizationMembers(
        organization_id: 'org_1',
        pageSize: PageWalk.maxPageSize + 1,
      ),
      emitsError(isA<ConfigurationException>()),
    );
    expect(listing.requests, isEmpty);
    await listing.client.close();
  });

  test('requests no further page once its subscription is cancelled', () async {
    final listing = _Listing();
    final first = await listing.client.admin.members
        .walkGetOrganizationMembers(organization_id: 'org_1', pageSize: 2)
        .first;
    expect(first.user_id, 'usr_0');
    await pumpEventQueue();
    expect(listing.requests, hasLength(1));
    await listing.client.close();
  });
}

/// A client over a listing of six members, two to a page: the page each cursor names, and the
/// cursor of the page after it.
final class _Listing {
  factory _Listing() {
    final requests = <Uri>[];
    final client = Mountaya(
      credential: Credential.publishable(
        key: 'pk_test_abc',
        sessionToken: const SessionToken.value('sess_abc'),
      ),
      httpClient: MockClient((request) async {
        requests.add(request.url);
        final (from, next) = switch (request.url.queryParameters['cursor']) {
          null => (0, 'c1'),
          'c1' => (2, 'c2'),
          'c2' => (4, null),
          final other => throw StateError('no page is named by `$other`'),
        };
        return http.Response(
          jsonEncode({
            'data': [
              for (var row = from; row < from + 2; row++)
                {
                  'user_id': 'usr_$row',
                  'role': 'admin',
                  'joined_at': '2026-11-01T00:00:00Z',
                },
            ],
            'extensions': {
              'metadata': {
                'pagination': {'limit': 2, 'next_cursor': next},
              },
            },
          }),
          200,
          headers: {'content-type': 'application/json'},
        );
      }),
    );
    return _Listing._(client, requests);
  }

  _Listing._(this.client, this.requests);

  /// The client, its every request answered from the listing.
  final Mountaya client;

  /// Every request the client sent, in order.
  final List<Uri> requests;
}
