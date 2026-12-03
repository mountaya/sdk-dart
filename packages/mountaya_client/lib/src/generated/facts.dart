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

import '../../data_schema.dart' as data_schema;
import '../../rest_schema.dart' as rest_schema;
import '../../tile_schema.dart' as tile_schema;
import '../geojson/contracts/geojson.dart' as rfc7946;
import '../transport/contracts/operation_declaration.dart';
import 'accessors/agent_runs.dart';
import 'accessors/data.dart';
import 'accessors/studio_activities.dart';
import 'accessors/studio_collab.dart';
import 'accessors/studio_collections.dart';
import 'accessors/studio_itineraries.dart';
import 'accessors/studio_layers.dart';
import 'accessors/studio_organizations.dart';
import 'accessors/studio_zones.dart';
import 'accessors/tiles.dart';
import 'wire.dart' as wire;

/// Every REST operation's declaration the core prints, in the model's order.
const core.List<OperationDeclaration> restOperations = [
  deleteCollectionDeclaration,
  deleteCollectionItineraryDeclaration,
  deleteCollectionShareLinkDeclaration,
  deleteCollectionZoneDeclaration,
  deleteItineraryDeclaration,
  deleteItineraryPublicationDeclaration,
  deleteItinerarySegmentDeclaration,
  deleteItinerarySegmentGroupDeclaration,
  deleteItineraryShareLinkDeclaration,
  deleteItineraryWaypointDeclaration,
  deleteZoneDeclaration,
  deleteZonePublicationDeclaration,
  getActivitiesDeclaration,
  getAgentRunEventsDeclaration,
  getCollectionDeclaration,
  getCollectionItinerariesDeclaration,
  getCollectionShareLinkDeclaration,
  getCollectionZonesDeclaration,
  getCollectionsDeclaration,
  getItinerariesDeclaration,
  getItineraryDeclaration,
  getItineraryEventsDeclaration,
  getItineraryExportDeclaration,
  getItineraryPaceDeclaration,
  getItineraryShareLinkDeclaration,
  getLayersDeclaration,
  getOrganizationEventsDeclaration,
  getZoneDeclaration,
  getZoneEventsDeclaration,
  getZonesDeclaration,
  patchCollectionDeclaration,
  patchCollectionItineraryDeclaration,
  patchItineraryDeclaration,
  patchItinerarySegmentDeclaration,
  patchItinerarySegmentGroupDeclaration,
  patchItineraryWaypointDeclaration,
  patchZoneDeclaration,
  postAgentRunDeclaration,
  postAgentRunFeedbackDeclaration,
  postAgentRunInputDeclaration,
  postCollectionDeclaration,
  postCollectionItinerariesDeclaration,
  postCollectionShareLinkDeclaration,
  postCollectionShareLinkRotateDeclaration,
  postCollectionZonesDeclaration,
  postItineraryDeclaration,
  postItineraryCollabDeclaration,
  postItineraryDuplicateDeclaration,
  postItineraryImportDeclaration,
  postItineraryPreviewDeclaration,
  postItineraryPublicationDeclaration,
  postItinerarySegmentDeclaration,
  postItinerarySegmentConvertDeclaration,
  postItinerarySegmentGroupDeclaration,
  postItinerarySegmentMergeDeclaration,
  postItinerarySegmentSplitDeclaration,
  postItineraryShareLinkDeclaration,
  postItineraryShareLinkRotateDeclaration,
  postItineraryWaypointDeclaration,
  postOrganizationLookupDeclaration,
  postZoneDeclaration,
  postZoneCollabDeclaration,
  postZonePublicationDeclaration,
];

/// Every Tile API operation's declaration, in the model's order.
const core.List<OperationDeclaration> tileOperations = [
  getCollectionSpecificationDeclaration,
  getItinerariesSpecificationDeclaration,
  getItinerarySpecificationDeclaration,
  getOverlaySpecificationDeclaration,
  getTileLayersDeclaration,
  getZonesSpecificationDeclaration,
];

/// Every Data API operation's declaration, in the model's order.
const core.List<DataOperation> dataOperations = [
  analyzeGeometryDeclaration,
  directionsDeclaration,
  exportItineraryDeclaration,
  geocodeDeclaration,
  isochronesDeclaration,
  itineraryDeclaration,
  matrixDeclaration,
  poisDeclaration,
  reverseGeocodeDeclaration,
  searchDeclaration,
  suggestionsDeclaration,
  terrainGridDeclaration,
  terrainProfileDeclaration,
  terrainSamplesDeclaration,
];

/// Every Data API operation's field tree, by the operation's name.
const core.Map<core.String, core.Map<core.String, core.Object?>>
dataFieldTrees = {
  'analyzeGeometry': analyzeGeometryFieldTree,
  'directions': directionsFieldTree,
  'exportItinerary': exportItineraryFieldTree,
  'geocode': geocodeFieldTree,
  'isochrones': isochronesFieldTree,
  'itinerary': itineraryFieldTree,
  'matrix': matrixFieldTree,
  'pois': poisFieldTree,
  'reverseGeocode': reverseGeocodeFieldTree,
  'search': searchFieldTree,
  'suggestions': suggestionsFieldTree,
  'terrainGrid': terrainGridFieldTree,
  'terrainProfile': terrainProfileFieldTree,
  'terrainSamples': terrainSamplesFieldTree,
};

