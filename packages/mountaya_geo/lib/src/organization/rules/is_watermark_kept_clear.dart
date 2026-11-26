import '../contracts/organization_read.dart';

/// Whether nothing of a map's own may lay over the watermark's frame, as the
/// read of its organization stands, [read], and whether an organization it
/// answered holds white label, [whiteLabel].
///
/// The frame is held from the moment the map is drawn, while the read is
/// waiting too, so a control stack, a panel or a readout kept clear of it
/// does not move as the mark lands, and is released only once the read
/// answers that the organization holds white label, which draws no mark. A
/// read that failed, that waited one attempt's time budget, or that a client
/// holding no publishable key never makes, holds it, since each draws the
/// mark.
///
/// It is the rule the SDK's own views keep clear by, and the one an app's own
/// view over the map's top-left corner follows to keep clear of the frame
/// exactly when they do, handed `MapState.organizationRead` and the
/// `white_label` of `MapState.organization`; `sdk-swift` and `sdk-kotlin`
/// publish the same predicate under the same name.
bool isWatermarkKeptClear(OrganizationRead read, {required bool whiteLabel}) =>
    read != OrganizationRead.answered || !whiteLabel;
