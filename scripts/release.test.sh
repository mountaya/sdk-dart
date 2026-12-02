#!/usr/bin/env bash
# USAGE-START
# The fixture test of scripts/version.sh and scripts/release.sh, with stand-ins alone: nothing
# reaches a network, a registry or this repository's own git.
#
#   mise run test:release
#
# It copies what the two scripts read (the scripts, the five pubspecs, the plugins' podspecs and
# Android builds, packageVersion and the licences) into a scratch clone beside a scratch
# sdk-typescript, with a bare repository as Entire, which pushes every ref it receives on to a bare
# repository as the mirror, as mirror.yml does, unless a case holds the mirror back. On PATH stand
# depot (the CI run's status read from a file, and a run of mirror.yml for each tag Entire holds),
# mise (which logs each task and its order), dart and flutter (the printer, pub get against a cache
# that may be empty, pub's login, and pub publish against a pub.dev kept as files), curl (pub.dev's
# API, read from those files), uname, xcrun (the simulators, one of which it boots), adb and
# emulator (an Android emulator that starts and boots). It runs on Linux as on macOS, and uses a
# pseudo-terminal, through script, for the cases that need one where script gives one.
# USAGE-END
#
# No set -e: each case runs commands meant to fail and reports them; the script exits 1 where any
# case failed.
set -uo pipefail

# shellcheck source=lib/common.sh
. "$(dirname "$0")/lib/common.sh"
answer_help "$@"
require_cmd git "git, which comes with Xcode's command line tools: xcode-select --install"

ROOT="$(cd "$(dirname "$0")/.." && pwd -P)"
PASS=0
FAIL=0

# report <what> <yes|no> [<what to show where it failed>]
report() {
  if [ "$2" = yes ]; then
    PASS=$((PASS + 1))
    ok "$1"
  else
    FAIL=$((FAIL + 1))
    echo "${PF_RED}✗${PF_RESET} $1"
    [ -z "${3:-}" ] || printf '%s\n' "$3" | tail -n 60 | sed 's/^/    /'
  fi
}

RS="$(cd "$(mktemp -d)" && pwd -P)"
trap 'rm -rf "$RS"' EXIT
mkdir -p "$RS/bin" "$RS/state" "$RS/home"

# What the person's machine and CI set would steer the scripts: each case sets its own. CLAUDECODE,
# set in an agent's shell, makes the release refuse to ask or to lock, which the cases need.
unset CI CLAUDECODE RELEASE_ENTIRE_REMOTE RELEASE_MIRROR_URL RELEASE_PUB_URL RELEASE_WAIT_SECONDS RELEASE_POLL_SECONDS RELEASE_PACE_SECONDS RELEASE_DEVICE_WAIT
export HOME="$RS/home" XDG_CONFIG_HOME="$RS/home/.config" GIT_CONFIG_NOSYSTEM=1
export GIT_AUTHOR_NAME=test GIT_AUTHOR_EMAIL=test@example.com GIT_COMMITTER_NAME=test GIT_COMMITTER_EMAIL=test@example.com
export RS RS_STATE="$RS/state" RS_EVENTS="$RS/state/events.log" RS_PUB_WINDOW=60
REL="$RS/sdk-dart"
PUB="$RS_STATE/pub"
CREDENTIALS="$HOME/Library/Application Support/dart/pub-credentials.json"
PACKAGES="mountaya_client mountaya_geo mountaya_admin mountaya_navigation_flutter mountaya_elements_flutter"

# --- The stand-ins ------------------------------------------------------------------------------

# depot, as release_ci and release_wait_mirror ask it: run_1 is the push of main, whichever commit
# is asked, its ci.yml of the status $RS_STATE/ci holds (finished where it holds none) and its
# mirror.yml finished. Each tag Entire holds on the commit asked has a run of its own, run_t<n>,
# whose mirror.yml is running while $RS_STATE/mirror-held exists, and finished otherwise. An older
# tag's run that failed, and `depot ci run` on main, are no CI's run, and the release passes over
# them; `none` lists no run. Newest first, as depot lists them.
cat >"$RS/bin/depot" <<'FAKE'
#!/bin/sh
printf '%s\n' "$*" >>"$RS_STATE/depot.log"
status=$(cat "$RS_STATE/ci" 2>/dev/null || echo finished)
mirror=finished
[ ! -e "$RS_STATE/mirror-held" ] || mirror=running
case "$1 $2" in
  "ci status")
    case "$3" in
      run_1) ci=$status mirrored=finished ;;
      run_t*) ci="" mirrored=$mirror ;;
      *) ci=finished mirrored=finished ;;
    esac
    printf '{"run_id": "%s", "workflows": [' "$3"
    [ -z "$ci" ] || printf '{"status": "%s", "workflow_path": "ci.yml", "jobs": [{"status": "%s", "attempts": [{"attempt_id": "att_ci"}]}]}, ' "$ci" "$ci"
    printf '{"status": "%s", "workflow_path": "mirror.yml", "jobs": [{"status": "%s", "attempts": [{"attempt_id": "att_mirror"}]}]}]}\n' "$mirrored" "$mirrored"
    exit 0
    ;;
esac
[ "$status" = none ] && { echo '[]'; exit 0; }
sha=""
while [ "$#" -gt 0 ]; do [ "$1" = --sha ] && sha=$2; shift; done
printf '['
n=0
for tag in $(git --git-dir="$RS/entire.git" tag --points-at "$sha" 2>/dev/null); do
  printf '{"run_id": "run_t%s", "status": "%s", "trigger": "push", "ref": "refs/tags/%s", "created_at": "2026-11-04T00:00:%02dZ"}, ' "$n" "$mirror" "$tag" "$((40 - n))"
  n=$((n + 1))
done
printf '{"run_id": "run_1", "status": "%s", "trigger": "push", "ref": "refs/heads/main", "created_at": "2026-11-04T00:00:10Z"}, {"run_id": "run_api", "status": "finished", "trigger": "api", "ref": "refs/heads/main", "created_at": "2026-11-04T00:00:05Z"}, {"run_id": "run_tag", "status": "failed", "trigger": "push", "ref": "refs/tags/v9.9.9", "created_at": "2026-11-04T00:00:01Z"}]\n' "$status"
FAKE

# mise logs each task it is asked to run, with CI where it is set; ci:local fails where the case
# says, and `mise exec --` runs the command.
cat >"$RS/bin/mise" <<'FAKE'
#!/bin/sh
case "${1:-}" in
  run)
    printf 'mise run %s%s\n' "${2:-}" "${CI:+ CI=$CI}" >>"$RS_EVENTS"
    if [ "${2:-}" = ci:local ] && [ -e "$RS_STATE/ci-local-fail" ]; then
      echo 'The device tests failed on the simulator.'
      exit 1
    fi
    exit 0
    ;;
  exec)
    shift
    [ "${1:-}" != -- ] || shift
    printf 'mise exec %s\n' "$*" >>"$RS_EVENTS"
    exec "$@"
    ;;
esac
printf 'mise %s\n' "$*" >>"$RS_EVENTS"
FAKE

