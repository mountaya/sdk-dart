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
# for 15 GB. MOUNTAYA_MIN_FREE_GB, when set, asks for that many instead. Under CI the runner is
# sized for the gate, and the check passes saying so.
set -euo pipefail

# shellcheck source=lib/common.sh
. "$(dirname "$0")/lib/common.sh"
answer_help "$@"

cd "$(dirname "$0")/.."

if [ -n "${CI:-}" ]; then
  ok "CI: the runner is sized for the gate, so the free space is not checked"
  exit 0
fi

if [ -n "${MOUNTAYA_MIN_FREE_GB:-}" ]; then
  need="$MOUNTAYA_MIN_FREE_GB"
elif [ -d consumer/flutter_app/build ] && [ -d examples/trail/build ]; then
  need=15
else
  need=25
fi

free_gb="$(df -Pk . | awk 'NR == 2 { printf "%d", $4 / 1048576 }')"

if [ "$free_gb" -lt "$need" ]; then
  die "The disk this repository builds on has ${free_gb} GB free, and the gate asks for ${need} GB." \
    "mise run clean -- --dry-run          # what this repository's builds left behind and no longer use" \
    "mise run clean -- --all              # this repository's build directories too, rebuilt by the next gate" \
    "mise run clean:toolchains            # yours to run: lists the toolchains no Mountaya checkout pins; -- --yes deletes them" \
    "MOUNTAYA_MIN_FREE_GB=<n> mise run ci # ask for less, knowing a full disk stops the build part-way"
fi
ok "${free_gb} GB free on the disk this repository builds on; the gate asks for ${need} GB"
