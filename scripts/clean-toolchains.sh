#!/usr/bin/env bash
# USAGE-START
# Lists the machine-wide toolchains the Mountaya checkouts beside this one installed and no longer
# use, and deletes them with --yes. It is the person's to run: an agent is denied it, and neither
# the gate nor `mise run clean` runs it.
#
#   bash scripts/clean-toolchains.sh [--yes]
#
# Without --yes it lists what it would delete and the room that would free, and deletes nothing.
# What any Mountaya checkout beside this one names is kept: each `../*/mise.toml`, this one's
# included. It deletes only what no pin names any more:
#   - a Flutter SDK mise installed at a version no `../*/mise.toml` pins (`flutter = "<v>"`, or
#     `flutter@<v>`, as `test:floor` names the floor);
#   - mise's installs of the Android SDK's command-line tools at a version no `../*/mise.toml`
#     pins;
#   - in the shared Android SDK (ANDROID_HOME, which mise sets): a platform, a build-tools
#     release, an NDK or a system image no `../*/mise.toml` names, keeping the newest NDK and the
#     newest build-tools, which the Android Gradle plugin picks for itself;
#   - an emulator device named `mountaya-*` that no `../*/mise.toml` creates.
# The version of each tool this checkout runs on, as `mise where` reports it, is kept whatever the
# pins read, and so is anything a running process holds open, as `lsof` reports it: where `lsof`
# is missing, that check is skipped, and the script says so. Each part is lib/upkeep.sh's, which
# sdk-kotlin's prune runs too.
# USAGE-END
set -euo pipefail

# shellcheck source=lib/common.sh
. "$(dirname "$0")/lib/common.sh"
# shellcheck source=lib/upkeep.sh
. "$(dirname "$0")/lib/upkeep.sh"
answer_help "$@"
upkeep_options --yes -- "$@"

# Flutter SDKs and the Android SDK's command-line tools mise installed at a version no checkout
# pins, the shared Android SDK's packages no checkout names, and the emulator devices none creates.
prune_mise_installs flutter android-sdk
prune_android_sdk
prune_avds mountaya-

upkeep_tally "every toolchain here is one a pin uses" "nothing was deleted, and \`mise run clean:toolchains -- --yes\` deletes it"
