// GENERATED FILE. DO NOT EDIT.
//
// Printed by `dart run tool/generate.dart` from `sdk/model.json` of
// mountaya/schemas, contract v0.10.0, model digest
// 4a5cea2609a33c4733e809e1cef3bc6ad90461551fbd4841d58989109c2890c2.
// Every name is the contract's, verbatim, its casing included, but an
// enum member's, which is its words in lowerCamelCase (SPEC.md section 3):
// a wrong shape is a defect in the contract's description, fixed there and
// printed again.

// ignore_for_file: non_constant_identifier_names, unintended_html_in_doc_comment

/// Every type the Map Studio API sends or receives, named as the contract names
/// it.
///
/// Import it under a prefix, `import 'package:mountaya_client/rest_schema.dart'
/// as rest_schema;`, and name a type `rest_schema.<Type>`: many names exist on
/// more than one surface, not always with one shape, and some would shadow a
/// name `dart:core` publishes in every file that imported them bare.
library;

export 'src/generated/rest/activity.dart' show Activity;
export 'src/generated/rest/activity_capabilities.dart'
    show ActivityCapabilities;
export 'src/generated/rest/activity_slug.dart' show ActivitySlug;
export 'src/generated/rest/agent_awaiting_input_event.dart'
    show AgentAwaitingInputEvent;
export 'src/generated/rest/agent_budget_dimension.dart'
    show AgentBudgetDimension;
export 'src/generated/rest/agent_budget_exhausted_event.dart'
    show AgentBudgetExhaustedEvent;
export 'src/generated/rest/agent_checks_unmet_event.dart'
    show AgentChecksUnmetEvent;
export 'src/generated/rest/agent_client_tool_manifest.dart'
    show AgentClientToolManifest;
export 'src/generated/rest/agent_close_input.dart' show AgentCloseInput;
export 'src/generated/rest/agent_confirm_input.dart' show AgentConfirmInput;
export 'src/generated/rest/agent_confirm_required_event.dart'
    show AgentConfirmRequiredEvent;
export 'src/generated/rest/agent_done_event.dart' show AgentDoneEvent;
export 'src/generated/rest/agent_error_code.dart' show AgentErrorCode;
export 'src/generated/rest/agent_error_event.dart' show AgentErrorEvent;
export 'src/generated/rest/agent_manifest_update_input.dart'
    show AgentManifestUpdateInput;
export 'src/generated/rest/agent_message_delta_event.dart'
    show AgentMessageDeltaEvent;
export 'src/generated/rest/agent_message_event.dart' show AgentMessageEvent;
export 'src/generated/rest/agent_reconnect_event.dart' show AgentReconnectEvent;
export 'src/generated/rest/agent_run.dart' show AgentRun;
export 'src/generated/rest/agent_run_create_params.dart'
    show AgentRunCreateParams;
export 'src/generated/rest/agent_run_event.dart' show AgentRunEvent;
export 'src/generated/rest/agent_run_event_type.dart' show AgentRunEventType;
export 'src/generated/rest/agent_run_feedback_params.dart'
    show AgentRunFeedbackParams;
export 'src/generated/rest/agent_run_feedback_rating.dart'
    show AgentRunFeedbackRating;
export 'src/generated/rest/agent_run_input_params.dart'
    show AgentRunInputParams;
export 'src/generated/rest/agent_run_input_type.dart' show AgentRunInputType;
export 'src/generated/rest/agent_run_profile.dart' show AgentRunProfile;
export 'src/generated/rest/agent_run_reason.dart' show AgentRunReason;
export 'src/generated/rest/agent_tool_abandoned_event.dart'
    show AgentToolAbandonedEvent;
export 'src/generated/rest/agent_tool_abandoned_reason.dart'
    show AgentToolAbandonedReason;
export 'src/generated/rest/agent_tool_call_event.dart' show AgentToolCallEvent;
export 'src/generated/rest/agent_tool_call_target.dart'
    show AgentToolCallTarget;
export 'src/generated/rest/agent_tool_error_code.dart' show AgentToolErrorCode;
export 'src/generated/rest/agent_tool_result_event.dart'
    show AgentToolResultEvent;
export 'src/generated/rest/agent_tool_result_input.dart'
    show AgentToolResultInput;
export 'src/generated/rest/agent_user_message_input.dart'
    show AgentUserMessageInput;
