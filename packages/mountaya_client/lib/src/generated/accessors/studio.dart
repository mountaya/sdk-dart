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

import '../../transport/contracts/operation_caller.dart';
import 'studio_activities.dart';
import 'studio_collab.dart';
import 'studio_collections.dart';
import 'studio_itineraries.dart';
import 'studio_layers.dart';
import 'studio_organizations.dart';
import 'studio_zones.dart';

/// The `studio` operations of the Map Studio API, one getter to a resource.
final class Studio {
  /// The `studio` operations, each called through the transport handed in.
  const Studio._(this._caller);

  final OperationCaller _caller;

  /// The `studio.activities` operations.
  StudioActivities get activities => studioActivitiesOf(_caller);

  /// The `studio.collab` operations.
  StudioCollab get collab => studioCollabOf(_caller);

  /// The `studio.collections` operations.
  StudioCollections get collections => studioCollectionsOf(_caller);

  /// The `studio.itineraries` operations.
  StudioItineraries get itineraries => studioItinerariesOf(_caller);

  /// The `studio.layers` operations.
  StudioLayers get layers => studioLayersOf(_caller);

  /// The `studio.organizations` operations.
  StudioOrganizations get organizations => studioOrganizationsOf(_caller);

  /// The `studio.zones` operations.
  StudioZones get zones => studioZonesOf(_caller);
}

/// Returns the accessor `Studio` over [caller], the transport every one of its
/// operations is called through.
Studio studioOf(OperationCaller caller) => Studio._(caller);
