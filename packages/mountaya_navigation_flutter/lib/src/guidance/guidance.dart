/// The `guidance` topic, which publishes nothing: the engine that says each prompt of a followed
/// route once, the device engine's own, as both native SDKs keep theirs beside their device
/// engine.
///
/// The plan it says and the rule that says which prompt is due are Geo's, `guidancePlanOf` and
/// `duePrompt`, since a rule a Swift or Kotlin port needs lives in `mountaya_geo`;
/// `DeviceNavigationEngine` is what an app takes.
library;
