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
# is missing, that check is skipped, and the script says so.
# USAGE-END
set -euo pipefail

# shellcheck source=lib/common.sh
. "$(dirname "$0")/lib/common.sh"
answer_help "$@"

yes=0
for argument in "$@"; do
  case "$argument" in
    --yes) yes=1 ;;
    --) ;;
    *) die "Unknown argument: $argument" "bash scripts/clean-toolchains.sh --help" ;;
  esac
done

root="$(cd "$(dirname "$0")/.." && pwd -P)"
cd "$root"
freed_kb=0
removed=0

if has_cmd lsof; then
  can_see_open=1
else
  can_see_open=0
  warn "lsof is not on PATH, so what a running process holds open cannot be told apart: that check is skipped"
fi

# human <kilobytes>: a size the way df and du print it to a person.
human() {
  awk -v k="$1" 'BEGIN { if (k >= 1048576) printf "%.1f GB", k / 1048576; else printf "%.0f MB", k / 1024 }'
}

# held_open <path>: whether a running process holds a file under <path> open, as lsof reports it;
# never where lsof is missing. lsof's exit status is no answer: it fails for every file under
# <path> it finds no process holding, so what it prints, the holders' process ids, is read.
held_open() {
  local holders
  [ "$can_see_open" = 1 ] || return 1
  holders="$(lsof -t +D "$1" 2>/dev/null || true)"
  [ -n "$holders" ]
}

# remove <path> <why>: deletes one path under --yes, or else says it would, with its size; a path
# a running process holds open is kept either way.
remove() {
  local target="$1" why="$2" kb
  [ -e "$target" ] || [ -L "$target" ] || return 0
  if held_open "$target"; then
    info "kept ${target}: a running process holds it open"
    return 0
  fi
  kb="$(du -sk "$target" 2>/dev/null | awk '{ print $1 }')"
  freed_kb=$((freed_kb + ${kb:-0}))
  removed=$((removed + 1))
  if [ "$yes" = 1 ]; then
    rm -rf "$target"
    info "deleted ${target} ($(human "${kb:-0}")): ${why}"
  else
    info "would delete ${target} ($(human "${kb:-0}")): ${why}"
  fi
}

# Every pin a Mountaya checkout beside this one writes, this one's included.
pins="$(cat ../*/mise.toml 2>/dev/null || true)"
# named <text>: whether any ../*/mise.toml names it, as written. A substring test and no pipe:
# under pipefail, `printf | grep -q` answers "not named" whenever grep finds the text and exits
# while printf still writes, which the pins, larger than a pipe's buffer can be, make happen.
named() {
  [[ "$pins" == *"$1"* ]]
}

# Flutter SDKs and the Android SDK's command-line tools mise installed, at a version no checkout pins.
if has_cmd mise; then
  for tool in flutter android-sdk; do
    current="$(mise where "$tool" 2>/dev/null || true)"
    [ -n "$current" ] || continue
    installs="$(dirname "$current")"
    for version_dir in "$installs"/*; do
      if [ ! -d "$version_dir" ] || [ -L "$version_dir" ]; then continue; fi
      # The version this checkout runs on is in use whatever the pins read.
      if [ "$version_dir" = "$current" ]; then continue; fi
      version="$(basename "$version_dir")"
      if named "${tool} = \"${version}\"" || named "${tool}@${version}"; then continue; fi
      remove "$version_dir" "no Mountaya checkout's mise.toml pins ${tool} ${version}"
    done
    if [ "$yes" = 1 ]; then
      for link in "$installs"/*; do
        if [ -L "$link" ] && [ ! -e "$link" ]; then rm -f "$link"; fi
      done
    fi
  done
else
  info "mise is not on PATH, so mise's installs are not looked at"
fi

# The shared Android SDK: what no checkout names, the newest NDK and build-tools kept.
if [ -n "${ANDROID_HOME:-}" ] && [ -d "$ANDROID_HOME" ]; then
  newest_ndk="$(ls "$ANDROID_HOME"/ndk 2>/dev/null | sort -V | tail -n 1 || true)"
  newest_tools="$(ls "$ANDROID_HOME"/build-tools 2>/dev/null | sort -V | tail -n 1 || true)"
  for platform in "$ANDROID_HOME"/platforms/*; do
    [ -d "$platform" ] || continue
    name="$(basename "$platform")"
    named "platforms/${name}" || named "platforms;${name}" || remove "$platform" "no Mountaya checkout names platforms/${name}"
  done
  for tools in "$ANDROID_HOME"/build-tools/*; do
    [ -d "$tools" ] || continue
    name="$(basename "$tools")"
    [ "$name" = "$newest_tools" ] && continue
    named "build-tools/${name}" || named "build-tools;${name}" || remove "$tools" "no Mountaya checkout names build-tools/${name}"
  done
  for ndk in "$ANDROID_HOME"/ndk/*; do
    [ -d "$ndk" ] || continue
    name="$(basename "$ndk")"
    [ "$name" = "$newest_ndk" ] && continue
    named "ndk/${name}" || named "ndk;${name}" || remove "$ndk" "no Mountaya checkout names ndk/${name}, and it is not the newest"
  done
  for image in "$ANDROID_HOME"/system-images/*/*/*; do
    [ -d "$image" ] || continue
    relative="${image#"$ANDROID_HOME"/}"
    named "$relative" || named "$(printf '%s' "$relative" | tr / ';')" || remove "$image" "no Mountaya checkout names ${relative}"
  done
else
  info "ANDROID_HOME is not set, so the Android SDK is not looked at: run this under mise"
fi

avd_home="${ANDROID_AVD_HOME:-${ANDROID_USER_HOME:-$HOME/.android}/avd}"
for device in "$avd_home"/mountaya-*.avd; do
  [ -d "$device" ] || continue
  name="$(basename "$device" .avd)"
  if ! named "--name ${name}"; then
    remove "$device" "no Mountaya checkout creates the emulator device ${name}"
    remove "$avd_home/$name.ini" "no Mountaya checkout creates the emulator device ${name}"
  fi
done

if [ "$removed" = 0 ]; then
  ok "Nothing to delete: every toolchain here is one a pin uses"
elif [ "$yes" = 1 ]; then
  ok "$(human "$freed_kb") freed"
else
  ok "$(human "$freed_kb") would be freed: nothing was deleted, and \`mise run clean:toolchains -- --yes\` deletes it"
fi
