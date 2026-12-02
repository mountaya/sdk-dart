#!/usr/bin/env bash
# USAGE-START
# Writes a release of sdk-dart into its files: the version the five pubspecs name and pin one
# another at, the version the two plugins' podspecs and Android builds state, `packageVersion`
# printed again from mountaya_client's pubspec, and CHANGELOG.md's `[Unreleased]` notes moved under
# the version and today's date.
#
#   mise run version <X.Y.Z>
#   bash scripts/version.sh --check <X.Y.Z>
#
# It edits files alone, so an agent may run it, and run again it changes nothing. Commit what it
# wrote as "version: Release v<X.Y.Z>" and push main: `mise run release <X.Y.Z>` tags that commit,
# once CI passed on it. The four SDKs share one version, one step past the one online.
#
# --check writes nothing: it lists each file that states another version than <X.Y.Z>, with the
# lines the version would change, and exits 1 where one does. The release runs it.
# USAGE-END
set -euo pipefail

# shellcheck source=lib/common.sh
. "$(dirname "$0")/lib/common.sh"
# shellcheck source=lib/release.sh
. "$(dirname "$0")/lib/release.sh"
answer_help "$@"
require_pinned dart
require_pinned flutter

cd "$(dirname "$0")/.."

check=0
version=""
while [ "$#" -gt 0 ]; do
  case "$1" in
    --check) check=1 ;;
    -*) die "\`$1\` is no option of the version." "bash scripts/version.sh --help" ;;
    *)
      [ -z "$version" ] || die "The version takes one version, and was given \`$version\` and \`$1\`." "mise run version <X.Y.Z>, such as: mise run version 0.2.0"
      version="$1"
      ;;
  esac
  shift
done
release_is_version "$version" || die "\`$version\` is no release version: a release is MAJOR.MINOR.PATCH, each a number with no leading zero." \
  "mise run version <X.Y.Z>, such as: mise run version 0.2.0"

# The publishing order, which is also every package the version is written into.
packages="mountaya_client mountaya_geo mountaya_admin mountaya_navigation_flutter mountaya_elements_flutter"
package_version="packages/mountaya_client/lib/src/generated/package_version.dart"

[ "$check" -eq 1 ] || release_notes_ready CHANGELOG.md "$version"
for package in $packages; do
  [ -f "packages/$package/pubspec.yaml" ] || die "packages/$package/pubspec.yaml is missing, and the five packages are released together." \
    "Restore the package, then run this again."
done

# The files that state another version, with the lines that would change, which --check lists.
differs=""
differ() {
  differs="$differs  $1
$2
"
}

# rewrite <file> <awk program>: the file as the program prints it, given the version, the packages
# and a single quote as q, written only where that differs (release_write, in lib/release.sh), so a
# second run leaves every file as it found it. Under --check, a file that would change is listed
# instead.
rewrite() {
  local file="$1" written
  written="$(mktemp)"
  awk -v version="$version" -v packages=" $packages " -v q="'" "$2" "$file" >"$written"
  if [ "$check" -eq 0 ]; then
    release_write "$file" "$written"
    return 0
  fi
  cmp -s "$written" "$file" \
    || differ "$file" "$(diff "$file" "$written" | sed -n 's/^\([<>]\) /    \1 /p' | sed 's/^    </    -/; s/^    >/    +/' || true)"
  rm -f "$written"
}

# Each pubspec's own version, and every exact pin it holds on another of the five, at the version.
pubspec_program='
  /^version:[[:space:]]/ && !done { print "version: " version; done = 1; next }
  /^[[:space:]]+mountaya_[a-z_]+:[[:space:]]+[0-9]/ {
    name = $1; sub(":", "", name)
    if (index(packages, " " name " ") > 0) {
      match($0, /^[[:space:]]+/)
      print substr($0, 1, RLENGTH) name ": " version
      next
    }
  }
  { print }
'
# A plugin's iOS side, s.version = '<version>' in its podspec, and its Android side,
# version = "<version>" in its build.gradle.kts, each the first such line, its spacing kept.
podspec_program='
  !done && match($0, /^[[:space:]]*s\.version[[:space:]]*=[[:space:]]*/) && substr($0, RLENGTH + 1, 1) == q {
    print substr($0, 1, RLENGTH) q version q; done = 1; next
  }
  { print }
'
gradle_program='
  !done && /^version[[:space:]]*=[[:space:]]*"[^"]*"[[:space:]]*$/ { print "version = \"" version "\""; done = 1; next }
  { print }
'
for package in $packages; do
  rewrite "packages/$package/pubspec.yaml" "$pubspec_program"
  [ ! -f "packages/$package/ios/$package.podspec" ] || rewrite "packages/$package/ios/$package.podspec" "$podspec_program"
  [ ! -f "packages/$package/android/build.gradle.kts" ] || rewrite "packages/$package/android/build.gradle.kts" "$gradle_program"
done

if [ "$check" -eq 1 ]; then
  release_dated CHANGELOG.md "$version" 2>/dev/null || differ CHANGELOG.md "    no section \`## [$version] - YYYY-MM-DD\`"
  stated="$(sed -n "s/^const core\.String packageVersion = '\([^']*\)';\$/\1/p" "$package_version" 2>/dev/null | sed -n 1p || true)"
  [ "$stated" = "$version" ] || differ "$package_version" "    packageVersion is ${stated:-not stated}"
  [ -n "$differs" ] || exit 0
  printf '%s' "$differs"
  exit 1
fi

release_rewrite CHANGELOG.md release_date_unreleased CHANGELOG.md "$version"

# The printer runs on the workspace's packages, at the versions pubspec.lock pins: fetched from pub's
# cache where it holds them, else from pub.dev, so an emptied ~/.pub-cache costs a download and
# nothing else. The root is a pub workspace with Flutter members, so flutter's pub fetches. Quiet,
# unless both fetches fail, and then what pub said is shown.
fetched="$(mktemp)"
if ! flutter pub get --enforce-lockfile --offline >"$fetched" 2>&1 && ! flutter pub get --enforce-lockfile >"$fetched" 2>&1; then
  cat "$fetched" >&2
  rm -f "$fetched"
  die "pub fetched none of the packages pubspec.lock pins, from its cache or from pub.dev, as the lines above say, so the printer cannot run: the pubspecs and CHANGELOG.md name $version already." \
    "Reach pub.dev, then run this again: mise run version $version"
fi
rm -f "$fetched"

# packageVersion is printed from mountaya_client's pubspec with the rest of the client's surface,
# from the contract checkout the siblings sit at; the printer writes only the files that differ.
dart run tool/generate.dart >/dev/null || die "The printer did not print packageVersion again, as the lines above say: the pubspecs and CHANGELOG.md name $version already." \
  "Fix what it reported, then run this again: mise run version $version"

ok "sdk-dart is $version in the five pubspecs and their pins, the plugins' podspecs and Android builds, packageVersion and CHANGELOG.md."
echo "Commit it as \"version: Release v$version\", push main, then, once CI passed: mise run release $version"
