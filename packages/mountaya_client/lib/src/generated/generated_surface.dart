// GENERATED FILE. DO NOT EDIT.
//
// Printed by `dart run tool/generate.dart` from `sdk/model.json` of
// mountaya/schemas, contract v0.10.0, model digest
// d6360371707850f03fb8482e01b3f361117a4e4785406d48a35a5c39cc6ce1eb.
// Every name is the contract's, verbatim, its casing included, but an
// enum member's, which is its words in lowerCamelCase (SPEC.md section 3):
// a wrong shape is a defect in the contract's description, fixed there and
// printed again.

// ignore_for_file: non_constant_identifier_names, unintended_html_in_doc_comment

import '../transport/contracts/operation_caller.dart';
import 'accessors/agent.dart';
import 'accessors/data.dart';
import 'accessors/studio.dart';
import 'accessors/tiles.dart';

/// The printed surface of the contract: a getter for each group of the Map
/// Studio API, and one for the Tile API and the Data API, each answering the
/// accessor its operations hang on,
/// `studio.itineraries.postItineraryDuplicate(...)`.
///
/// The client holds one, and every operation it calls goes through the
/// transport handed in.
final class GeneratedSurface {
  /// The surface, every operation called through the transport handed in.
  const GeneratedSurface(this._caller);

  final OperationCaller _caller;

  /// The `agent` operations of the Map Studio API, one getter to a resource.
  Agent get agent => agentOf(_caller);

  /// The `studio` operations of the Map Studio API, one getter to a resource.
  Studio get studio => studioOf(_caller);

  /// The operations of the Tile API a caller awaits, one method to an
  /// operation. The tile routes themselves are URL templates a map fetches, and
  /// no method here binds one.
  Tiles get tiles => tilesOf(_caller);

  /// The operations of the Data API, one method to an operation. A `select`
  /// narrows the document sent and never the type returned: a field the
  /// selection leaves out is `null` in the result.
  Data get data => dataOf(_caller);
}