# dart and flutter: the printer, which prints packageVersion from mountaya_client's pubspec; pub get,
# which offline fails where $RS_STATE/pub-cache-empty exists, as on an emptied ~/.pub-cache, and
# online where $RS_STATE/pub-unreachable does; pub's login; and pub publish against pub.dev as files
# under $RS_STATE/pub/<package>/<version>. A
# version is uploaded as <version>.pending, which pub.dev lists only once asked a first time, as
# its listing lags an upload. The dry run warns on each exact pin, as pub does. The upload refuses a
# pin pub.dev does not list yet, and a new package where four were created in the last
# $RS_PUB_WINDOW seconds, as pub.dev does.
cat >"$RS/bin/dart" <<'FAKE'
#!/bin/sh
runner=$(basename "$0")
case "${1:-} ${2:-}" in
  "run tool/generate.dart")
    v=$(sed -n 's/^version: *//p' packages/mountaya_client/pubspec.yaml | sed -n 1p)
    f=packages/mountaya_client/lib/src/generated/package_version.dart
    sed "s/^const core\.String packageVersion = '[^']*';\$/const core.String packageVersion = '$v';/" "$f" >"$f.next" && mv "$f.next" "$f"
    printf '%s generate %s\n' "$runner" "$v" >>"$RS_EVENTS"
    exit 0
    ;;
  "pub get")
    printf '%s %s\n' "$runner" "$*" >>"$RS_EVENTS"
    echo 'Resolving dependencies...'
    case " $* " in
      *" --offline "*)
        if [ -e "$RS_STATE/pub-cache-empty" ]; then
          echo 'Because mountaya_workspace depends on lints any which does not exist (could not find package lints in cache), version solving failed.' >&2
          exit 69
        fi
        ;;
      *)
        if [ -e "$RS_STATE/pub-unreachable" ]; then
          echo 'Got socket error trying to find package lints at https://pub.dev.' >&2
          exit 69
        fi
        ;;
    esac
    echo 'Got dependencies!'
    exit 0
    ;;
  "pub login")
    mkdir -p "$HOME/Library/Application Support/dart"
    printf '{"accessToken":"a","refreshToken":"r"}\n' >"$HOME/Library/Application Support/dart/pub-credentials.json"
    printf '%s pub login\n' "$runner" >>"$RS_EVENTS"
    exit 0
    ;;
  "pub publish") ;;
  *)
    printf '%s %s\n' "$runner" "$*" >>"$RS_EVENTS"
    exit 0
    ;;
esac
name=$(sed -n 's/^name: *//p' pubspec.yaml | sed -n 1p)
version=$(sed -n 's/^version: *//p' pubspec.yaml | sed -n 1p)
pins=$(grep -E '^  mountaya_[a-z_]+: [0-9]' pubspec.yaml | sed 's/^  //; s/: / /')
pub="$RS_STATE/pub"
if [ "${3:-}" = --dry-run ]; then
  here=no
  git rev-parse -q --verify "refs/tags/v$version" >/dev/null && here=yes
  printf '%s dry-run %s tag-here=%s\n' "$runner" "$name" "$here" >>"$RS_EVENTS"
  if [ -e "$RS_STATE/dry-fail-$name" ]; then
    echo '* Your pubspec.yaml has no homepage.'
    echo 'Package has 1 warning.'
    exit 65
  fi
  count=$(printf '%s\n' "$pins" | grep -c .)
  if [ "$count" -eq 0 ]; then
    echo 'Package has 0 warnings.'
    exit 0
  fi
  printf '%s\n' "$pins" | while read -r dep _; do echo "* Your dependency on \"$dep\" should allow more than one version."; done
  if [ "$count" -eq 1 ]; then echo 'Package has 1 warning.'; else echo "Package has $count warnings."; fi
  exit 65
fi
entire=no
git --git-dir="$RS/entire.git" rev-parse -q --verify "refs/tags/v$version" >/dev/null && entire=yes
changelog=no
grep -q "^## \[$version\] - " CHANGELOG.md 2>/dev/null && changelog=yes
printf '%s publish %s %s entire-tag=%s changelog=%s\n' "$runner" "$name" "$version" "$entire" "$changelog" >>"$RS_EVENTS"
if [ -e "$RS_STATE/publish-fail-$name" ]; then
  echo 'Failed to upload the package.'
  exit 1
fi
missing=$(printf '%s\n' "$pins" | while read -r dep v; do [ -z "$dep" ] || [ -e "$pub/$dep/$v" ] || echo "$dep $v"; done)
if [ -n "$missing" ]; then
  echo "Because $name depends on $missing which doesn't match any versions, version solving failed."
  exit 1
fi
if [ ! -d "$pub/$name" ]; then
  now=$(date +%s)
  recent=$(awk -v now="$now" -v window="$RS_PUB_WINDOW" '$1 > now - window' "$RS_STATE/pub-created" 2>/dev/null | grep -c .)
  if [ "$recent" -ge 4 ]; then
    echo 'Message from server: Exceeded rate limit: 4 package-created in the last few minutes.'
    exit 1
  fi
  echo "$now" >>"$RS_STATE/pub-created"
fi
mkdir -p "$pub/$name"
: >"$pub/$name/$version.pending"
echo 'Successfully uploaded package.'
FAKE
cp "$RS/bin/dart" "$RS/bin/flutter"

# curl, as pub.dev's API answers: /api/packages/<package> lists the versions it holds, 404 for a
# package it never heard of; /api/packages/<package>/versions/<version>, 200 or 404, lists an
# uploaded version once asked a first time. Nothing answers where $RS_STATE/pub-down exists.
cat >"$RS/bin/curl" <<'FAKE'
#!/bin/sh
out=""
format=""
url=""
while [ "$#" -gt 0 ]; do
  case "$1" in
    -o) out="$2"; shift ;;
    -w) format="$2"; shift ;;
    -H | --max-time) shift ;;
    -*) ;;
    *) url="$1" ;;
  esac
  shift
done
if [ -e "$RS_STATE/pub-down" ]; then
  [ -z "$format" ] || printf '000'
  exit 7
