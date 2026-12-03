// GENERATED FILE. DO NOT EDIT.
//
// Printed by `dart run tool/generate.dart` from `sdk/model.json` of
// mountaya/schemas, contract v0.10.0, model digest
// ae129dc290be0275335dd1a351710770ffb5d7d931ad1a311dd6679195a2a401.
// Every name is the contract's, verbatim, its casing included, but an
// enum member's, which is its words in lowerCamelCase (SPEC.md section 3):
// a wrong shape is a defect in the contract's description, fixed there and
// printed again.

// ignore_for_file: non_constant_identifier_names, unintended_html_in_doc_comment

import 'dart:core' as core;

import 'wire.dart' as wire;

/// The code an error carries under `extensions.code`, whichever surface
/// answered it: the union of the codes the Map Studio API's
/// `ErrorExtensionsCode`, the Tile API's `ErrorExtensionsCode` and the Data
/// API's `ErrorCode` declare, so one `switch` reads a failure of any of them
/// (`transport.errors.envelope`).
///
/// `ApiException.code` and `ErrorEntry.code` take it, and
/// `ApiException.hasCode` asks whether any entry of an error carries one.
///
/// It is open: a value this build has never seen decodes as itself, and the
/// constants below are the values the contract names today. It is an extension
/// type, erased at run time, so `is` cannot tell it from a `String`: compare
/// values.
extension type const ApiErrorCode(core.String value) implements core.String {
  /// `BAD_REQUEST`, which the Map Studio API, the Tile API and the Data API
  /// declare.
  static const ApiErrorCode badRequest = ApiErrorCode('BAD_REQUEST');

  /// `VALIDATION_FAILED`, which the Map Studio API, the Tile API and the Data
  /// API declare.
  static const ApiErrorCode validationFailed = ApiErrorCode(
    'VALIDATION_FAILED',
  );

  /// `UNAUTHORIZED`, which the Map Studio API, the Tile API and the Data API
  /// declare.
  static const ApiErrorCode unauthorized = ApiErrorCode('UNAUTHORIZED');

  /// `PAYMENT_REQUIRED`, which the Map Studio API, the Tile API and the Data
  /// API declare.
  static const ApiErrorCode paymentRequired = ApiErrorCode('PAYMENT_REQUIRED');

  /// `LIMIT_REACHED`, which the Map Studio API declares.
  static const ApiErrorCode limitReached = ApiErrorCode('LIMIT_REACHED');

  /// `FORBIDDEN`, which the Map Studio API, the Tile API and the Data API
  /// declare.
  static const ApiErrorCode forbidden = ApiErrorCode('FORBIDDEN');

  /// `NOT_FOUND`, which the Map Studio API, the Tile API and the Data API
  /// declare.
  static const ApiErrorCode notFound = ApiErrorCode('NOT_FOUND');

  /// `METHOD_NOT_ALLOWED`, which the Map Studio API, the Tile API and the Data
  /// API declare.
  static const ApiErrorCode methodNotAllowed = ApiErrorCode(
    'METHOD_NOT_ALLOWED',
  );

  /// `CONFLICT`, which the Map Studio API and the Data API declare.
  static const ApiErrorCode conflict = ApiErrorCode('CONFLICT');

  /// `AI_PROVIDER_NOT_CONFIGURED`, which the Map Studio API declares.
  static const ApiErrorCode aiProviderNotConfigured = ApiErrorCode(
    'AI_PROVIDER_NOT_CONFIGURED',
  );

  /// `IDEMPOTENCY_KEY_IN_USE`, which the Map Studio API declares.
  static const ApiErrorCode idempotencyKeyInUse = ApiErrorCode(
    'IDEMPOTENCY_KEY_IN_USE',
  );

  /// `IDEMPOTENCY_ANSWER_UNAVAILABLE`, which the Map Studio API declares.
  static const ApiErrorCode idempotencyAnswerUnavailable = ApiErrorCode(
    'IDEMPOTENCY_ANSWER_UNAVAILABLE',
  );

  /// `REDELIVERY_IN_PROGRESS`, which the Map Studio API declares.
  static const ApiErrorCode redeliveryInProgress = ApiErrorCode(
    'REDELIVERY_IN_PROGRESS',
  );

  /// `SECRET_ROTATION_IN_OVERLAP`, which the Map Studio API declares.
  static const ApiErrorCode secretRotationInOverlap = ApiErrorCode(
    'SECRET_ROTATION_IN_OVERLAP',
  );

  /// `PRECONDITION_FAILED`, which the Map Studio API declares.
  static const ApiErrorCode preconditionFailed = ApiErrorCode(
    'PRECONDITION_FAILED',
  );

  /// `PAYLOAD_TOO_LARGE`, which the Map Studio API and the Data API declare.
  static const ApiErrorCode payloadTooLarge = ApiErrorCode('PAYLOAD_TOO_LARGE');

  /// `TOO_MANY_REQUESTS`, which the Map Studio API, the Tile API and the Data
  /// API declare.
  static const ApiErrorCode tooManyRequests = ApiErrorCode('TOO_MANY_REQUESTS');

  /// `INTERNAL_ERROR`, which the Map Studio API, the Tile API and the Data API
  /// declare.
  static const ApiErrorCode internalError = ApiErrorCode('INTERNAL_ERROR');

  /// `NOT_IMPLEMENTED`, which the Map Studio API and the Data API declare.
  static const ApiErrorCode notImplemented = ApiErrorCode('NOT_IMPLEMENTED');

  /// `BAD_GATEWAY`, which the Map Studio API and the Data API declare.
  static const ApiErrorCode badGateway = ApiErrorCode('BAD_GATEWAY');

  /// `SERVICE_UNAVAILABLE`, which the Map Studio API and the Data API declare.
  static const ApiErrorCode serviceUnavailable = ApiErrorCode(
    'SERVICE_UNAVAILABLE',
  );

  /// `GATEWAY_TIMEOUT`, which the Map Studio API, the Tile API and the Data API
  /// declare.
  static const ApiErrorCode gatewayTimeout = ApiErrorCode('GATEWAY_TIMEOUT');

  /// Reads an `ApiErrorCode` from its wire value, which may be one this build
  /// has never seen.
  static ApiErrorCode fromJson(core.Object? json) =>
      ApiErrorCode(wire.string(json));
}
