#!/usr/bin/env bash
# USAGE-START
# Runs the outside-in consumers at the floors the packages' pubspecs admit, so a floor is a claim
# the gate checks rather than a number someone typed (SPEC.md section 10).
#
#   bash scripts/run-floor-tests.sh flutter@<dart floor's Flutter> flutter@<Flutter floor>
#
# The first Flutter SDK is the oldest whose Dart is the pure packages' Dart floor: consumer/pure
# is resolved, analysed and tested with the Dart SDK it carries, called directly, with
# FLUTTER_ROOT unset. The second is the oldest Flutter the Flutter packages' constraint admits:
# consumer/flutter_app is resolved, analysed and tested on the host with it. The workspace itself
# asks for a newer Dart than either floor, so each floor resolves a consumer instead, which
# compiles every library of the packages it takes. mise installs each SDK on first use, about 4 GB
# each; `mise run clean` keeps them while mise.toml names them here.
# USAGE-END
set -euo pipefail

# shellcheck source=lib/common.sh
. "$(dirname "$0")/lib/common.sh"
answer_help "$@"
require_cmd mise "mise: sh .agents/setup installs it"

dart_floor="${1:-}"
flutter_floor="${2:-}"
case "$dart_floor" in flutter@*) ;; *) die "The first argument is the Dart floor's Flutter, as flutter@<version>." "bash scripts/run-floor-tests.sh --help" ;; esac
case "$flutter_floor" in flutter@*) ;; *) die "The second argument is the Flutter floor, as flutter@<version>." "bash scripts/run-floor-tests.sh --help" ;; esac

root="$(cd "$(dirname "$0")/.." && pwd -P)"
cd "$root"

# Each consumer is resolved apart from the pinned toolchain's lock, so the floor's resolution never
# replaces the one the gate uses: the consumer's lock is set aside and put back.
restore=()
cleanup() {
  local entry
  for entry in "${restore[@]+"${restore[@]}"}"; do
    if [ -f "$entry.floor-saved" ]; then mv "$entry.floor-saved" "$entry"; else rm -f "$entry"; fi
  done
}
trap cleanup EXIT
set_aside() {
  [ -f "$1" ] && mv "$1" "$1.floor-saved"
  restore+=("$1")
}

info "Installing $dart_floor and $flutter_floor where mise has not yet"
mise install "$dart_floor" "$flutter_floor"

floor_root="$(mise where "$dart_floor")"
floor_dart="$floor_root/bin/cache/dart-sdk/bin/dart"
if [ ! -x "$floor_dart" ]; then
  # The Flutter SDK unpacks its Dart SDK on its first run.
  mise exec "$dart_floor" -- flutter --version >/dev/null
fi
[ -x "$floor_dart" ] || die "$dart_floor carries no Dart SDK at bin/cache/dart-sdk." "mise install --force $dart_floor"
info "The pure packages at $("$floor_dart" --version 2>&1 | head -n 1)"
set_aside consumer/pure/pubspec.lock
(
  cd consumer/pure
  env -u FLUTTER_ROOT "$floor_dart" pub get
  env -u FLUTTER_ROOT "$floor_dart" analyze --fatal-infos
  env -u FLUTTER_ROOT "$floor_dart" test
)
ok "The pure packages resolve, analyse and pass at their Dart floor"

info "The Flutter packages at $flutter_floor"
set_aside consumer/flutter_app/pubspec.lock
(
  cd consumer/flutter_app
  mise exec "$flutter_floor" -- flutter pub get
  mise exec "$flutter_floor" -- flutter analyze --fatal-infos
  mise exec "$flutter_floor" -- flutter test
)
ok "The Flutter packages resolve, analyse and pass at their Flutter floor"