/// Reads the wire JSON of each type the Map Studio API answers or is sent, by
/// its name, and writes it back.
final core.Map<core.String, core.Object? Function(core.Object?)>
restRoundTrips = {
  'Activity': (json) => rest_schema.Activity.fromJson(json).toJson(),
  'ActivityCapabilities': (json) =>
      rest_schema.ActivityCapabilities.fromJson(json).toJson(),
  'ActivitySlug': (json) => rest_schema.ActivitySlug.fromJson(json),
  'AgentAwaitingInputEvent': (json) =>
      rest_schema.AgentAwaitingInputEvent.fromJson(json).toJson(),
  'AgentBudgetDimension': (json) =>
      rest_schema.AgentBudgetDimension.fromJson(json),
  'AgentBudgetExhaustedEvent': (json) =>
      rest_schema.AgentBudgetExhaustedEvent.fromJson(json).toJson(),
  'AgentChecksUnmetEvent': (json) =>
      rest_schema.AgentChecksUnmetEvent.fromJson(json).toJson(),
  'AgentClientToolManifest': (json) =>
      rest_schema.AgentClientToolManifest.fromJson(json).toJson(),
  'AgentCloseInput': (json) =>
      rest_schema.AgentCloseInput.fromJson(json).toJson(),
  'AgentConfirmInput': (json) =>
      rest_schema.AgentConfirmInput.fromJson(json).toJson(),
  'AgentConfirmRequiredEvent': (json) =>
      rest_schema.AgentConfirmRequiredEvent.fromJson(json).toJson(),
  'AgentDoneEvent': (json) =>
      rest_schema.AgentDoneEvent.fromJson(json).toJson(),
  'AgentErrorCode': (json) => rest_schema.AgentErrorCode.fromJson(json),
  'AgentErrorEvent': (json) =>
      rest_schema.AgentErrorEvent.fromJson(json).toJson(),
  'AgentManifestUpdateInput': (json) =>
      rest_schema.AgentManifestUpdateInput.fromJson(json).toJson(),
  'AgentMessageDeltaEvent': (json) =>
      rest_schema.AgentMessageDeltaEvent.fromJson(json).toJson(),
  'AgentMessageEvent': (json) =>
      rest_schema.AgentMessageEvent.fromJson(json).toJson(),
  'AgentReconnectEvent': (json) =>
      rest_schema.AgentReconnectEvent.fromJson(json).toJson(),
  'AgentRun': (json) => rest_schema.AgentRun.fromJson(json).toJson(),
  'AgentRunCreateParams': (json) =>
      rest_schema.AgentRunCreateParams.fromJson(json).toJson(),
  'AgentRunEvent': (json) => rest_schema.AgentRunEvent.fromJson(json).toJson(),
  'AgentRunEventType': (json) => rest_schema.AgentRunEventType.fromJson(json),
  'AgentRunFeedbackParams': (json) =>
      rest_schema.AgentRunFeedbackParams.fromJson(json).toJson(),
  'AgentRunFeedbackRating': (json) =>
      rest_schema.AgentRunFeedbackRating.fromJson(json),
  'AgentRunInputParams': (json) =>
      rest_schema.AgentRunInputParams.fromJson(json).toJson(),
  'AgentRunInputType': (json) => rest_schema.AgentRunInputType.fromJson(json),
  'AgentRunProfile': (json) => rest_schema.AgentRunProfile.fromJson(json),
  'AgentRunReason': (json) => rest_schema.AgentRunReason.fromJson(json),
  'AgentToolAbandonedEvent': (json) =>
      rest_schema.AgentToolAbandonedEvent.fromJson(json).toJson(),
  'AgentToolAbandonedReason': (json) =>
      rest_schema.AgentToolAbandonedReason.fromJson(json),
  'AgentToolCallEvent': (json) =>
      rest_schema.AgentToolCallEvent.fromJson(json).toJson(),
  'AgentToolCallTarget': (json) =>
      rest_schema.AgentToolCallTarget.fromJson(json),
  'AgentToolErrorCode': (json) => rest_schema.AgentToolErrorCode.fromJson(json),
  'AgentToolResultEvent': (json) =>
      rest_schema.AgentToolResultEvent.fromJson(json).toJson(),
  'AgentToolResultInput': (json) =>
      rest_schema.AgentToolResultInput.fromJson(json).toJson(),
  'AgentUserMessageInput': (json) =>
      rest_schema.AgentUserMessageInput.fromJson(json).toJson(),
  'Boundaries': (json) => rest_schema.Boundaries.fromJson(json).toJson(),
  'CategoryActivities': (json) =>
      rest_schema.CategoryActivities.fromJson(json).toJson(),
  'CategoryOverlays': (json) =>
      rest_schema.CategoryOverlays.fromJson(json).toJson(),
  'CollabChangeAction': (json) => rest_schema.CollabChangeAction.fromJson(json),
  'CollabChangeKind': (json) => rest_schema.CollabChangeKind.fromJson(json),
  'CollabCollectionChangedEvent': (json) =>
      rest_schema.CollabCollectionChangedEvent.fromJson(json).toJson(),
  'CollabCursorEvent': (json) =>
      rest_schema.CollabCursorEvent.fromJson(json).toJson(),
  'CollabCursorSignal': (json) =>
      rest_schema.CollabCursorSignal.fromJson(json).toJson(),
  'CollabDraftClearEvent': (json) =>
      rest_schema.CollabDraftClearEvent.fromJson(json).toJson(),
  'CollabDraftClearSignal': (json) =>
      rest_schema.CollabDraftClearSignal.fromJson(json).toJson(),
  'CollabDraftUpdateEvent': (json) =>
      rest_schema.CollabDraftUpdateEvent.fromJson(json).toJson(),
  'CollabDraftUpdateSignal': (json) =>
      rest_schema.CollabDraftUpdateSignal.fromJson(json).toJson(),
  'CollabEntity': (json) => rest_schema.CollabEntity.fromJson(json).toJson(),
  'CollabEntityKind': (json) => rest_schema.CollabEntityKind.fromJson(json),
  'CollabItineraryChangedEvent': (json) =>
      rest_schema.CollabItineraryChangedEvent.fromJson(json).toJson(),
  'CollabLock': (json) => rest_schema.CollabLock.fromJson(json).toJson(),
  'CollabLockAcquireSignal': (json) =>
      rest_schema.CollabLockAcquireSignal.fromJson(json).toJson(),
  'CollabLockAcquiredEvent': (json) =>
      rest_schema.CollabLockAcquiredEvent.fromJson(json).toJson(),
  'CollabLockReleaseSignal': (json) =>
      rest_schema.CollabLockReleaseSignal.fromJson(json).toJson(),
  'CollabLockReleasedEvent': (json) =>
      rest_schema.CollabLockReleasedEvent.fromJson(json).toJson(),
  'CollabLockSnapshotEvent': (json) =>
      rest_schema.CollabLockSnapshotEvent.fromJson(json).toJson(),
  'CollabMember': (json) => rest_schema.CollabMember.fromJson(json).toJson(),
  'CollabPosition': (json) =>
      rest_schema.CollabPosition.fromJson(json).toJson(),
  'CollabPresenceJoinEvent': (json) =>
      rest_schema.CollabPresenceJoinEvent.fromJson(json).toJson(),
  'CollabPresenceLeaveEvent': (json) =>
      rest_schema.CollabPresenceLeaveEvent.fromJson(json).toJson(),
  'CollabPresenceSnapshotEvent': (json) =>
      rest_schema.CollabPresenceSnapshotEvent.fromJson(json).toJson(),
  'CollabReconnectEvent': (json) =>
      rest_schema.CollabReconnectEvent.fromJson(json).toJson(),
  'CollabSegmentChangedEvent': (json) =>
      rest_schema.CollabSegmentChangedEvent.fromJson(json).toJson(),
  'CollabSelectionEvent': (json) =>
      rest_schema.CollabSelectionEvent.fromJson(json).toJson(),
  'CollabSelectionKind': (json) =>
      rest_schema.CollabSelectionKind.fromJson(json),
  'CollabSelectionRef': (json) =>
      rest_schema.CollabSelectionRef.fromJson(json).toJson(),
  'CollabSelectionSignal': (json) =>
      rest_schema.CollabSelectionSignal.fromJson(json).toJson(),
  'CollabSignalParams': (json) =>
      rest_schema.CollabSignalParams.fromJson(json).toJson(),
  'CollabSignalType': (json) => rest_schema.CollabSignalType.fromJson(json),
  'CollabStreamEvent': (json) =>
      rest_schema.CollabStreamEvent.fromJson(json).toJson(),
  'CollabStreamEventType': (json) =>
      rest_schema.CollabStreamEventType.fromJson(json),
  'CollabWaypointChangedEvent': (json) =>
      rest_schema.CollabWaypointChangedEvent.fromJson(json).toJson(),
  'CollabZoneChangedEvent': (json) =>
      rest_schema.CollabZoneChangedEvent.fromJson(json).toJson(),
  'Collection': (json) => rest_schema.Collection.fromJson(json).toJson(),
  'CollectionCount': (json) =>
      rest_schema.CollectionCount.fromJson(json).toJson(),
  'CollectionCreateParams': (json) =>
      rest_schema.CollectionCreateParams.fromJson(json).toJson(),
  'CollectionItinerariesAddParams': (json) =>
      rest_schema.CollectionItinerariesAddParams.fromJson(json).toJson(),
  'CollectionItineraryUpdateParams': (json) =>
      rest_schema.CollectionItineraryUpdateParams.fromJson(json).toJson(),
  'CollectionUpdateParams': (json) =>
      rest_schema.CollectionUpdateParams.fromJson(json).toJson(),
  'CollectionZonesAddParams': (json) =>
      rest_schema.CollectionZonesAddParams.fromJson(json).toJson(),
  'ConflictMetadata': (json) =>
      rest_schema.ConflictMetadata.fromJson(json).toJson(),
  'Elevation': (json) => rest_schema.Elevation.fromJson(json).toJson(),
  'ElevationTileSize': (json) => rest_schema.ElevationTileSize.fromJson(json),
  'EmbeddedStudioDefaultProps': (json) =>
      rest_schema.EmbeddedStudioDefaultProps.fromJson(json).toJson(),
  'EmbeddedStudioSafetyRules': (json) =>
      rest_schema.EmbeddedStudioSafetyRules.fromJson(json).toJson(),
  'EmbeddedStudioTheme': (json) =>
      rest_schema.EmbeddedStudioTheme.fromJson(json).toJson(),
  'EmbeddedStudioThemeColors': (json) =>
      rest_schema.EmbeddedStudioThemeColors.fromJson(json).toJson(),
  'ExportFormat': (json) => rest_schema.ExportFormat.fromJson(json),
  'ExportVariant': (json) => rest_schema.ExportVariant.fromJson(json),
  'GeoJSONGeometry': (json) => wire.geometry(json).toJson(),
  'GeoJSONGeometryCollection': (json) =>
      wire.geometryOf<rfc7946.GeoJsonGeometryCollection>(json).toJson(),
  'GeoJSONLineString': (json) =>
      wire.geometryOf<rfc7946.GeoJsonLineString>(json).toJson(),
  'GeoJSONMultiLineString': (json) =>
      wire.geometryOf<rfc7946.GeoJsonMultiLineString>(json).toJson(),
  'GeoJSONMultiPoint': (json) =>
      wire.geometryOf<rfc7946.GeoJsonMultiPoint>(json).toJson(),
  'GeoJSONMultiPolygon': (json) =>
      wire.geometryOf<rfc7946.GeoJsonMultiPolygon>(json).toJson(),
  'GeoJSONPoint': (json) =>
      wire.geometryOf<rfc7946.GeoJsonPoint>(json).toJson(),
  'GeoJSONPolygon': (json) =>
      wire.geometryOf<rfc7946.GeoJsonPolygon>(json).toJson(),
  'IdempotentReplayed': (json) => rest_schema.IdempotentReplayed.fromJson(json),
  'ImportGranularity': (json) => rest_schema.ImportGranularity.fromJson(json),
  'ImportProvider': (json) => rest_schema.ImportProvider.fromJson(json),
  'ImportRecommendationReason': (json) =>
      rest_schema.ImportRecommendationReason.fromJson(json),
  'ImportWarning': (json) => rest_schema.ImportWarning.fromJson(json),
  'Itinerary': (json) => rest_schema.Itinerary.fromJson(json).toJson(),
  'ItineraryCount': (json) =>
      rest_schema.ItineraryCount.fromJson(json).toJson(),
  'ItineraryCreateParams': (json) =>
      rest_schema.ItineraryCreateParams.fromJson(json).toJson(),
  'ItineraryDirectionsStep': (json) =>
      rest_schema.ItineraryDirectionsStep.fromJson(json).toJson(),
  'ItineraryDuplicateParams': (json) =>
      rest_schema.ItineraryDuplicateParams.fromJson(json).toJson(),
  'ItineraryImportConfirmParams': (json) =>
      rest_schema.ItineraryImportConfirmParams.fromJson(json).toJson(),
  'ItineraryImportConfirmSegment': (json) =>
      rest_schema.ItineraryImportConfirmSegment.fromJson(json).toJson(),
  'ItineraryImportConfirmWaypoint': (json) =>
      rest_schema.ItineraryImportConfirmWaypoint.fromJson(json).toJson(),
  'ItineraryImportPreview': (json) =>
      rest_schema.ItineraryImportPreview.fromJson(json).toJson(),
  'ItineraryPace': (json) => rest_schema.ItineraryPace.fromJson(json).toJson(),
  'ItineraryPaceSegment': (json) =>
      rest_schema.ItineraryPaceSegment.fromJson(json).toJson(),
  'ItinerarySegment': (json) =>
      rest_schema.ItinerarySegment.fromJson(json).toJson(),
  'ItinerarySegmentGroup': (json) =>
      rest_schema.ItinerarySegmentGroup.fromJson(json).toJson(),
  'ItineraryStatus': (json) => rest_schema.ItineraryStatus.fromJson(json),
  'ItineraryUpdateParams': (json) =>
      rest_schema.ItineraryUpdateParams.fromJson(json).toJson(),
  'ItineraryWaypoint': (json) =>
      rest_schema.ItineraryWaypoint.fromJson(json).toJson(),
  'ItineraryWithDetails': (json) =>
      rest_schema.ItineraryWithDetails.fromJson(json).toJson(),
  'Language': (json) => rest_schema.Language.fromJson(json),
  'Layers': (json) => rest_schema.Layers.fromJson(json).toJson(),
  'LimitKey': (json) => rest_schema.LimitKey.fromJson(json),
  'ListMetadata': (json) => rest_schema.ListMetadata.fromJson(json).toJson(),
  'LocaleMap': (json) => wire.mapOf(wire.nullableOf(wire.string))(json),
  'Locales': (json) => rest_schema.Locales.fromJson(json).toJson(),
  'ManeuverType': (json) => rest_schema.ManeuverType.fromJson(json),
  'Organization': (json) => rest_schema.Organization.fromJson(json).toJson(),
  'OrganizationLookupParams': (json) =>
      rest_schema.OrganizationLookupParams.fromJson(json).toJson(),
  'OrganizationRole': (json) => rest_schema.OrganizationRole.fromJson(json),
  'OrganizationSettings': (json) =>
      rest_schema.OrganizationSettings.fromJson(json).toJson(),
  'Overlay': (json) => rest_schema.Overlay.fromJson(json).toJson(),
  'OverlayCapabilities': (json) =>
      rest_schema.OverlayCapabilities.fromJson(json).toJson(),
  'OverlayContentType': (json) => rest_schema.OverlayContentType.fromJson(json),
  'OverlaySupportedCapabilities': (json) =>
      rest_schema.OverlaySupportedCapabilities.fromJson(json).toJson(),
  'PaginationMetadata': (json) =>
      rest_schema.PaginationMetadata.fromJson(json).toJson(),
  'ProposedCandidate': (json) =>
      rest_schema.ProposedCandidate.fromJson(json).toJson(),
  'ProposedSegment': (json) =>
      rest_schema.ProposedSegment.fromJson(json).toJson(),
  'ProposedWaypoint': (json) =>
      rest_schema.ProposedWaypoint.fromJson(json).toJson(),
  'RangeType': (json) => rest_schema.RangeType.fromJson(json),
  'ReadSurface': (json) => rest_schema.ReadSurface.fromJson(json),
  'RelationToUser': (json) =>
      rest_schema.RelationToUser.fromJson(json).toJson(),
  'ResponseMetadataCreatedPart': (json) =>
      rest_schema.ResponseMetadataCreatedPart.fromJson(json).toJson(),
  'ResponseMetadataIdempotentAnswer': (json) =>
      rest_schema.ResponseMetadataIdempotentAnswer.fromJson(json).toJson(),
  'ResponseMetadataLimitReached': (json) =>
      rest_schema.ResponseMetadataLimitReached.fromJson(json).toJson(),
  'ResponseMetadataLockConflict': (json) =>
      rest_schema.ResponseMetadataLockConflict.fromJson(json).toJson(),
  'ResponseMetadataPatchCollection': (json) =>
      rest_schema.ResponseMetadataPatchCollection.fromJson(json).toJson(),
  'ResponseMetadataPatchItinerary': (json) =>
      rest_schema.ResponseMetadataPatchItinerary.fromJson(json).toJson(),
  'ResponseMetadataPatchZone': (json) =>
      rest_schema.ResponseMetadataPatchZone.fromJson(json).toJson(),
  'ResponseMetadataPostCollection': (json) =>
      rest_schema.ResponseMetadataPostCollection.fromJson(json).toJson(),
  'ResponseMetadataPostItinerary': (json) =>
      rest_schema.ResponseMetadataPostItinerary.fromJson(json).toJson(),
  'ResponseMetadataPostZone': (json) =>
      rest_schema.ResponseMetadataPostZone.fromJson(json).toJson(),
  'RoadAccessInfo': (json) =>
      rest_schema.RoadAccessInfo.fromJson(json).toJson(),
  'RoadAccessRestrictionType': (json) =>
      rest_schema.RoadAccessRestrictionType.fromJson(json),
  'SegmentConvertParams': (json) =>
      rest_schema.SegmentConvertParams.fromJson(json).toJson(),
  'SegmentCreateParams': (json) =>
      rest_schema.SegmentCreateParams.fromJson(json).toJson(),
  'SegmentGroupCreateParams': (json) =>
      rest_schema.SegmentGroupCreateParams.fromJson(json).toJson(),
  'SegmentGroupUpdateParams': (json) =>
      rest_schema.SegmentGroupUpdateParams.fromJson(json).toJson(),
  'SegmentMode': (json) => rest_schema.SegmentMode.fromJson(json),
  'SegmentSplitParams': (json) =>
      rest_schema.SegmentSplitParams.fromJson(json).toJson(),
  'SegmentUpdateParams': (json) =>
      rest_schema.SegmentUpdateParams.fromJson(json).toJson(),
  'Session': (json) => rest_schema.Session.fromJson(json).toJson(),
  'SessionSurface': (json) => rest_schema.SessionSurface.fromJson(json),
  'ShareLink': (json) => rest_schema.ShareLink.fromJson(json).toJson(),
  'SlopeInfo': (json) => rest_schema.SlopeInfo.fromJson(json).toJson(),
  'SpeedInfo': (json) => rest_schema.SpeedInfo.fromJson(json).toJson(),
  'StreamReconnectReason': (json) =>
      rest_schema.StreamReconnectReason.fromJson(json),
  'StudioEntitlement': (json) => rest_schema.StudioEntitlement.fromJson(json),
  'SurfaceInfo': (json) => rest_schema.SurfaceInfo.fromJson(json).toJson(),
  'SurfaceType': (json) => rest_schema.SurfaceType.fromJson(json),
  'Terrain': (json) => rest_schema.Terrain.fromJson(json).toJson(),
  'TerrainTileSize': (json) => rest_schema.TerrainTileSize.fromJson(json),
  'TerrainVariant': (json) => rest_schema.TerrainVariant.fromJson(json),
  'TerrainVariantAsStyle': (json) =>
      rest_schema.TerrainVariantAsStyle.fromJson(json).toJson(),
  'TerrainVariantAsTiles': (json) =>
      rest_schema.TerrainVariantAsTiles.fromJson(json).toJson(),
  'TerrainVariantConfig': (json) =>
      rest_schema.TerrainVariantConfig.fromJson(json).toJson(),
  'TerrainVariants': (json) =>
      rest_schema.TerrainVariants.fromJson(json).toJson(),
  'Theme': (json) => rest_schema.Theme.fromJson(json),
  'TileLayer': (json) => rest_schema.TileLayer.fromJson(json).toJson(),
  'TileLayerType': (json) => rest_schema.TileLayerType.fromJson(json),
  'TileLegend': (json) => rest_schema.TileLegend.fromJson(json).toJson(),
  'TileLegendKind': (json) => rest_schema.TileLegendKind.fromJson(json),
  'TileLegendStep': (json) =>
      rest_schema.TileLegendStep.fromJson(json).toJson(),
  'TileSource': (json) => rest_schema.TileSource.fromJson(json).toJson(),
  'TileSourceSize': (json) => rest_schema.TileSourceSize.fromJson(json),
  'TileSourceType': (json) => rest_schema.TileSourceType.fromJson(json),
  'TrailDifficultyInfo': (json) =>
      rest_schema.TrailDifficultyInfo.fromJson(json).toJson(),
  'TrailDifficultyType': (json) =>
      rest_schema.TrailDifficultyType.fromJson(json),
  'UnitLegend': (json) => rest_schema.UnitLegend.fromJson(json),
  'UnitLength': (json) => rest_schema.UnitLength.fromJson(json),
  'UnitPace': (json) => rest_schema.UnitPace.fromJson(json),
  'UnitSlope': (json) => rest_schema.UnitSlope.fromJson(json),
  'UnitTemperature': (json) => rest_schema.UnitTemperature.fromJson(json),
  'WayType': (json) => rest_schema.WayType.fromJson(json),
  'WayTypeInfo': (json) => rest_schema.WayTypeInfo.fromJson(json).toJson(),
  'WaypointAmenity': (json) => rest_schema.WaypointAmenity.fromJson(json),
  'WaypointContact': (json) =>
      rest_schema.WaypointContact.fromJson(json).toJson(),
  'WaypointCreateParams': (json) =>
      rest_schema.WaypointCreateParams.fromJson(json).toJson(),
  'WaypointIcon': (json) => rest_schema.WaypointIcon.fromJson(json),
  'WaypointLink': (json) => rest_schema.WaypointLink.fromJson(json).toJson(),
  'WaypointMedia': (json) => rest_schema.WaypointMedia.fromJson(json).toJson(),
  'WaypointMode': (json) => rest_schema.WaypointMode.fromJson(json),
  'WaypointPhoto': (json) => rest_schema.WaypointPhoto.fromJson(json).toJson(),
  'WaypointProperty': (json) =>
      rest_schema.WaypointProperty.fromJson(json).toJson(),
  'WaypointPropertyFormat': (json) =>
      rest_schema.WaypointPropertyFormat.fromJson(json),
  'WaypointTiming': (json) =>
      rest_schema.WaypointTiming.fromJson(json).toJson(),
  'WaypointUpdateParams': (json) =>
      rest_schema.WaypointUpdateParams.fromJson(json).toJson(),
  'Zone': (json) => rest_schema.Zone.fromJson(json).toJson(),
  'ZoneCreateParams': (json) =>
      rest_schema.ZoneCreateParams.fromJson(json).toJson(),
  'ZoneFeature': (json) => rest_schema.ZoneFeature.fromJson(json).toJson(),
  'ZoneLevel': (json) => rest_schema.ZoneLevel.fromJson(json),
  'ZoneMode': (json) => rest_schema.ZoneMode.fromJson(json),
  'ZoneSource': (json) => rest_schema.ZoneSource.fromJson(json).toJson(),
  'ZoneSourceKind': (json) => rest_schema.ZoneSourceKind.fromJson(json),
  'ZoneStatus': (json) => rest_schema.ZoneStatus.fromJson(json),
  'ZoneUpdateParams': (json) =>
      rest_schema.ZoneUpdateParams.fromJson(json).toJson(),
  'ResponseMetadataCreatedPartCreated': (json) =>
      rest_schema.ResponseMetadataCreatedPartCreated.fromJson(json).toJson(),
  'GetCollectionItinerariesSort': (json) =>
      rest_schema.GetCollectionItinerariesSort.fromJson(json),
  'GetCollectionZonesSort': (json) =>
      rest_schema.GetCollectionZonesSort.fromJson(json),
  'GetCollectionsSort': (json) => rest_schema.GetCollectionsSort.fromJson(json),
  'GetItinerariesSort': (json) => rest_schema.GetItinerariesSort.fromJson(json),
  'GetZonesSort': (json) => rest_schema.GetZonesSort.fromJson(json),
};

