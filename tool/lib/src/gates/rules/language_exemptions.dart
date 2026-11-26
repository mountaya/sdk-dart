/// The names the language gate lets through, keyed by the file, relative to the repository's root,
/// and then by the name, valued by the sentence that makes it true (SPEC.md section 7).
///
/// Each covers that name in that file alone, so the next file to write it is refused.
const Map<String, Map<String, String>> languageExemptions = {
  'packages/mountaya_navigation_flutter/lib/src/seams/engines/report_dropped_failure.dart':
      {
        'debugPrint':
            'A failure a location source or a voice drops, since the app gave it no `onError`, is '
            'written once to the console in a debug build alone, under `kDebugMode`, as sdk-swift '
            'prints it under `#if DEBUG` and sdk-kotlin logs it where the app is debuggable '
            '(SPEC.md section 8): a profile or release build writes nothing.',
      },
  'packages/mountaya_navigation_flutter/test/seams/engines/report_dropped_failure_test.dart':
      {
        'debugPrint':
            'The test of that report reads what it writes through `debugPrint`, Flutter\'s own seam '
            'for the console, set around each case and put back however it ends.',
      },
};