fi
pub="$RS_STATE/pub"
path="${url#*/api/packages/}"
package="${path%%/*}"
code=404
body='{"error":{"code":"NotFound"}}'
case "$path" in
  */versions/*)
    version="${path##*/}"
    if [ -e "$pub/$package/$version" ]; then
      code=200
      body="{\"version\":\"$version\"}"
    elif [ -e "$pub/$package/$version.pending" ]; then
      mv "$pub/$package/$version.pending" "$pub/$package/$version"
    fi
    ;;
  *)
    if [ -d "$pub/$package" ]; then
      code=200
      body="{\"name\":\"$package\",\"versions\":["
      for file in "$pub/$package"/*; do
        case "$file" in *.pending | *'*') continue ;; esac
        body="$body{\"version\":\"$(basename "$file")\"},"
      done
      body="${body%,}]}"
    fi
    ;;
esac
[ -z "$out" ] || printf '%s' "$body" >"$out"
[ -z "$format" ] || printf '%s' "$code"
FAKE

# The host, macOS unless $RS_STATE/host names another; a simulator booted and an emulator running
# unless the case says otherwise.
cat >"$RS/bin/uname" <<'FAKE'
#!/bin/sh
if [ "${1:-}" = -s ]; then
  cat "$RS_STATE/host" 2>/dev/null || echo Darwin
  exit 0
fi
exec env PATH=/usr/bin:/bin uname "$@"
FAKE
# xcrun lists, as JSON, the simulator mise.toml names, booted unless $RS_STATE/no-simulator exists
# and under another name where $RS_STATE/no-named-simulator does, and another, booted where
# $RS_STATE/other-simulator exists; `simctl bootstatus <udid> -b` logs the
# boot and boots it, unless $RS_STATE/boot-fails exists.
cat >"$RS/bin/xcrun" <<'FAKE'
#!/bin/sh
case "$*" in
  "simctl list devices available --json")
    named=Booted
    [ ! -e "$RS_STATE/no-simulator" ] || named=Shutdown
    other=Shutdown
    [ ! -e "$RS_STATE/other-simulator" ] || other=Booted
    named_name="iPhone 18 Pro"
    [ ! -e "$RS_STATE/no-named-simulator" ] || named_name="iPhone 18 Pro Max"
    printf '{"devices": {"com.apple.CoreSimulator.SimRuntime.iOS-27-0": [{"name": "iPhone 17", "udid": "OTHER-DEVICE", "state": "%s"}, {"name": "%s", "udid": "TEST-DEVICE", "state": "%s"}], "com.apple.CoreSimulator.SimRuntime.watchOS-27-0": []}}\n' "$other" "$named_name" "$named"
    ;;
  "simctl bootstatus "*" -b")
    printf 'simulator boots %s\n' "$3" >>"$RS_EVENTS"
    [ ! -e "$RS_STATE/boot-fails" ] || { echo 'Unable to boot device: the runtime is missing' >&2; exit 149; }
    rm -f "$RS_STATE/no-simulator"
    ;;
  *)
    echo "the fake xcrun lists and boots simulators alone, and was asked: $*" >&2
    exit 2
    ;;
esac
FAKE
# adb lists an emulator, booted, unless $RS_STATE/no-emulator exists. emulator lists the AVD
# android:emulator creates, or those $RS_STATE/avds holds, and `emulator -avd <name>` logs its start, then runs, booted, until the
# case stops it ($RS_STATE/no-emulator), as an emulator runs until it is stopped.
cat >"$RS/bin/adb" <<'FAKE'
#!/bin/sh
case "$*" in
  devices)
    echo 'List of devices attached'
    [ -e "$RS_STATE/no-emulator" ] || printf 'emulator-5554\tdevice\n'
    ;;
  "-s emulator-5554 shell getprop sys.boot_completed") [ -e "$RS_STATE/no-emulator" ] || printf '1\r\n' ;;
esac
FAKE
cat >"$RS/bin/emulator" <<'FAKE'
#!/bin/sh
case "${1:-}" in
  -list-avds) cat "$RS_STATE/avds" 2>/dev/null || echo mountaya-api37 ;;
  -avd)
    printf 'emulator starts %s\n' "$2" >>"$RS_EVENTS"
    rm -f "$RS_STATE/no-emulator"
    waited=0
    while [ -d "$RS_STATE" ] && [ ! -e "$RS_STATE/no-emulator" ] && [ "$waited" -lt 120 ]; do
      sleep 1
      waited=$((waited + 1))
    done
    ;;
  *)
    echo "fake emulator: no $*" >&2
    exit 2
    ;;
esac
FAKE
chmod +x "$RS/bin/"*

# --- The remotes and the clone ------------------------------------------------------------------

git init -q --bare -b main "$RS/entire.git"
git init -q --bare -b main "$RS/mirror.git"
# Entire logs each ref it receives, then pushes them on to the mirror, as mirror.yml does, unless
# the mirror is held back.
cat >"$RS/entire.git/hooks/post-receive" <<HOOK
#!/bin/sh
while read -r old new ref; do printf 'entire received %s\n' "\$ref" >>"$RS_EVENTS"; done
[ -e "$RS_STATE/mirror-held" ] && exit 0
git push -q "$RS/mirror.git" 'refs/tags/*:refs/tags/*' 'refs/heads/main:refs/heads/main' 2>/dev/null
exit 0
HOOK
chmod +x "$RS/entire.git/hooks/post-receive"

mkdir -p "$REL/scripts/lib" "$REL/.agents" "$RS/sdk-typescript"
cp "$ROOT/scripts/release.sh" "$ROOT/scripts/version.sh" "$REL/scripts/"
cp "$ROOT/scripts/lib/common.sh" "$ROOT/scripts/lib/release.sh" "$REL/scripts/lib/"
cp "$ROOT/LICENSE.txt" "$ROOT/LICENCE.fr.txt" "$ROOT/mise.toml" "$REL/"
cp "$ROOT/LICENSE.txt" "$ROOT/LICENCE.fr.txt" "$RS/sdk-typescript/"
for package in $PACKAGES; do
  mkdir -p "$REL/packages/$package"
  cp "$ROOT/packages/$package/pubspec.yaml" "$ROOT/packages/$package/LICENSE" "$ROOT/packages/$package/LICENCE.fr.txt" "$REL/packages/$package/"
  if [ -f "$ROOT/packages/$package/ios/$package.podspec" ]; then
    mkdir -p "$REL/packages/$package/ios"
    cp "$ROOT/packages/$package/ios/$package.podspec" "$REL/packages/$package/ios/"
  fi
  if [ -f "$ROOT/packages/$package/android/build.gradle.kts" ]; then
    mkdir -p "$REL/packages/$package/android"
    cp "$ROOT/packages/$package/android/build.gradle.kts" "$REL/packages/$package/android/"
  fi
done
mkdir -p "$REL/packages/mountaya_client/lib/src/generated"
cp "$ROOT/packages/mountaya_client/lib/src/generated/package_version.dart" "$REL/packages/mountaya_client/lib/src/generated/"
# The siblings, as at-pins finds them: at their pins, unless the case moves one.
cat >"$REL/.agents/siblings" <<'STUB'
#!/bin/sh
[ "${1:-}" = at-pins ] || exit 2
if [ -e "$RS_STATE/siblings-moved" ]; then
  echo 'schemas: 1 file uncommitted or untracked'
  exit 1
fi
echo 'Every sibling is checked out, clean and at its pin.'
STUB

CURRENT="$(sed -n 's/^version: *//p' "$REL/packages/mountaya_client/pubspec.yaml" | sed -n 1p)"
# bump <version> <minor|patch>
bump() {
  local major minor patch
  IFS=. read -r major minor patch <<<"$1"
  case "$2" in
    minor) echo "$major.$((minor + 1)).0" ;;
    *) echo "$major.$minor.$((patch + 1))" ;;
  esac
}
NEXT="$(bump "$CURRENT" minor)"
TODAY="$(date -u +%Y-%m-%d)"
printf '%s\n' \
  '# Changelog' \
  '' \
  'The format follows [Keep a Changelog](https://keepachangelog.com/en/1.1.0/). The packages'"'"' version' \
  'and the contract version are two different numbers, and the five packages are one release.' \
  '' \
  '## [Unreleased]' \
  '' \
  '### Fixed' \
  '' \
  '- A fix a consumer sees.' \
  '' \
  '### Performance' \
  '' \
  '- A path made faster.' \
  '' \
  "## [$CURRENT] - 2026-11-26" \
  '' \
  '- The first release.' >"$REL/CHANGELOG.md"