/// Reads the wire JSON of each type the Tile API answers or is sent, by its
/// name, and writes it back.
final core.Map<core.String, core.Object? Function(core.Object?)>
tileRoundTrips = {
  'CategoryOverlays': (json) =>
      tile_schema.CategoryOverlays.fromJson(json).toJson(),
  'Elevation': (json) => tile_schema.Elevation.fromJson(json).toJson(),
  'ElevationTileSize': (json) => tile_schema.ElevationTileSize.fromJson(json),
  'Layers': (json) => tile_schema.Layers.fromJson(json).toJson(),
  'LocaleMap': (json) => wire.mapOf(wire.nullableOf(wire.string))(json),
  'Locales': (json) => tile_schema.Locales.fromJson(json).toJson(),
  'Overlay': (json) => tile_schema.Overlay.fromJson(json).toJson(),
  'OverlayCapabilities': (json) =>
      tile_schema.OverlayCapabilities.fromJson(json).toJson(),
  'OverlayContentType': (json) => tile_schema.OverlayContentType.fromJson(json),
  'OverlaySupportedCapabilities': (json) =>
      tile_schema.OverlaySupportedCapabilities.fromJson(json).toJson(),
  'ReadSurface': (json) => tile_schema.ReadSurface.fromJson(json),
  'Terrain': (json) => tile_schema.Terrain.fromJson(json).toJson(),
  'TerrainSpriteIndex': (json) => wire.mapOf(wire.any)(json),
  'TerrainStyle': (json) => wire.mapOf(wire.any)(json),
  'TerrainTileSize': (json) => tile_schema.TerrainTileSize.fromJson(json),
  'TerrainVariant': (json) => tile_schema.TerrainVariant.fromJson(json),
  'TerrainVariantAsStyle': (json) =>
      tile_schema.TerrainVariantAsStyle.fromJson(json).toJson(),
  'TerrainVariantAsTiles': (json) =>
      tile_schema.TerrainVariantAsTiles.fromJson(json).toJson(),
  'TerrainVariantConfig': (json) =>
      tile_schema.TerrainVariantConfig.fromJson(json).toJson(),
  'TerrainVariants': (json) =>
      tile_schema.TerrainVariants.fromJson(json).toJson(),
  'TileJson': (json) => wire.mapOf(wire.any)(json),
  'TileLayer': (json) => tile_schema.TileLayer.fromJson(json).toJson(),
  'TileLayerType': (json) => tile_schema.TileLayerType.fromJson(json),
  'TileLegend': (json) => tile_schema.TileLegend.fromJson(json).toJson(),
  'TileLegendKind': (json) => tile_schema.TileLegendKind.fromJson(json),
  'TileLegendStep': (json) =>
      tile_schema.TileLegendStep.fromJson(json).toJson(),
  'TileSource': (json) => tile_schema.TileSource.fromJson(json).toJson(),
  'TileSourceSize': (json) => tile_schema.TileSourceSize.fromJson(json),
  'TileSourceType': (json) => tile_schema.TileSourceType.fromJson(json),
  'TileSpecification': (json) =>
      tile_schema.TileSpecification.fromJson(json).toJson(),
  'UnitLegend': (json) => tile_schema.UnitLegend.fromJson(json),
};

