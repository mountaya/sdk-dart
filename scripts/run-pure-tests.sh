#!/usr/bin/env bash
# USAGE-START
# Runs the pure packages the way a Dart backend takes them: the outside-in consumer under
# consumer/pure resolves mountaya_client, mountaya_geo and the admin unit, mountaya_admin, by
# path, then is analysed and tested, and so is Trail's session server under
# examples/trail_session, a backend that mints sessions with the admin unit,
# all with the Dart SDK the pinned Flutter SDK carries, called directly, with FLUTTER_ROOT unset
# and no Flutter SDK on the PATH (SPEC.md sections 2 and 7).
#
#   bash scripts/run-pure-tests.sh
#
# A pure package that needs Flutter to resolve fails here, where the workspace, which holds the
# Flutter packages too, cannot show it. The lock this writes, consumer/pure/pubspec.lock, is the
# one `mise run lint:resolution` reads. One compiler compiles both halves of the gate, since the
# Dart SDK called here is the one inside the pinned Flutter SDK.
# USAGE-END
set -euo pipefail

# shellcheck source=lib/common.sh
. "$(dirname "$0")/lib/common.sh"
answer_help "$@"
require_cmd mise "mise: sh .agents/setup installs it"

root="$(cd "$(dirname "$0")/.." && pwd -P)"
flutter_root="$(cd "$root" && mise where flutter 2>/dev/null || true)"
[ -n "$flutter_root" ] && [ -d "$flutter_root" ] || die "mise has no Flutter SDK installed for this repository." "mise install"
dart="$flutter_root/bin/cache/dart-sdk/bin/dart"
if [ ! -x "$dart" ]; then
  # The Flutter SDK unpacks its Dart SDK on its first run.
  require_pinned flutter
  flutter --version >/dev/null
fi
[ -x "$dart" ] || die "The Flutter SDK at $flutter_root carries no Dart SDK at bin/cache/dart-sdk." "mise install --force flutter"

# The PATH without the Flutter SDK, so nothing below can reach `flutter` or its `dart` wrapper,
# which would set FLUTTER_ROOT again.
pure_path=""
IFS=: read -r -a entries <<<"$PATH"
for entry in "${entries[@]}"; do
  case "$entry" in
    "$flutter_root"/* | "$flutter_root" | *"/mise/shims"*) ;;
    *) pure_path="${pure_path:+$pure_path:}$entry" ;;
  esac
done

cd "$root/consumer/pure"
info "Resolving consumer/pure with $("$dart" --version 2>&1 | head -n 1), no Flutter SDK in reach"
env -u FLUTTER_ROOT PATH="$pure_path" "$dart" pub get
info "Analysing consumer/pure"
env -u FLUTTER_ROOT PATH="$pure_path" "$dart" analyze --fatal-infos
info "Testing consumer/pure on the VM"
env -u FLUTTER_ROOT PATH="$pure_path" "$dart" test
env -u FLUTTER_ROOT PATH="$pure_path" "$dart" run bin/pure.dart

cd "$root/examples/trail_session"
info "Resolving, analysing and testing Trail's session server, examples/trail_session"
env -u FLUTTER_ROOT PATH="$pure_path" "$dart" pub get
env -u FLUTTER_ROOT PATH="$pure_path" "$dart" analyze --fatal-infos
env -u FLUTTER_ROOT PATH="$pure_path" "$dart" test
ok "The pure packages and Trail's session server resolve, analyse and run with the Dart SDK alone"
