#!/usr/bin/env bash
# Stops the gate before it starts where the disk it builds on lacks room for it. A build that runs
# the disk out of space fails part-way, can leave a file it was writing cut short, and stops every
# other program on the machine that writes.
#
#   bash scripts/check-disk.sh
#
# A first gate fills Gradle's caches with the Android Gradle plugin and the Gradle distribution the
# consumer app's wrapper names (4.2 GB measured when the scaffold landed), unpacks the NDK and the
# platform into the shared Android SDK (3.0 GB), builds the consumer app for Android (2.1 GB of
# build/ and .gradle/) and, on macOS, for iOS (1.3 GB of build/ios/ and DerivedData), builds
# Trail in release for the size gate, for Android and on macOS for iOS (about as much again: 1.3 GB
# of examples/trail/build/ for one iOS build), and writes every member's and example's
# .dart_tool/: about 15 GB, so it asks for 25 GB free where consumer/flutter_app/build/ or
# examples/trail/build/ does not exist yet. A later gate rewrites what it built in place and asks
# for 15 GB. The disk is the one the repository's root is on; MOUNTAYA_MIN_FREE_GB, when set, asks
# for that many instead, and under CI the runner is sized for the gate, so the check passes saying
# so (check_disk, in lib/upkeep.sh). Short of room, it names what frees some, and the caches outside
# the repository a release fills again by itself, each with what deleting it costs: pub's, which
# `mise run version` and every `flutter pub get` fetch again from pub.dev, and Gradle's, which the
# next Android build downloads again.
set -euo pipefail

# shellcheck source=lib/common.sh
. "$(dirname "$0")/lib/common.sh"
# shellcheck source=lib/upkeep.sh
. "$(dirname "$0")/lib/upkeep.sh"
answer_help "$@"

check_disk 25 15 "consumer/flutter_app/build examples/trail/build" \
  "mise run clean -- --dry-run          # what this repository's builds left behind and no longer use" \
  "mise run clean -- --all              # this repository's build directories too, rebuilt by the next gate" \
  "mise run clean:toolchains            # yours to run: lists the toolchains no Mountaya checkout pins; -- --yes deletes them" \
  "Safe to delete too, since the release fills each again by itself:" \
  "  ~/.pub-cache                       # pub's packages: mise run version and every flutter pub get fetch the locked ones again from pub.dev" \
  "  ~/.gradle/caches ~/.gradle/wrapper # the Android builds' Gradle caches and distribution: the next Android build downloads the Android Gradle plugin, its libraries and Gradle again (keep ~/.gradle/gradle.properties, yours)"