export 'src/generated/rest/boundaries.dart' show Boundaries;
export 'src/generated/rest/category_activities.dart' show CategoryActivities;
export 'src/generated/rest/category_overlays.dart' show CategoryOverlays;
export 'src/generated/rest/collab_change_action.dart' show CollabChangeAction;
export 'src/generated/rest/collab_change_kind.dart' show CollabChangeKind;
export 'src/generated/rest/collab_collection_changed_event.dart'
    show CollabCollectionChangedEvent;
export 'src/generated/rest/collab_cursor_event.dart' show CollabCursorEvent;
export 'src/generated/rest/collab_cursor_signal.dart' show CollabCursorSignal;
export 'src/generated/rest/collab_draft_clear_event.dart'
    show CollabDraftClearEvent;
export 'src/generated/rest/collab_draft_clear_signal.dart'
    show CollabDraftClearSignal;
export 'src/generated/rest/collab_draft_update_event.dart'
    show CollabDraftUpdateEvent;
export 'src/generated/rest/collab_draft_update_signal.dart'
    show CollabDraftUpdateSignal;
export 'src/generated/rest/collab_entity.dart' show CollabEntity;
export 'src/generated/rest/collab_entity_kind.dart' show CollabEntityKind;
export 'src/generated/rest/collab_itinerary_changed_event.dart'
    show CollabItineraryChangedEvent;
export 'src/generated/rest/collab_lock.dart' show CollabLock;
export 'src/generated/rest/collab_lock_acquire_signal.dart'
    show CollabLockAcquireSignal;
export 'src/generated/rest/collab_lock_acquired_event.dart'
    show CollabLockAcquiredEvent;
export 'src/generated/rest/collab_lock_release_signal.dart'
    show CollabLockReleaseSignal;
export 'src/generated/rest/collab_lock_released_event.dart'
    show CollabLockReleasedEvent;
export 'src/generated/rest/collab_lock_snapshot_event.dart'
    show CollabLockSnapshotEvent;
export 'src/generated/rest/collab_member.dart' show CollabMember;
export 'src/generated/rest/collab_position.dart' show CollabPosition;
export 'src/generated/rest/collab_presence_join_event.dart'
    show CollabPresenceJoinEvent;
export 'src/generated/rest/collab_presence_leave_event.dart'
    show CollabPresenceLeaveEvent;
export 'src/generated/rest/collab_presence_snapshot_event.dart'
    show CollabPresenceSnapshotEvent;
export 'src/generated/rest/collab_reconnect_event.dart'
    show CollabReconnectEvent;
export 'src/generated/rest/collab_segment_changed_event.dart'
    show CollabSegmentChangedEvent;
export 'src/generated/rest/collab_selection_event.dart'
    show CollabSelectionEvent;
export 'src/generated/rest/collab_selection_kind.dart' show CollabSelectionKind;
export 'src/generated/rest/collab_selection_ref.dart' show CollabSelectionRef;
export 'src/generated/rest/collab_selection_signal.dart'
    show CollabSelectionSignal;
export 'src/generated/rest/collab_signal_params.dart' show CollabSignalParams;
export 'src/generated/rest/collab_signal_type.dart' show CollabSignalType;
export 'src/generated/rest/collab_stream_event.dart' show CollabStreamEvent;
export 'src/generated/rest/collab_stream_event_type.dart'
    show CollabStreamEventType;
export 'src/generated/rest/collab_waypoint_changed_event.dart'
    show CollabWaypointChangedEvent;
export 'src/generated/rest/collab_zone_changed_event.dart'
    show CollabZoneChangedEvent;
export 'src/generated/rest/collection.dart' show Collection;
export 'src/generated/rest/collection_count.dart' show CollectionCount;
export 'src/generated/rest/collection_create_params.dart'
    show CollectionCreateParams;
export 'src/generated/rest/collection_itineraries_add_params.dart'
    show CollectionItinerariesAddParams;
export 'src/generated/rest/collection_itinerary_update_params.dart'
    show CollectionItineraryUpdateParams;
export 'src/generated/rest/collection_update_params.dart'
    show CollectionUpdateParams;
export 'src/generated/rest/collection_zones_add_params.dart'
    show CollectionZonesAddParams;