G() { git -C "$REL" "$@"; }
G init -q -b main
G remote add origin "$RS/entire.git"
G add -A
G commit -q -m 'feat: First'
G tag -a "v$CURRENT" -m "sdk-dart $CURRENT"
G push -q origin main "refs/tags/v$CURRENT" 2>/dev/null
for package in $PACKAGES; do
  mkdir -p "$PUB/$package"
  : >"$PUB/$package/$CURRENT"
done
mkdir -p "$(dirname "$CREDENTIALS")"
printf '{"accessToken":"a","refreshToken":"r"}\n' >"$CREDENTIALS"

release() {
  (cd "$REL" && PATH="$RS/bin:$PATH" RELEASE_MIRROR_URL="$RS/mirror.git" RELEASE_PUB_URL=https://pub.invalid \
    RELEASE_POLL_SECONDS=1 RELEASE_WAIT_SECONDS=2 RELEASE_PACE_SECONDS="${PACE:-1}" bash scripts/release.sh "$@" </dev/null 2>&1)
}
version_run() { (cd "$REL" && PATH="$RS/bin:$PATH" bash scripts/version.sh "$@" </dev/null 2>&1); }
# The person's steps before a release: a note under [Unreleased], the version written, committed and
# pushed, as CI then runs.
ship_version() {
  awk -v note="- A fix released in $1." '{ print } /^## \[Unreleased\]/ { print ""; print "### Fixed"; print ""; print note }' "$REL/CHANGELOG.md" >"$RS/changelog.next"
  cat "$RS/changelog.next" >"$REL/CHANGELOG.md"
  version_run "$1" >/dev/null && G add -A && G commit -q -m "version: Release v$1" && G push -q origin main 2>/dev/null
  : >"$RS_EVENTS"
}
# steps: the events that say what ran, in order, one line each, joined by |.
steps() { grep -E '^(mise run|dart|flutter|entire received|simulator boots|emulator starts)' "$RS_EVENTS" 2>/dev/null | tr '\n' '|'; }
has() { printf '%s' "$1" | grep -qF -- "$2"; }
lacks() { ! has "$1" "$2"; }
tagged_here() { G rev-parse -q --verify "refs/tags/v$1" >/dev/null; }
on_entire() { git --git-dir="$RS/entire.git" rev-parse -q --verify "refs/tags/v$1" >/dev/null; }
yesno() { if "$@"; then echo yes; else echo no; fi; }
# fetched: what pub fetched and what the printer printed, in order, joined by |: FROM_CACHE is the
# fetch from pub's cache alone, FROM_PUB the one from pub.dev, PRINTED the printer's run.
fetched() { grep -E '^(flutter pub get|dart generate)' "$RS_EVENTS" | tr '\n' '|' | sed 's/|$//'; }
FROM_CACHE='flutter pub get --enforce-lockfile --offline'
FROM_PUB='flutter pub get --enforce-lockfile'
PRINTED="dart generate $NEXT"

# --- scripts/version.sh -------------------------------------------------------------------------

echo
echo "scripts/version.sh: writes the release into every file that states it, and nothing else"
head_before="$(G rev-parse HEAD)"

out="$(version_run 1.2)"
rc=$?
report 'a version that is not MAJOR.MINOR.PATCH is refused' "$([ $rc -eq 1 ] && has "$out" 'is no release version' && echo yes || echo no)" "exit $rc: $out"