/// Reads the wire JSON of each Data API type, by its name, and writes it back.
final core.Map<core.String, core.Object? Function(core.Object?)>
dataRoundTrips = {
  'AnalyzeGeometryResult': (json) =>
      data_schema.AnalyzeGeometryResult.fromJson(json).toJson(),
  'CollectionCount': (json) =>
      data_schema.CollectionCount.fromJson(json).toJson(),
  'CollectionSearchResult': (json) =>
      data_schema.CollectionSearchResult.fromJson(json).toJson(),
  'CollectionsResult': (json) =>
      data_schema.CollectionsResult.fromJson(json).toJson(),
  'DirectionsResult': (json) =>
      data_schema.DirectionsResult.fromJson(json).toJson(),
  'DirectionsRoute': (json) =>
      data_schema.DirectionsRoute.fromJson(json).toJson(),
  'DirectionsStep': (json) =>
      data_schema.DirectionsStep.fromJson(json).toJson(),
  'ElevationSummary': (json) =>
      data_schema.ElevationSummary.fromJson(json).toJson(),
  'ExportItineraryResult': (json) =>
      data_schema.ExportItineraryResult.fromJson(json).toJson(),
  'GeocodeResult': (json) => data_schema.GeocodeResult.fromJson(json).toJson(),
  'GeometryAnalysis': (json) =>
      data_schema.GeometryAnalysis.fromJson(json).toJson(),
  'Isochrone': (json) => data_schema.Isochrone.fromJson(json).toJson(),
  'IsochronesResult': (json) =>
      data_schema.IsochronesResult.fromJson(json).toJson(),
  'ItinerariesResult': (json) =>
      data_schema.ItinerariesResult.fromJson(json).toJson(),
  'ItineraryResult': (json) =>
      data_schema.ItineraryResult.fromJson(json).toJson(),
  'ItinerarySearchResult': (json) =>
      data_schema.ItinerarySearchResult.fromJson(json).toJson(),
  'ItinerarySegment': (json) =>
      data_schema.ItinerarySegment.fromJson(json).toJson(),
  'ItinerarySegmentGroup': (json) =>
      data_schema.ItinerarySegmentGroup.fromJson(json).toJson(),
  'ItineraryWaypoint': (json) =>
      data_schema.ItineraryWaypoint.fromJson(json).toJson(),
  'MatrixResult': (json) => data_schema.MatrixResult.fromJson(json).toJson(),
  'MetricRange': (json) => data_schema.MetricRange.fromJson(json).toJson(),
  'OSMRef': (json) => data_schema.OSMRef.fromJson(json).toJson(),
  'OSMTag': (json) => data_schema.OSMTag.fromJson(json).toJson(),
  'POI': (json) => data_schema.POI.fromJson(json).toJson(),
  'Place': (json) => data_schema.Place.fromJson(json).toJson(),
  'PoisResult': (json) => data_schema.PoisResult.fromJson(json).toJson(),
  'ReverseGeocodeResult': (json) =>
      data_schema.ReverseGeocodeResult.fromJson(json).toJson(),
  'RoadAccessRestrictionInfo': (json) =>
      data_schema.RoadAccessRestrictionInfo.fromJson(json).toJson(),
  'RouteAdvisories': (json) =>
      data_schema.RouteAdvisories.fromJson(json).toJson(),
  'SearchResult': (json) => data_schema.SearchResult.fromJson(json).toJson(),
  'SearchTargetError': (json) =>
      data_schema.SearchTargetError.fromJson(json).toJson(),
  'SearchTargets': (json) => data_schema.SearchTargets.fromJson(json).toJson(),
  'SlopeInfo': (json) => data_schema.SlopeInfo.fromJson(json).toJson(),
  'SpeedInfo': (json) => data_schema.SpeedInfo.fromJson(json).toJson(),
  'SuggestionRoute': (json) =>
      data_schema.SuggestionRoute.fromJson(json).toJson(),
  'SuggestionsResult': (json) =>
      data_schema.SuggestionsResult.fromJson(json).toJson(),
  'SurfaceInfo': (json) => data_schema.SurfaceInfo.fromJson(json).toJson(),
  'TerrainGridResult': (json) =>
      data_schema.TerrainGridResult.fromJson(json).toJson(),
  'TerrainProfileResult': (json) =>
      data_schema.TerrainProfileResult.fromJson(json).toJson(),
  'TerrainSample': (json) => data_schema.TerrainSample.fromJson(json).toJson(),
  'TerrainSamplesResult': (json) =>
      data_schema.TerrainSamplesResult.fromJson(json).toJson(),
  'TollwayInfo': (json) => data_schema.TollwayInfo.fromJson(json).toJson(),
  'TrailDifficultyInfo': (json) =>
      data_schema.TrailDifficultyInfo.fromJson(json).toJson(),
  'Way': (json) => data_schema.Way.fromJson(json).toJson(),
  'WayTypeInfo': (json) => data_schema.WayTypeInfo.fromJson(json).toJson(),
  'WaypointContact': (json) =>
      data_schema.WaypointContact.fromJson(json).toJson(),
  'WaypointLink': (json) => data_schema.WaypointLink.fromJson(json).toJson(),
  'WaypointMedia': (json) => data_schema.WaypointMedia.fromJson(json).toJson(),
  'WaypointPhoto': (json) => data_schema.WaypointPhoto.fromJson(json).toJson(),
  'WaypointProperty': (json) =>
      data_schema.WaypointProperty.fromJson(json).toJson(),
  'WaypointTiming': (json) =>
      data_schema.WaypointTiming.fromJson(json).toJson(),
  'WaysResult': (json) => data_schema.WaysResult.fromJson(json).toJson(),
  'ZoneSearchResult': (json) =>
      data_schema.ZoneSearchResult.fromJson(json).toJson(),
  'ZonesResult': (json) => data_schema.ZonesResult.fromJson(json).toJson(),
  'AnalyzeGeometryInput': (json) =>
      data_schema.AnalyzeGeometryInput.fromJson(json).toJson(),
  'BufferedAreaInput': (json) =>
      data_schema.BufferedAreaInput.fromJson(json).toJson(),
  'DirectionsInput': (json) =>
      data_schema.DirectionsInput.fromJson(json).toJson(),
  'ExportItineraryInput': (json) =>
      data_schema.ExportItineraryInput.fromJson(json).toJson(),
  'GeocodeInput': (json) => data_schema.GeocodeInput.fromJson(json).toJson(),
  'IsochronesInput': (json) =>
      data_schema.IsochronesInput.fromJson(json).toJson(),
  'ItineraryInput': (json) =>
      data_schema.ItineraryInput.fromJson(json).toJson(),
  'MatrixInput': (json) => data_schema.MatrixInput.fromJson(json).toJson(),
  'PlaceCategoriesInput': (json) =>
      data_schema.PlaceCategoriesInput.fromJson(json).toJson(),
  'PoisInput': (json) => data_schema.PoisInput.fromJson(json).toJson(),
  'ReverseGeocodeInput': (json) =>
      data_schema.ReverseGeocodeInput.fromJson(json).toJson(),
  'SearchInput': (json) => data_schema.SearchInput.fromJson(json).toJson(),
  'SearchTargetsInput': (json) =>
      data_schema.SearchTargetsInput.fromJson(json).toJson(),
  'SuggestionSeedsInput': (json) =>
      data_schema.SuggestionSeedsInput.fromJson(json).toJson(),
  'SuggestionsInput': (json) =>
      data_schema.SuggestionsInput.fromJson(json).toJson(),
  'TerrainGridInput': (json) =>
      data_schema.TerrainGridInput.fromJson(json).toJson(),
  'TerrainProfileInput': (json) =>
      data_schema.TerrainProfileInput.fromJson(json).toJson(),
  'TerrainSamplesInput': (json) =>
      data_schema.TerrainSamplesInput.fromJson(json).toJson(),
  'ActivitySlug': (json) => data_schema.ActivitySlug.fromJson(json),
  'AspectOctant': (json) => data_schema.AspectOctant.fromJson(json),
  'AvoidanceOutcome': (json) => data_schema.AvoidanceOutcome.fromJson(json),
  'ErrorCode': (json) => data_schema.ErrorCode.fromJson(json),
  'ExportFormat': (json) => data_schema.ExportFormat.fromJson(json),
  'ExportVariant': (json) => data_schema.ExportVariant.fromJson(json),
  'GeocodeLayer': (json) => data_schema.GeocodeLayer.fromJson(json),
  'Language': (json) => data_schema.Language.fromJson(json),
  'ManeuverType': (json) => data_schema.ManeuverType.fromJson(json),
  'MatchedField': (json) => data_schema.MatchedField.fromJson(json),
  'MatrixMetric': (json) => data_schema.MatrixMetric.fromJson(json),
  'OSMType': (json) => data_schema.OSMType.fromJson(json),
  'POICategory': (json) => data_schema.POICategory.fromJson(json),
  'PkeyScope': (json) => data_schema.PkeyScope.fromJson(json),
  'PlaceCategory': (json) => data_schema.PlaceCategory.fromJson(json),
  'RangeType': (json) => data_schema.RangeType.fromJson(json),
  'RoadAccessRestrictionType': (json) =>
      data_schema.RoadAccessRestrictionType.fromJson(json),
  'RouteHazard': (json) => data_schema.RouteHazard.fromJson(json),
  'SearchTarget': (json) => data_schema.SearchTarget.fromJson(json),
  'SteepnessBand': (json) => data_schema.SteepnessBand.fromJson(json),
  'SurfaceType': (json) => data_schema.SurfaceType.fromJson(json),
  'TollwayType': (json) => data_schema.TollwayType.fromJson(json),
  'TrailDifficultyType': (json) =>
      data_schema.TrailDifficultyType.fromJson(json),
  'WayType': (json) => data_schema.WayType.fromJson(json),
  'WaypointAmenity': (json) => data_schema.WaypointAmenity.fromJson(json),
  'WaypointPropertyFormat': (json) =>
      data_schema.WaypointPropertyFormat.fromJson(json),
  'ZoneLevel': (json) => data_schema.ZoneLevel.fromJson(json),
  'ZoneMode': (json) => data_schema.ZoneMode.fromJson(json),
};