export 'src/generated/rest/conflict_metadata.dart' show ConflictMetadata;
export 'src/generated/rest/elevation.dart' show Elevation;
export 'src/generated/rest/elevation_tile_size.dart' show ElevationTileSize;
export 'src/generated/rest/embedded_studio_default_props.dart'
    show EmbeddedStudioDefaultProps;
export 'src/generated/rest/embedded_studio_safety_rules.dart'
    show EmbeddedStudioSafetyRules;
export 'src/generated/rest/embedded_studio_theme.dart' show EmbeddedStudioTheme;
export 'src/generated/rest/embedded_studio_theme_colors.dart'
    show EmbeddedStudioThemeColors;
export 'src/generated/rest/export_format.dart' show ExportFormat;
export 'src/generated/rest/export_variant.dart' show ExportVariant;
export 'src/generated/rest/get_collection_itineraries_query.dart'
    show GetCollectionItinerariesQuery;
export 'src/generated/rest/get_collection_itineraries_sort.dart'
    show GetCollectionItinerariesSort;
export 'src/generated/rest/get_collection_zones_query.dart'
    show GetCollectionZonesQuery;
export 'src/generated/rest/get_collection_zones_sort.dart'
    show GetCollectionZonesSort;
export 'src/generated/rest/get_collections_query.dart' show GetCollectionsQuery;
export 'src/generated/rest/get_collections_sort.dart' show GetCollectionsSort;
export 'src/generated/rest/get_itineraries_query.dart' show GetItinerariesQuery;
export 'src/generated/rest/get_itineraries_sort.dart' show GetItinerariesSort;
export 'src/generated/rest/get_itinerary_export_query.dart'
    show GetItineraryExportQuery;
export 'src/generated/rest/get_itinerary_pace_query.dart'
    show GetItineraryPaceQuery;
export 'src/generated/rest/get_itinerary_query.dart' show GetItineraryQuery;
export 'src/generated/rest/get_layers_query.dart' show GetLayersQuery;
export 'src/generated/rest/get_zone_query.dart' show GetZoneQuery;
export 'src/generated/rest/get_zones_query.dart' show GetZonesQuery;
export 'src/generated/rest/get_zones_sort.dart' show GetZonesSort;
export 'src/generated/rest/idempotent_replayed.dart' show IdempotentReplayed;
export 'src/generated/rest/import_granularity.dart' show ImportGranularity;
export 'src/generated/rest/import_provider.dart' show ImportProvider;
export 'src/generated/rest/import_recommendation_reason.dart'
    show ImportRecommendationReason;
export 'src/generated/rest/import_warning.dart' show ImportWarning;
export 'src/generated/rest/itinerary.dart' show Itinerary;
export 'src/generated/rest/itinerary_count.dart' show ItineraryCount;
export 'src/generated/rest/itinerary_create_params.dart'
    show ItineraryCreateParams;
export 'src/generated/rest/itinerary_directions_step.dart'
    show ItineraryDirectionsStep;
export 'src/generated/rest/itinerary_duplicate_params.dart'
    show ItineraryDuplicateParams;
export 'src/generated/rest/itinerary_import_confirm_params.dart'
    show ItineraryImportConfirmParams;
export 'src/generated/rest/itinerary_import_confirm_segment.dart'
    show ItineraryImportConfirmSegment;
export 'src/generated/rest/itinerary_import_confirm_waypoint.dart'
    show ItineraryImportConfirmWaypoint;
export 'src/generated/rest/itinerary_import_preview.dart'
    show ItineraryImportPreview;
export 'src/generated/rest/itinerary_pace.dart' show ItineraryPace;
export 'src/generated/rest/itinerary_pace_segment.dart'
    show ItineraryPaceSegment;
export 'src/generated/rest/itinerary_segment.dart' show ItinerarySegment;
export 'src/generated/rest/itinerary_segment_group.dart'
    show ItinerarySegmentGroup;
export 'src/generated/rest/itinerary_status.dart' show ItineraryStatus;
export 'src/generated/rest/itinerary_update_params.dart'
    show ItineraryUpdateParams;
export 'src/generated/rest/itinerary_waypoint.dart' show ItineraryWaypoint;
export 'src/generated/rest/itinerary_with_details.dart'
    show ItineraryWithDetails;