cp "$REL/CHANGELOG.md" "$RS/changelog.kept"
awk '/^## \[Unreleased\]/ { print; print ""; skip = 1; next } skip && /^## \[/ { skip = 0 } !skip { print }' "$RS/changelog.kept" >"$REL/CHANGELOG.md"
out="$(version_run "$NEXT")"
rc=$?
report 'a CHANGELOG.md with nothing under [Unreleased] and no section of the version is refused, and nothing is written' \
  "$([ $rc -eq 1 ] && has "$out" "nothing under \`## [Unreleased]\`" && [ "$(G status --porcelain)" = ' M CHANGELOG.md' ] && echo yes || echo no)" "exit $rc: $out $(G status --porcelain)"
cp "$RS/changelog.kept" "$REL/CHANGELOG.md"

out="$(version_run --check "$NEXT")"
rc=$?
listed="$(printf '%s\n' "$out" | grep -c '^  [A-Za-z]')"
report '--check lists every file that states another version, the pubspecs, podspecs, Android builds, packageVersion and CHANGELOG.md, and writes nothing' \
  "$([ $rc -eq 1 ] && [ "$listed" -eq 11 ] && has "$out" "    - version: $CURRENT" && has "$out" "    + version: $NEXT" && [ -z "$(G status --porcelain)" ] && echo yes || echo no)" "exit $rc, $listed listed: $out"

: >"$RS_EVENTS"
out="$(version_run "$NEXT")"
rc=$?
wrong=""
for package in $PACKAGES; do
  pubspec="$REL/packages/$package/pubspec.yaml"
  [ "$(grep -c "^version: $NEXT\$" "$pubspec")" -eq 1 ] || wrong="$wrong $package:version"
  [ -z "$(grep -E '^  mountaya_[a-z_]+: [0-9]' "$pubspec" | grep -v ": $NEXT\$")" ] || wrong="$wrong $package:pins"
  [ ! -f "$REL/packages/$package/ios/$package.podspec" ] || grep -q "^  s\.version *= '$NEXT'\$" "$REL/packages/$package/ios/$package.podspec" || wrong="$wrong $package:podspec"
  [ ! -f "$REL/packages/$package/android/build.gradle.kts" ] || grep -q "^version = \"$NEXT\"\$" "$REL/packages/$package/android/build.gradle.kts" || wrong="$wrong $package:gradle"
done
pins="$(cat "$REL"/packages/*/pubspec.yaml | grep -cE "^  mountaya_[a-z_]+: $NEXT\$")"
grep -q "^const core\.String packageVersion = '$NEXT';\$" "$REL/packages/mountaya_client/lib/src/generated/package_version.dart" || wrong="$wrong packageVersion"
section="$(awk -v heading="## [$NEXT] - $TODAY" '$0 == heading { inside = 1; next } inside && /^## \[/ { exit } inside { print }' "$REL/CHANGELOG.md")"
unreleased="$(awk '/^## \[Unreleased\]/ { inside = 1; next } inside && /^## \[/ { exit } inside && NF { print }' "$REL/CHANGELOG.md")"
report 'it writes the version into the five pubspecs and their exact pins, the podspecs, the Android builds and packageVersion' \
  "$([ $rc -eq 0 ] && [ -z "$wrong" ] && [ "$pins" -eq 6 ] && has "$(cat "$RS_EVENTS")" "dart generate $NEXT" && echo yes || echo no)" "exit $rc, $pins pins, wrong:$wrong $out"
report "it fetches the workspace's locked packages from pub's cache before the printer runs on them, and says nothing of it" \
  "$([ "$(fetched)" = "$FROM_CACHE|$PRINTED" ] \
    && lacks "$out" 'Got dependencies' && echo yes || echo no)" "$(cat "$RS_EVENTS") $out"
report 'it moves the [Unreleased] notes under the version and today, an empty [Unreleased] above them' \
  "$(has "$section" '### Performance' && has "$section" '- A fix a consumer sees.' && [ -z "$unreleased" ] && echo yes || echo no)" "$(cat "$REL/CHANGELOG.md")"
report 'it touches those files alone, and commits nothing' \
  "$([ "$(G status --porcelain | wc -l | tr -d ' ')" -eq 11 ] && [ "$(G rev-parse HEAD)" = "$head_before" ] && echo yes || echo no)" "$(G status --porcelain)"

before="$(G diff | cksum)"
out="$(version_run "$NEXT")"
rc=$?
report 'run a second time, it changes nothing' "$([ $rc -eq 0 ] && [ "$(G diff | cksum)" = "$before" ] && echo yes || echo no)" "exit $rc: $out"
out="$(version_run --check "$NEXT")"
report 'and --check finds every file at the version' "$([ $? -eq 0 ] && [ -z "$out" ] && echo yes || echo no)" "$out"

# An emptied ~/.pub-cache, as the printer met it once: the packages are fetched from pub.dev, at the
# versions pubspec.lock pins, before the printer runs.
touch "$RS_STATE/pub-cache-empty"
: >"$RS_EVENTS"
out="$(version_run "$NEXT")"
rc=$?
report "with pub's cache emptied, it fetches the locked packages from pub.dev before the printer, saying nothing of the cache's miss" \
  "$([ $rc -eq 0 ] && [ "$(fetched)" = "$FROM_CACHE|$FROM_PUB|$PRINTED" ] \
    && lacks "$out" 'could not find package' && lacks "$out" 'Got dependencies' && echo yes || echo no)" "exit $rc: $(cat "$RS_EVENTS") $out"
touch "$RS_STATE/pub-unreachable"
: >"$RS_EVENTS"
out="$(version_run "$NEXT")"
rc=$?
report "and where pub.dev cannot be reached either, it stops before the printer, showing what pub said" \
  "$([ $rc -eq 1 ] && has "$out" 'pub fetched none of the packages pubspec.lock pins' && has "$out" 'Got socket error trying to find package lints' \
    && lacks "$(cat "$RS_EVENTS")" 'generate' && echo yes || echo no)" "exit $rc: $(cat "$RS_EVENTS") $out"
rm -f "$RS_STATE/pub-cache-empty" "$RS_STATE/pub-unreachable"
G add -A && G commit -q -m "version: Release v$NEXT" && G push -q origin main 2>/dev/null
: >"$RS_EVENTS"

# --- scripts/release.sh: the checks -------------------------------------------------------------

echo
echo "scripts/release.sh: every refusal before anything happens, and --check"
out="$(release "$NEXT" --check)"
rc=$?
report '--check passes on the pushed version commit CI passed, says what a release would do, and runs, tags and publishes nothing' \
  "$([ $rc -eq 0 ] && has "$out" 'Every check passed' && has "$out" 'mise run ci:local on' && has "$out" 'mountaya_client mountaya_geo mountaya_admin mountaya_navigation_flutter mountaya_elements_flutter.' && ! tagged_here "$NEXT" && [ ! -s "$RS_EVENTS" ] && grep -q -- "--repo et/mountaya/sdk-dart --sha $(G rev-parse HEAD)" "$RS_STATE/depot.log" && echo yes || echo no)" "exit $rc: $out $(cat "$RS_EVENTS")"

out="$(release "$NEXT" --dry-run)"
report '--dry-run is no option any more, and --check is named instead' "$([ $? -eq 1 ] && has "$out" 'no option of the release any more' && has "$out" 'mise run release <X.Y.Z> --check' && echo yes || echo no)" "$out"

out="$(release 9.9.9 --check)"
report 'a version the files do not state is refused, with the files and the command that writes it' \
  "$([ $? -eq 1 ] && has "$out" 'mise run version 9.9.9' && has "$out" 'packages/mountaya_client/pubspec.yaml' && has "$out" "packageVersion is $NEXT" && echo yes || echo no)" "$out"

printf 'failed\n' >"$RS_STATE/ci"
out="$(release "$NEXT" --check)"
report 'a commit CI failed on is refused, naming the run and the attempt to read' "$([ $? -eq 1 ] && has "$out" 'CI failed on' && has "$out" 'ci.yml in run run_1' && has "$out" 'depot ci logs att_ci' && echo yes || echo no)" "$out"
printf 'running\n' >"$RS_STATE/ci"
printf 'stray\n' >"$REL/stray.txt"
out="$(release "$NEXT" --check)"
report 'every refusal is told together: a dirty tree and CI still running' \
  "$([ $? -eq 1 ] && has "$out" 'The working tree holds changes' && has "$out" 'CI is running on' && echo yes || echo no)" "$out"
rm -f "$REL/stray.txt" "$RS_STATE/ci"

G commit -q --allow-empty -m 'fix: Not pushed'
out="$(release "$NEXT" --check)"
report "a commit other than the one Entire's main is at is refused" "$([ $? -eq 1 ] && has "$out" "is not the one \`origin\`'s main is at" && echo yes || echo no)" "$out"
G reset -q --hard HEAD^

: >"$PUB/mountaya_geo/$NEXT"
: >"$PUB/mountaya_admin/99.0.0"
out="$(release "$NEXT" --check)"
report 'pub.dev holding a package at the version with no tag here, or at a newer one, is refused' \
  "$([ $? -eq 1 ] && has "$out" "holds mountaya_geo $NEXT, and no v$NEXT here" && has "$out" "holds mountaya_admin 99.0.0, newer than $NEXT" && echo yes || echo no)" "$out"
rm -f "$PUB/mountaya_geo/$NEXT" "$PUB/mountaya_admin/99.0.0"
touch "$RS_STATE/pub-down"
out="$(release "$NEXT" --check)"
report 'and pub.dev that cannot be asked' "$([ $? -eq 1 ] && has "$out" 'could not be asked which versions of mountaya_client' && echo yes || echo no)" "$out"
rm -f "$RS_STATE/pub-down"

touch "$RS_STATE/siblings-moved"
out="$(release "$NEXT" --check)"
report 'a sibling not clean at its pin is refused, with what at-pins said' "$([ $? -eq 1 ] && has "$out" 'not clean at the commit siblings.lock pins' && has "$out" 'schemas: 1 file uncommitted' && echo yes || echo no)" "$out"
rm -f "$RS_STATE/siblings-moved"

cp "$RS/sdk-typescript/LICENSE.txt" "$RS/licence.kept"
printf 'edited\n' >>"$RS/sdk-typescript/LICENSE.txt"
out="$(release "$NEXT" --check)"
report "a licence that differs from sdk-typescript's is refused" "$([ $? -eq 1 ] && has "$out" "packages/mountaya_client/LICENSE differs from sdk-typescript's LICENSE.txt" && echo yes || echo no)" "$out"
cp "$RS/licence.kept" "$RS/sdk-typescript/LICENSE.txt"

printf 'failed\n' >"$RS_STATE/ci"
touch "$RS_STATE/pub-down" "$RS_STATE/siblings-moved"
: >"$RS_STATE/depot.log"
: >"$RS_EVENTS"
out="$(release "$NEXT" --credentials)"
rc=$?
report '--credentials checks the pub.dev login alone: CI, pub.dev and the siblings are not asked, and nothing runs' \
  "$([ $rc -eq 0 ] && has "$out" "pub.dev's login is on this machine" && [ ! -s "$RS_STATE/depot.log" ] && [ ! -s "$RS_EVENTS" ] && ! tagged_here "$NEXT" && echo yes || echo no)" "exit $rc: $out"
rm -f "$CREDENTIALS"
out="$(release "$NEXT" --credentials)"
rc=$?
report 'and refuses where there is none and no terminal to offer one, naming mise exec -- dart pub login' \
  "$([ $rc -eq 1 ] && has "$out" 'No pub.dev login on this machine' && has "$out" 'Fix: mise exec -- dart pub login' && lacks "$out" 'CI failed' && echo yes || echo no)" "exit $rc: $out"
rm -f "$RS_STATE/ci" "$RS_STATE/pub-down" "$RS_STATE/siblings-moved"

out="$(release "$NEXT" --yes)"
report 'no pub.dev login, and no terminal to offer one, is refused, naming mise exec -- dart pub login' \
  "$([ $? -eq 1 ] && has "$out" 'No pub.dev login on this machine' && has "$out" 'Fix: mise exec -- dart pub login' && lacks "$(cat "$RS_EVENTS")" 'pub login' && echo yes || echo no)" "$out"
printf '{"accessToken":"a"}\n' >"$CREDENTIALS"
out="$(release "$NEXT" --check)"
report 'and a login with no refresh token' "$([ $? -eq 1 ] && has "$out" 'holds no refresh token' && echo yes || echo no)" "$out"
printf '{"accessToken":"a","refreshToken":"r"}\n' >"$CREDENTIALS"

printf 'Linux\n' >"$RS_STATE/host"
out="$(release "$NEXT" --check)"
report 'a host other than macOS is refused while ci:local has not passed on the commit' "$([ $? -eq 1 ] && has "$out" 'This host is Linux' && echo yes || echo no)" "$out"
rm -f "$RS_STATE/host"

echo
echo "scripts/release.sh: starts the simulator and the emulator ci:local runs on, never asks for them"
touch "$RS_STATE/no-simulator" "$RS_STATE/no-emulator"
: >"$RS_EVENTS"
out="$(release "$NEXT" --check)"
rc=$?
report '--check with no simulator booted and no emulator running passes, says the release starts them, and starts neither' \
  "$([ $rc -eq 0 ] && has "$out" 'Every check passed' && has "$out" 'an iOS simulator and the Android emulator started where none runs' && [ -z "$(steps)" ] \
    && [ -e "$RS_STATE/no-simulator" ] && [ -e "$RS_STATE/no-emulator" ] && echo yes || echo no)" "exit $rc: $(steps) $out"
touch "$RS_STATE/no-named-simulator"
printf 'another-avd\n' >"$RS_STATE/avds"
out="$(release "$NEXT" --check)"
rc=$?
report 'and with neither the simulator mise.toml names nor the AVD android:emulator creates, --check refuses both, saying how to make each, and starts neither' \
  "$([ $rc -eq 1 ] && has "$out" 'The iOS simulator iPhone 18 Pro (iOS 27.0) is not among those Xcode offers here' && has "$out" 'The Android emulator mountaya-api37 does not exist here' \
    && has "$out" 'mise run android:emulator' && [ -z "$(steps)" ] && [ -e "$RS_STATE/no-simulator" ] && [ -e "$RS_STATE/no-emulator" ] && echo yes || echo no)" "exit $rc: $(steps) $out"
rm -f "$RS_STATE/no-named-simulator" "$RS_STATE/avds"
asked="$(wc -l <"$RS_STATE/depot.log" | tr -d ' ')"
: >"$RS_EVENTS"
out="$(release "$NEXT" --devices)"
rc=$?
report '--devices alone starts the simulator mise.toml names and the emulator, and checks, asks and runs nothing else' \
  "$([ $rc -eq 0 ] && [ "$(steps)" = 'simulator boots TEST-DEVICE|emulator starts mountaya-api37|' ] && has "$out" 'Every device ci:local runs on is running' \
    && [ "$(wc -l <"$RS_STATE/depot.log" | tr -d ' ')" = "$asked" ] && ! tagged_here "$NEXT" && echo yes || echo no)" "exit $rc: $(steps) $out"
: >"$RS_EVENTS"
out="$(release "$NEXT" --devices)"
rc=$?
report 'and run again with both running, it starts nothing' "$([ $rc -eq 0 ] && [ -z "$(steps)" ] && echo yes || echo no)" "exit $rc: $(steps) $out"
touch "$RS_STATE/no-simulator" "$RS_STATE/other-simulator"
: >"$RS_EVENTS"
out="$(release "$NEXT" --devices)"
rc=$?
report 'and any simulator booted will do, since the device tests run on every booted one' "$([ $rc -eq 0 ] && [ -z "$(steps)" ] && echo yes || echo no)" "exit $rc: $(steps) $out"
rm -f "$RS_STATE/no-simulator" "$RS_STATE/other-simulator"

: >"$RS_EVENTS"
out="$(release "$NEXT")"
report 'without a terminal or --yes the release asks, and stops before it runs anything' \
  "$([ $? -eq 1 ] && has "$out" 'nothing can answer here' && ! tagged_here "$NEXT" && [ ! -s "$RS_EVENTS" ] && echo yes || echo no)" "$out"

# The login offer needs a terminal: script gives one on macOS and on Linux, each in its own form.
in_terminal() {
  case "$(uname -s)" in
    Darwin) script -q /dev/null bash "$1" ;;
    *) script -qec "bash $1" /dev/null ;;
  esac
}
printf '%s\n' '[ -t 0 ] && read -r answer && [ "$answer" = y ] && echo terminal-answered' >"$RS/probe.sh"
probe=""
! has_cmd script || probe="$({ sleep 1; printf 'y\n'; sleep 1; } | in_terminal "$RS/probe.sh" 2>&1 | tr -d '\r')"
if has "$probe" terminal-answered; then
  printf '%s\n' "cd '$REL' && PATH='$RS/bin':\"\$PATH\" RELEASE_MIRROR_URL='$RS/mirror.git' RELEASE_PUB_URL=https://pub.invalid bash scripts/release.sh '$NEXT' --yes 2>&1" >"$RS/login.sh"
  # CI failed on the commit, so the release stops at its refusals whatever the answer.
  printf 'failed\n' >"$RS_STATE/ci"
  rm -f "$CREDENTIALS"
  : >"$RS_EVENTS"
  out="$({ sleep 1; printf 'y\n'; sleep 2; } | in_terminal "$RS/login.sh" 2>&1 | tr -d '\r')"
  report 'with a terminal and no login, the release offers mise exec -- dart pub login, and a login made then is not refused' \
    "$(has "$out" 'Log in now' && has "$(cat "$RS_EVENTS")" 'mise exec dart pub login' && [ -f "$CREDENTIALS" ] && lacks "$out" 'is missing, so pub could publish nothing' && has "$out" 'CI failed on' && echo yes || echo no)" "$out $(cat "$RS_EVENTS")"
  rm -f "$CREDENTIALS"
  : >"$RS_EVENTS"
  out="$({ sleep 1; printf 'n\n'; sleep 2; } | in_terminal "$RS/login.sh" 2>&1 | tr -d '\r')"
  report 'and one declined is refused, with the command to run' \
    "$(has "$out" 'is missing, so pub could publish nothing' && lacks "$(cat "$RS_EVENTS")" 'pub login' && echo yes || echo no)" "$out"
  printf '%s\n' "cd '$REL' && PATH='$RS/bin':\"\$PATH\" bash scripts/release.sh '$NEXT' --credentials 2>&1; echo \"exit \$?\"" >"$RS/credentials.sh"
  rm -f "$CREDENTIALS"
  : >"$RS_EVENTS"
  out="$({ sleep 1; printf 'y\n'; sleep 2; } | in_terminal "$RS/credentials.sh" 2>&1 | tr -d '\r')"
  report '--credentials offers the login too, and passes once it is made, CI failed or not' \
    "$(has "$out" 'Log in now' && has "$(cat "$RS_EVENTS")" 'mise exec dart pub login' && has "$out" "pub.dev's login is on this machine" && has "$out" 'exit 0' && echo yes || echo no)" "$out $(cat "$RS_EVENTS")"
  printf '%s\n' "cd '$REL' && CLAUDECODE=1 PATH='$RS/bin':\"\$PATH\" bash scripts/release.sh '$NEXT' --credentials 2>&1; echo \"exit \$?\"" >"$RS/credentials-agent.sh"
  rm -f "$CREDENTIALS"
  : >"$RS_EVENTS"
  out="$({ sleep 1; printf 'y\n'; sleep 2; } | in_terminal "$RS/credentials-agent.sh" 2>&1 | tr -d '\r')"
  report "but never in an agent's shell, whatever terminal it has: the login is the person's" \
    "$(lacks "$out" 'Log in now' && lacks "$(cat "$RS_EVENTS")" 'pub login' && has "$out" 'Fix: mise exec -- dart pub login' && has "$out" 'exit 1' && echo yes || echo no)" "$out $(cat "$RS_EVENTS")"
  rm -f "$RS_STATE/ci"
  printf '{"accessToken":"a","refreshToken":"r"}\n' >"$CREDENTIALS"
else
  warn "script gives no terminal here, so the login offer is not tested: ${probe:-no script}"
fi

# --- scripts/release.sh: a release, its stops and its resumes ----------------------------------

echo
echo "scripts/release.sh: ci:local, the dry runs, the tag, its push, pub.dev in order, the mirror"
touch "$RS_STATE/no-simulator" "$RS_STATE/boot-fails"
: >"$RS_EVENTS"
out="$(release "$NEXT" --yes)"
rc=$?
report 'a simulator that does not boot stops the release after the disk check and before ci:local, naming the command that boots it' \
  "$([ $rc -eq 1 ] && has "$out" 'The iOS simulator iPhone 18 Pro did not boot' && has "$out" 'xcrun simctl boot TEST-DEVICE' \
    && [ "$(steps)" = 'mise run disk:check|simulator boots TEST-DEVICE|' ] && ! tagged_here "$NEXT" && [ ! -e "$REL/.git/mountaya/release/ci-local-$(G rev-parse HEAD)" ] \
    && [ ! -e "$REL/.git/mountaya/release.lock" ] && echo yes || echo no)" "exit $rc: $(steps) $out"
rm -f "$RS_STATE/no-simulator" "$RS_STATE/boot-fails"
touch "$RS_STATE/ci-local-fail"
: >"$RS_EVENTS"
out="$(release "$NEXT" --yes)"
rc=$?
report 'ci:local failing stops the release after the disk check and ci:local, before any dry run or tag' \
  "$([ $rc -eq 1 ] && has "$out" 'mise run ci:local failed' && [ "$(steps)" = 'mise run disk:check|mise run ci:local CI=true|' ] && ! tagged_here "$NEXT" && echo yes || echo no)" "exit $rc: $out $(steps)"
rm -f "$RS_STATE/ci-local-fail"

touch "$RS_STATE/dry-fail-mountaya_geo"
: >"$RS_EVENTS"
out="$(release "$NEXT" --yes)"
rc=$?
report 'a dry run pub refuses stops the release before the tag, a dry run warning on exact pins alone passing, and leaves no changelog copy' \
  "$([ $rc -eq 1 ] && has "$out" 'pub refuses packages/mountaya_geo' && has "$(steps)" 'dart dry-run mountaya_client tag-here=no|dart dry-run mountaya_geo' && ! tagged_here "$NEXT" && [ -z "$(G status --porcelain)" ] && echo yes || echo no)" "exit $rc: $out"
report 'ci:local passing is recorded for the commit' "$([ -f "$REL/.git/mountaya/release/ci-local-$(G rev-parse HEAD)" ] && echo yes || echo no)" "$(ls -la "$REL/.git/mountaya/release/" 2>&1)"
rm -f "$RS_STATE/dry-fail-mountaya_geo"

# A first run on the commit, ci:local included, with neither device running.
rm -rf "$REL/.git/mountaya/release"
touch "$RS_STATE/no-simulator" "$RS_STATE/no-emulator"
entire_main="$(git --git-dir="$RS/entire.git" rev-parse refs/heads/main)"
commits="$(G rev-list --count HEAD)"
: >"$RS_EVENTS"
out="$(release "$NEXT" --yes)"
rc=$?
expected="mise run disk:check|simulator boots TEST-DEVICE|emulator starts mountaya-api37|mise run ci:local CI=true|dart dry-run mountaya_client tag-here=no|dart dry-run mountaya_geo tag-here=no|dart dry-run mountaya_admin tag-here=no|flutter dry-run mountaya_navigation_flutter tag-here=no|flutter dry-run mountaya_elements_flutter tag-here=no|entire received refs/tags/v$NEXT|"
for package in $PACKAGES; do
  runner=dart
  case "$package" in *_flutter) runner=flutter ;; esac
  expected="${expected}$runner publish $package $NEXT entire-tag=yes changelog=yes|"
done
report 'a release runs the disk check, starts the simulator and the emulator, runs ci:local, the dry runs, the tag and its push, then publishes in pin order, each with its changelog, each listed before the next' \
  "$([ $rc -eq 0 ] && [ "$(steps)" = "$expected" ] && echo yes || echo no)" "exit $rc: got $(steps)
expected $expected
$out"
mirror_line="$(printf '%s\n' "$out" | grep -n 'The mirror holds' | cut -d: -f1)"
listed_line="$(printf '%s\n' "$out" | grep -n "lists mountaya_elements_flutter $NEXT\.\$" | cut -d: -f1)"
report 'then waits for the mirror, and ends naming what was released and where' \
  "$([ -n "$mirror_line" ] && [ -n "$listed_line" ] && [ "$mirror_line" -gt "$listed_line" ] && printf '%s\n' "$out" | tail -n 1 | grep -q "sdk-dart $NEXT is released: .*releases/tag/v$NEXT" && echo yes || echo no)" "$out"
report 'the tag is annotated, named sdk-dart <version>, noted with its CHANGELOG.md section verbatim' \
  "$([ "$(G cat-file -t "v$NEXT")" = tag ] && [ "$(G tag -l --format='%(contents:subject)' "v$NEXT")" = "sdk-dart $NEXT" ] && G tag -l --format='%(contents:body)' "v$NEXT" | grep -qx '### Performance' && G tag -l --format='%(contents:body)' "v$NEXT" | grep -qx -- '- A fix a consumer sees.' && echo yes || echo no)" "$(G tag -l --format='%(contents)' "v$NEXT")"
report 'it pushes no main and makes no commit' \
  "$([ "$(git --git-dir="$RS/entire.git" rev-parse refs/heads/main)" = "$entire_main" ] && lacks "$(cat "$RS_EVENTS")" 'refs/heads/main' && [ "$(G rev-list --count HEAD)" = "$commits" ] && echo yes || echo no)" "$(cat "$RS_EVENTS")"
report 'and leaves no changelog copy and no lock behind' "$([ -z "$(G status --porcelain)" ] && [ ! -e "$REL/.git/mountaya/release.lock" ] && echo yes || echo no)" "$(G status --porcelain)"

: >"$RS_EVENTS"
out="$(release "$NEXT" --yes)"
rc=$?
report 'run again once released, it runs nothing twice: no ci:local, no dry run, no push, no publish' \
  "$([ $rc -eq 0 ] && [ -z "$(steps)" ] && has "$out" "origin holds v$NEXT already" && has "$out" "lists mountaya_elements_flutter $NEXT already" && has "$out" "The mirror holds v$NEXT" && echo yes || echo no)" "exit $rc: $(steps) $out"

echo
echo "scripts/release.sh: run again after a stop past the tag, it publishes what pub.dev lacks"
NEXT2="$(bump "$NEXT" patch)"
ship_version "$NEXT2"
# The mirror held back from here on, so the tag reaches it only once the case lets it.
touch "$RS_STATE/mirror-held"
touch "$RS_STATE/publish-fail-mountaya_client"
out="$(release "$NEXT2" --yes)"
rc=$?
report 'a publish that fails after the tag push stops the release, the tag on Entire, nothing published' \
  "$([ $rc -eq 1 ] && has "$out" 'Publishing mountaya_client failed' && has "$out" "v$NEXT2 is on origin" && on_entire "$NEXT2" && [ -z "$(ls "$PUB"/*/"$NEXT2"* 2>/dev/null)" ] && echo yes || echo no)" "exit $rc: $out"
rm -f "$RS_STATE/publish-fail-mountaya_client"
touch "$RS_STATE/publish-fail-mountaya_admin"
: >"$RS_EVENTS"
out="$(release "$NEXT2" --yes)"
rc=$?
report 'run again, it skips ci:local and the push and publishes, stopping where pub.dev refuses mountaya_admin' \
  "$([ $rc -eq 1 ] && has "$out" "origin holds v$NEXT2 already" && has "$out" 'published so far: mountaya_client mountaya_geo' && lacks "$(steps)" 'mise run' && lacks "$(steps)" 'entire received' && echo yes || echo no)" "exit $rc: $(steps) $out"
rm -f "$RS_STATE/publish-fail-mountaya_admin"
: >"$RS_EVENTS"
out="$(release "$NEXT2" --yes)"
rc=$?
expected="dart dry-run mountaya_admin tag-here=yes|flutter dry-run mountaya_navigation_flutter tag-here=yes|flutter dry-run mountaya_elements_flutter tag-here=yes|"
expected="${expected}dart publish mountaya_admin $NEXT2 entire-tag=yes changelog=yes|flutter publish mountaya_navigation_flutter $NEXT2 entire-tag=yes changelog=yes|flutter publish mountaya_elements_flutter $NEXT2 entire-tag=yes changelog=yes|"
report 'run again, it dry-runs and publishes only the three pub.dev lacks, in order' \
  "$([ "$(steps)" = "$expected" ] && echo yes || echo no)" "exit $rc: $(steps) $out"
report 'a mirror.yml that has not mirrored the tag in time stops the release once everything is published' \
  "$([ $rc -eq 1 ] && has "$out" "mirror.yml has not mirrored v$NEXT2 after" && [ -e "$PUB/mountaya_elements_flutter/$NEXT2" ] && echo yes || echo no)" "exit $rc: $out"
rm -f "$RS_STATE/mirror-held"
git --git-dir="$RS/entire.git" push -q "$RS/mirror.git" 'refs/tags/*:refs/tags/*' 2>/dev/null
: >"$RS_EVENTS"
out="$(release "$NEXT2" --yes)"
rc=$?
report 'run again, it publishes nothing and waits for the mirror alone' \
  "$([ $rc -eq 0 ] && [ -z "$(steps)" ] && has "$out" 'Nothing to publish' && has "$out" "The mirror holds v$NEXT2" && echo yes || echo no)" "exit $rc: $(steps) $out"

echo
echo "scripts/release.sh: pub.dev creates four new packages for an account in a few minutes"
NEXT3="$(bump "$NEXT2" patch)"
ship_version "$NEXT3"
rm -rf "$PUB" "$RS_STATE/pub-created"
out="$(PACE=3 release "$NEXT3" --check)"
report 'where more than four packages are new, --check says the release paces them' \
  "$([ $? -eq 0 ] && has "$out" '5 of them are new to https://pub.invalid' && has "$out" 'pauses 3 seconds after every fourth new one' && echo yes || echo no)" "$out"
RS_PUB_WINDOW=2
out="$(PACE=3 release "$NEXT3" --yes)"
rc=$?
gap="$(awk 'NR == 4 { fourth = $1 } NR == 5 { print $1 - fourth }' "$RS_STATE/pub-created" 2>/dev/null)"
report 'and the release pauses before the fifth, saying so, then publishes all five' \
  "$([ $rc -eq 0 ] && [ "$(printf '%s\n' "$out" | grep -c 'is new too: pausing 3 seconds')" -eq 1 ] && [ -n "$gap" ] && [ "$gap" -ge 3 ] && [ -e "$PUB/mountaya_elements_flutter/$NEXT3" ] && echo yes || echo no)" "exit $rc, gap ${gap:-none}: $out"

NEXT4="$(bump "$NEXT3" patch)"
ship_version "$NEXT4"
rm -rf "$PUB" "$RS_STATE/pub-created"
RS_PUB_WINDOW=60
out="$(PACE=0 release "$NEXT4" --yes)"
rc=$?
report 'a refusal for too many new packages stops the release, saying to run it again in a few minutes' \
  "$([ $rc -eq 1 ] && has "$out" 'refused mountaya_elements_flutter for its rate limit' && has "$out" 'Run the release again in a few minutes' && [ -e "$PUB/mountaya_navigation_flutter/$NEXT4" ] && [ ! -d "$PUB/mountaya_elements_flutter" ] && echo yes || echo no)" "exit $rc: $out"
RS_PUB_WINDOW=1
: >"$RS_EVENTS"
out="$(PACE=0 release "$NEXT4" --yes)"
rc=$?
report 'and run again a few minutes later, it publishes the one pub.dev lacks alone' \
  "$([ $rc -eq 0 ] && [ "$(grep -c ' publish ' "$RS_EVENTS")" -eq 1 ] && has "$(steps)" "flutter publish mountaya_elements_flutter $NEXT4" && echo yes || echo no)" "exit $rc: $(steps) $out"

echo
echo "$PASS passed, $FAIL failed"
[ "$FAIL" -eq 0 ]
