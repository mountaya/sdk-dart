// GENERATED FILE. DO NOT EDIT.
//
// Printed by `dart run tool/generate.dart` from `sdk/model.json` of
// mountaya/schemas, contract v0.10.0, model digest
// ae129dc290be0275335dd1a351710770ffb5d7d931ad1a311dd6679195a2a401.
// Every name is the contract's, verbatim, its casing included, but an
// enum member's, which is its words in lowerCamelCase (SPEC.md section 3):
// a wrong shape is a defect in the contract's description, fixed there and
// printed again.

// ignore_for_file: implementation_imports, non_constant_identifier_names, unintended_html_in_doc_comment

import 'dart:core' as core;

import 'package:mountaya_client/src/generated/wire.dart' as wire;

/// The SDK a request named itself as, in its `X-Mountaya-Client` header
/// (`mountaya-<language>/<version>`), which every official SDK sends on each
/// request it makes. It is reported as the request sent it, and whether the
/// request is counted, limited or invoiced never depends on it. A client that
/// is not one of the SDKs may send any of these values, so a figure under one
/// says what its requests claimed.
///
/// It is open: a value this build has never seen decodes as itself, and the
/// constants below are the values the contract names today. It is an extension
/// type, erased at run time, so `is` cannot tell it from a `String`: compare
/// values.
extension type const UsageClientName(core.String value) implements core.String {
  /// Requests that named the TypeScript SDK, `mountaya-typescript/<version>`.
  static const UsageClientName sdkTypescript = UsageClientName(
    'sdk-typescript',
  );

  /// Requests that named the Swift SDK, `mountaya-swift/<version>`.
  static const UsageClientName sdkSwift = UsageClientName('sdk-swift');

  /// Requests that named the Kotlin SDK, `mountaya-kotlin/<version>`.
  static const UsageClientName sdkKotlin = UsageClientName('sdk-kotlin');

  /// Requests that named the Dart SDK, `mountaya-dart/<version>`.
  static const UsageClientName sdkDart = UsageClientName('sdk-dart');

  /// Requests that named no SDK: no `X-Mountaya-Client` header, one sent more
  /// than once or longer than 64 bytes, one naming none of the SDKs above, or a
  /// figure recorded before the API read the header. Its version is always
  /// `null`.
  static const UsageClientName unknown = UsageClientName('unknown');

  /// Reads a `UsageClientName` from its wire value, which may be one this build
  /// has never seen.
  static UsageClientName fromJson(core.Object? json) =>
      UsageClientName(wire.string(json));
}
