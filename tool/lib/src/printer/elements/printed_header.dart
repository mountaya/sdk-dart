/// The comment every printed Dart file opens with: that it is generated, from
/// which table of `sdk/elements/` and under which model digest, and that an
/// edit is overwritten.
///
/// [digest] is `modelDigest`, the digest of the model and the tables the
/// printer read, so a printed file names the exact contract it came from, as
/// the client's printed files do.
List<String> printedHeader(String table, {required String digest}) => [
  '// GENERATED FILE. DO NOT EDIT.',
  '//',
  '// Printed by `mise run generate` from `sdk/elements/$table` of',
  '// mountaya/schemas, model digest',
  '// $digest.',
  '// A value that is wrong here is a defect in the contract\'s table, fixed',
  '// there and printed again, and the next print overwrites any edit',
  '// (SPEC.md section 3).',
];

/// Whether [digest] is a model digest: 64 lowercase hexadecimal digits.
bool isModelDigest(String digest) => RegExp(r'^[0-9a-f]{64}$').hasMatch(digest);
