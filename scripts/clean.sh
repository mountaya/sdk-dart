#!/usr/bin/env bash
# USAGE-START
# Deletes what this repository's builds leave behind and no longer use, so the disk it builds on
# does not fill. `mise run ci` runs it before the gate; `mise run clean` runs it alone.
#
#   bash scripts/clean.sh [--all] [--dry-run]
#
# It deletes paths inside this repository and nothing else: no toolchain, no shared SDK and no
# other checkout. By default it deletes only what nothing here uses any more:
#   - the per-Gradle-version state an Android side of this repository keeps under `.gradle/`, for
#     a Gradle no wrapper in this repository names;
#   - the `.dart_tool/` and `build/` of a directory under packages/, consumer/ or examples/ that
#     is no longer a workspace member, a consumer or an example.
# `--all` also deletes every build directory of this repository: each member's, consumer's and
# example's `.dart_tool/` and `build/`, the root's `.dart_tool/`, the Android sides' `.gradle/`,
# `.kotlin/` and `.cxx/`, and the iOS sides' `Pods/`, `.symlinks/` and `Flutter/ephemeral/`, which
# the next gate builds again. `--dry-run` lists what it would delete and deletes nothing.
#
# The toolchains the builds run on, mise's Flutter and Android SDK installs, the shared Android
# SDK's packages and the emulator devices, are machine-wide and pruned by
# `mise run clean:toolchains`, which is the person's to run.
# USAGE-END
set -euo pipefail

# shellcheck source=lib/common.sh
. "$(dirname "$0")/lib/common.sh"
# shellcheck source=lib/upkeep.sh
. "$(dirname "$0")/lib/upkeep.sh"
answer_help "$@"
upkeep_options --all --dry-run -- "$@"

# Every path below is read from the repository's root, and remove (lib/upkeep.sh) deletes none
# outside it.
cd "$upkeep_root"

# The Gradle versions every wrapper of this repository names.
live_gradle=" "
while read -r properties; do
  [ -n "$properties" ] || continue
  live_gradle="${live_gradle}$(version_of_wrapper "$properties") "
done < <(find packages consumer examples \( -name build -o -name .gradle -o -name .dart_tool -o -name Pods \
  -o -name .kotlin \) -prune -o -path '*/gradle/wrapper/gradle-wrapper.properties' -print 2>/dev/null)

# The per-Gradle-version state of this repository's Android sides, for a Gradle no wrapper names.
while read -r state; do
  [ -n "$state" ] || continue
  for version_dir in "$state"/*; do
    [ -d "$version_dir" ] || continue
    version="$(basename "$version_dir")"
    [[ "$version" =~ ^[0-9]+\.[0-9]+(\.[0-9]+)?$ ]] || continue
    case "$live_gradle" in
      *" ${version} "*) ;;
      *) remove "$version_dir" "no Gradle wrapper of this repository names Gradle ${version}" ;;
    esac
  done
done < <(find packages consumer examples \( -name build -o -name .dart_tool -o -name Pods \) -prune -o -type d -name .gradle -print 2>/dev/null)

# What a directory no longer in the workspace, and no consumer or example, left behind.
members=" $(sed -n '/^workspace:/,/^[^ ]/s/^  - \(.*\)$/\1/p' pubspec.yaml | tr '\n' ' ') "
for directory in packages/* consumer/* examples/* tool; do
  [ -d "$directory" ] || continue
  case "$members" in
    *" ${directory} "*) continue ;;
  esac
  case "$directory" in
    consumer/* | examples/*) [ -f "$directory/pubspec.yaml" ] && continue ;;
  esac
  remove "$directory/.dart_tool" "${directory} is no longer in the workspace"
  remove "$directory/build" "${directory} is no longer in the workspace"
done

# --all: every build directory of this repository, rebuilt by the next gate.
if [ "$upkeep_all" = 1 ]; then
  why="every build directory, rebuilt by the next gate"
  remove .dart_tool "$why"
  for directory in packages/* consumer/* examples/* tool; do
    [ -d "$directory" ] || continue
    remove "$directory/.dart_tool" "$why"
    remove "$directory/build" "$why"
    for android in "$directory/android" "$directory/example/android"; do
      remove "$android/.gradle" "$why"
      remove "$android/.kotlin" "$why"
      remove "$android/.cxx" "$why"
      remove "$android/app/.cxx" "$why"
      remove "$android/build" "$why"
    done
    for ios in "$directory/ios" "$directory/example/ios"; do
      remove "$ios/Pods" "$why"
      remove "$ios/.symlinks" "$why"
      remove "$ios/Flutter/ephemeral" "$why"
      remove "$ios/build" "$why"
    done
  done
fi

upkeep_tally "every build directory here is one the workspace uses"
info "Toolchains are machine-wide and never deleted here: \`mise run clean:toolchains\` lists what no pin uses, and it is yours to run"
