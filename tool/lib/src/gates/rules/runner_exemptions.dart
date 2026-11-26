/// The conformance runners of an `api: true` capability that import their package's `lib/src/`,
/// each keyed by the runner, relative to the repository's root, and valued by the sentence that
/// makes the import true.
///
/// An `api: true` runner reaches its capability through the public libraries alone, which
/// proves a consumer can (SPEC.md section 9); the gate refuses any other such import and an
/// exemption that matches none.
const Map<String, String> runnerImportExemptions = {
  'packages/mountaya_elements_flutter/test/conformance/map/style_test.dart':
      'The credits\' sheet reads each credit through creditText and creditLink (SPEC.md section 8, '
      'Credits), rules the renderer holds and no library publishes, as both native SDKs keep '
      'them in their renderer\'s rules; the runner reaches MapEngine.credits through the public '
      'libraries alone and imports these two to hold the sheet\'s reading to every credit the '
      'capability\'s cases credit.',
};
