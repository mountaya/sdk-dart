import 'package:mountaya_client/src/queries/rules/persisted_query_digest.dart';
import 'package:mountaya_tool/conformance.dart';
import 'package:test/test.dart';

/// `transport.data.apq-digest`: the digest of the case's document, its constants held to the
/// rule's own.
void main() {
  conformance('transport.data.apq-digest', (c) {
    final constants = c.fixture.constants ?? const {};
    expect(constants['algorithm'], 'SHA-256');
    expect(constants['bytes'], 'utf-8');
    expect(constants['encoding'], 'lowercase-hex');
    expectAgrees(
      persistedQueryDigest(c.inputMap['document'] as String),
      c.expect,
    );
  });
}
