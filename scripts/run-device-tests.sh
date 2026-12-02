#!/usr/bin/env bash
# USAGE-START
# Runs the tests that need a device (SPEC.md section 9), on every booted iOS simulator and Android
# emulator, or on the one MOUNTAYA_DEVICE names: first the outside-in Flutter app's integration
# tests, which load the plugins' native sides and the live map, then Trail's journey, the one the
# contract's sdk/trail.yaml describes, on examples/trail.
#
#   bash scripts/run-device-tests.sh
#   MOUNTAYA_DEVICE=<id> bash scripts/run-device-tests.sh   # that device alone, as `flutter devices` names it
#
# It refuses where neither is booted, and where MOUNTAYA_DEVICE names none that is. A simulator or
# an emulator someone else is using is left alone by naming yours. `mise run android:emulator`
# creates the emulator, booted with `emulator -avd mountaya-api37`; `open -a Simulator` boots a
# simulator on macOS.
# USAGE-END
set -euo pipefail

# shellcheck source=lib/common.sh
. "$(dirname "$0")/lib/common.sh"
answer_help "$@"
require_pinned flutter

root="$(cd "$(dirname "$0")/.." && pwd -P)"
# The suites, in the order they run: the plugins' and the map's, then Trail's journey.
suites="consumer/flutter_app examples/trail"
for suite in $suites; do
  [ -d "$root/$suite/integration_test" ] || die "$suite has no integration_test/, so there is nothing to run on a device there."
done

cd "$root/consumer/flutter_app"
flutter pub get >/dev/null
devices="$(flutter devices --machine 2>/dev/null | tr -d '\n' | tr '{' '\n' |
  sed -En 's/.*"id": *"([^"]*)".*"targetPlatform": *"(ios|android-[a-z0-9]*)".*"emulator": *true.*/\1 \2/p')"
[ -n "$devices" ] || die "No iOS simulator and no Android emulator is booted, and the device tests run on one of each." \
  "emulator -avd mountaya-api37 -gpu host   # mise run android:emulator creates it" \
  "open -a Simulator                         # on macOS"
if [ -n "${MOUNTAYA_DEVICE:-}" ]; then
  devices="$(printf '%s\n' "$devices" | awk -v id="$MOUNTAYA_DEVICE" '$1 == id')"
  [ -n "$devices" ] || die "MOUNTAYA_DEVICE names ${MOUNTAYA_DEVICE}, and no booted simulator or emulator has that id." \
    "flutter devices   # the ids of the booted ones"
fi

failed=""
while read -r id platform; do
  [ -n "$id" ] || continue
  for suite in $suites; do
    info "${suite}'s integration tests on $platform ($id)"
    if ! (cd "$root/$suite" && flutter pub get >/dev/null && flutter test integration_test -d "$id"); then
      failed="${failed:+$failed, }$suite on $platform ($id)"
    fi
  done
done <<<"$devices"

[ -z "$failed" ] || die "The device tests failed: $failed."
ok "The device tests passed on every simulator and emulator they ran on"