export 'src/generated/rest/language.dart' show Language;
export 'src/generated/rest/layers.dart' show Layers;
export 'src/generated/rest/limit_key.dart' show LimitKey;
export 'src/generated/rest/list_metadata.dart' show ListMetadata;
export 'src/generated/rest/locale_map.dart' show LocaleMap;
export 'src/generated/rest/locales.dart' show Locales;
export 'src/generated/rest/maneuver_type.dart' show ManeuverType;
export 'src/generated/rest/organization.dart' show Organization;
export 'src/generated/rest/organization_lookup_params.dart'
    show OrganizationLookupParams;
export 'src/generated/rest/organization_role.dart' show OrganizationRole;
export 'src/generated/rest/organization_settings.dart'
    show OrganizationSettings;
export 'src/generated/rest/overlay.dart' show Overlay;
export 'src/generated/rest/overlay_capabilities.dart' show OverlayCapabilities;
export 'src/generated/rest/overlay_content_type.dart' show OverlayContentType;
export 'src/generated/rest/overlay_supported_capabilities.dart'
    show OverlaySupportedCapabilities;
export 'src/generated/rest/pagination_metadata.dart' show PaginationMetadata;
export 'src/generated/rest/post_itinerary_duplicate_query.dart'
    show PostItineraryDuplicateQuery;
export 'src/generated/rest/post_itinerary_preview_multipart_body.dart'
    show PostItineraryPreviewMultipartBody;
export 'src/generated/rest/proposed_candidate.dart' show ProposedCandidate;
export 'src/generated/rest/proposed_segment.dart' show ProposedSegment;
export 'src/generated/rest/proposed_waypoint.dart' show ProposedWaypoint;
export 'src/generated/rest/range_type.dart' show RangeType;
export 'src/generated/rest/read_surface.dart' show ReadSurface;
export 'src/generated/rest/relation_to_user.dart' show RelationToUser;
export 'src/generated/rest/response_metadata_created_part.dart'
    show ResponseMetadataCreatedPart;
export 'src/generated/rest/response_metadata_created_part_created.dart'
    show ResponseMetadataCreatedPartCreated;
export 'src/generated/rest/response_metadata_idempotent_answer.dart'
    show ResponseMetadataIdempotentAnswer;
export 'src/generated/rest/response_metadata_limit_reached.dart'
    show ResponseMetadataLimitReached;
export 'src/generated/rest/response_metadata_lock_conflict.dart'
    show ResponseMetadataLockConflict;
export 'src/generated/rest/response_metadata_patch_collection.dart'
    show ResponseMetadataPatchCollection;
export 'src/generated/rest/response_metadata_patch_itinerary.dart'
    show ResponseMetadataPatchItinerary;
export 'src/generated/rest/response_metadata_patch_zone.dart'
    show ResponseMetadataPatchZone;
export 'src/generated/rest/response_metadata_post_collection.dart'
    show ResponseMetadataPostCollection;
export 'src/generated/rest/response_metadata_post_itinerary.dart'
    show ResponseMetadataPostItinerary;
export 'src/generated/rest/response_metadata_post_zone.dart'
    show ResponseMetadataPostZone;
export 'src/generated/rest/road_access_info.dart' show RoadAccessInfo;
export 'src/generated/rest/road_access_restriction_type.dart'
    show RoadAccessRestrictionType;
export 'src/generated/rest/segment_convert_params.dart'
    show SegmentConvertParams;
export 'src/generated/rest/segment_create_params.dart' show SegmentCreateParams;
export 'src/generated/rest/segment_group_create_params.dart'
    show SegmentGroupCreateParams;
export 'src/generated/rest/segment_group_update_params.dart'
    show SegmentGroupUpdateParams;
export 'src/generated/rest/segment_mode.dart' show SegmentMode;
export 'src/generated/rest/segment_split_params.dart' show SegmentSplitParams;
export 'src/generated/rest/segment_update_params.dart' show SegmentUpdateParams;
export 'src/generated/rest/session.dart' show Session;
export 'src/generated/rest/session_surface.dart' show SessionSurface;
export 'src/generated/rest/share_link.dart' show ShareLink;
export 'src/generated/rest/slope_info.dart' show SlopeInfo;
export 'src/generated/rest/speed_info.dart' show SpeedInfo;
export 'src/generated/rest/stream_reconnect_reason.dart'
    show StreamReconnectReason;
