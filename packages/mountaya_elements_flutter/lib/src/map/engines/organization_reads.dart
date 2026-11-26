import 'dart:async';

import 'package:mountaya_client/mountaya_client.dart';
import 'package:mountaya_client/rest_schema.dart' as rest_schema;

/// The reads of an organization the maps of the process share, one per
/// publishable key and Map Studio API origin (`map.organization.read`).
///
/// A map reads its organization through `postOrganizationLookup`, the core's
/// operation, its client's publishable key in the body and no credential
/// sent, and every map whose client holds that key and sends its Map Studio
/// API requests to the same origin shares the read for as long as the
/// process lives: a read in flight is waited on rather than sent again, and
/// an answer is kept. The origin is part of what the read is kept under, so
/// a client pointed at a staging origin never shares an answer with one
/// pointed at production, even under the same key. A read that fails is kept
/// by nobody, so every load waiting on it fails and the next asks again; a
/// read that reaches the transport's own time budget fails as any read does.
abstract final class OrganizationReads {
  static final Map<String, Future<rest_schema.Organization>> _reading = {};
  static final Map<String, rest_schema.Organization> _answered = {};

  /// The organization the key [key] was minted for, as read through [client]:
  /// the answer kept, else the read in flight, else a read sent now.
  static Future<rest_schema.Organization> read(Mountaya client, String key) {
    final held = '${client.baseUrls.rest}\n$key';
    if (_answered[held] case final answer?) return Future.value(answer);
    return _reading[held] ??= _send(client, key, held);
  }

  static Future<rest_schema.Organization> _send(
    Mountaya client,
    String key,
    String held,
  ) async {
    try {
      final response = await client.studio.organizations.postOrganizationLookup(
        body: rest_schema.OrganizationLookupParams(publishable_key: key),
      );
      final organization = response.data;
      _answered[held] = organization;
      return organization;
    } finally {
      unawaited(_reading.remove(held));
    }
  }
}