export 'src/generated/rest/studio_entitlement.dart' show StudioEntitlement;
export 'src/generated/rest/surface_info.dart' show SurfaceInfo;
export 'src/generated/rest/surface_type.dart' show SurfaceType;
export 'src/generated/rest/terrain.dart' show Terrain;
export 'src/generated/rest/terrain_tile_size.dart' show TerrainTileSize;
export 'src/generated/rest/terrain_variant.dart' show TerrainVariant;
export 'src/generated/rest/terrain_variant_as_style.dart'
    show TerrainVariantAsStyle;
export 'src/generated/rest/terrain_variant_as_tiles.dart'
    show TerrainVariantAsTiles;
export 'src/generated/rest/terrain_variant_config.dart'
    show TerrainVariantConfig;
export 'src/generated/rest/terrain_variants.dart' show TerrainVariants;
export 'src/generated/rest/theme.dart' show Theme;
export 'src/generated/rest/tile_layer.dart' show TileLayer;
export 'src/generated/rest/tile_layer_type.dart' show TileLayerType;
export 'src/generated/rest/tile_legend.dart' show TileLegend;
export 'src/generated/rest/tile_legend_kind.dart' show TileLegendKind;
export 'src/generated/rest/tile_legend_step.dart' show TileLegendStep;
export 'src/generated/rest/tile_source.dart' show TileSource;
export 'src/generated/rest/tile_source_size.dart' show TileSourceSize;
export 'src/generated/rest/tile_source_type.dart' show TileSourceType;
export 'src/generated/rest/trail_difficulty_info.dart' show TrailDifficultyInfo;
export 'src/generated/rest/trail_difficulty_type.dart' show TrailDifficultyType;
export 'src/generated/rest/unit_legend.dart' show UnitLegend;
export 'src/generated/rest/unit_length.dart' show UnitLength;
export 'src/generated/rest/unit_pace.dart' show UnitPace;
export 'src/generated/rest/unit_slope.dart' show UnitSlope;
export 'src/generated/rest/unit_temperature.dart' show UnitTemperature;
export 'src/generated/rest/unknown_agent_run_event.dart'
    show UnknownAgentRunEvent;
export 'src/generated/rest/unknown_agent_run_input_params.dart'
    show UnknownAgentRunInputParams;
export 'src/generated/rest/unknown_collab_signal_params.dart'
    show UnknownCollabSignalParams;
export 'src/generated/rest/unknown_collab_stream_event.dart'
    show UnknownCollabStreamEvent;
export 'src/generated/rest/way_type.dart' show WayType;
export 'src/generated/rest/way_type_info.dart' show WayTypeInfo;
export 'src/generated/rest/waypoint_amenity.dart' show WaypointAmenity;
export 'src/generated/rest/waypoint_contact.dart' show WaypointContact;
export 'src/generated/rest/waypoint_create_params.dart'
    show WaypointCreateParams;
export 'src/generated/rest/waypoint_icon.dart' show WaypointIcon;
export 'src/generated/rest/waypoint_link.dart' show WaypointLink;
export 'src/generated/rest/waypoint_media.dart' show WaypointMedia;
export 'src/generated/rest/waypoint_mode.dart' show WaypointMode;
export 'src/generated/rest/waypoint_photo.dart' show WaypointPhoto;
export 'src/generated/rest/waypoint_property.dart' show WaypointProperty;
export 'src/generated/rest/waypoint_property_format.dart'
    show WaypointPropertyFormat;
export 'src/generated/rest/waypoint_timing.dart' show WaypointTiming;
export 'src/generated/rest/waypoint_update_params.dart'
    show WaypointUpdateParams;
export 'src/generated/rest/zone.dart' show Zone;
export 'src/generated/rest/zone_create_params.dart' show ZoneCreateParams;
export 'src/generated/rest/zone_feature.dart' show ZoneFeature;
export 'src/generated/rest/zone_level.dart' show ZoneLevel;
export 'src/generated/rest/zone_mode.dart' show ZoneMode;
export 'src/generated/rest/zone_source.dart' show ZoneSource;
export 'src/generated/rest/zone_source_kind.dart' show ZoneSourceKind;
export 'src/generated/rest/zone_status.dart' show ZoneStatus;
export 'src/generated/rest/zone_update_params.dart' show ZoneUpdateParams;
