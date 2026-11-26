#!/usr/bin/env bash
# USAGE-START
# Releases sdk-dart: one version of its five packages, published to pub.dev in the order their
# exact pins need, and the tag of this repository that names it (SPEC.md section 10).
#
#   mise run release <version> [--yes]
#   mise run release <version> --dry-run [--skip-gate]
#
# <version> is MAJOR.MINOR.PATCH, the version the five pubspecs name and pin one another at,
# newer than every `v*` tag and than every version pub.dev holds of each package. The release asks
# once, before it commits; --yes answers yes. The repository on Entire is the remote `origin`;
# RELEASE_ENTIRE_REMOTE names another. RELEASE_PUB_URL names another package repository than
# pub.dev to ask which versions it holds, such as a stand-in for a test. The mirror is
# https://github.com/mountaya/sdk-dart, which every pubspec names as its repository;
# RELEASE_MIRROR_URL names another to wait on.
#
# A release that stopped part-way, its tag made here at HEAD and not on Entire, is run again as it
# is: it publishes the packages pub.dev does not list yet, in order, then pushes.
#
# --dry-run touches no git and uploads nothing, and leaves no file changed: it runs every other
# check and the gate, then `pub publish --dry-run` in each package with the changelog lent to it.
# --skip-gate leaves the gate out of a dry run, and is refused without one.
# USAGE-END
#
# The preflight refuses, each refusal with what to do, and runs the gate only once nothing else
# refused, since it is the longest step: no git repository; a version that is not
# MAJOR.MINOR.PATCH, already tagged on Entire or here on another commit than HEAD, or not newer
# than the newest tag and than every version pub.dev holds of a package; a pubspec that does not
# name the version, or pins another of the five at another, or a `packageVersion` printed from
# another; a working tree with changes; a commit that is not `main` at the commit Entire's `main`
# is at, or no remote for Entire; a CHANGELOG.md with nothing to say for the version; a sibling
# checkout that is not clean at the commit siblings.lock pins; a licence text that differs from
# sdk-typescript's bytes, or no sdk-typescript beside this checkout to hold it to; a host that is
# not macOS; no iOS simulator or no Android emulator booted for the device tests; no pub.dev login
# on this machine; and a gate that fails: `mise run disk:check`, then `mise run ci` and
# `mise run test:device`.
#
# Then `pub publish --dry-run` runs in each package, the root's changelog lent to it as the release
# writes it, before anything is committed, so a package pub refuses stops the release there. Once
# it has said what it will do and been answered: `[Unreleased]` becomes the version's section with
# today's date, in a commit "version: Release v<version>" that holds that change alone,
# unless CHANGELOG.md holds the section already, and the annotated tag `v<version>` is made on it;
# the root's changelog is lent to each package, which pub.dev shows; mountaya_client, mountaya_geo,
# mountaya_admin, mountaya_navigation_flutter and mountaya_elements_flutter are published in that
# order, each waited on until pub.dev lists the version, since an exact pin is installable only
# then; `main` at that commit is pushed to Entire, then the tag, since Entire takes no atomic
# push; and the release waits until the mirror lists the tag, which the Depot workflow mirror.yml
# pushes there from Entire. The changelog copies are removed on any exit, since no package keeps
# one between releases.
set -euo pipefail

# shellcheck source=lib/common.sh
. "$(dirname "$0")/lib/common.sh"
answer_help "$@"
require_cmd awk "awk, which comes with the operating system"
require_cmd cmp "cmp, which comes with the operating system"
require_cmd curl "curl, which comes with the operating system"
require_cmd mise "mise: sh .agents/setup installs it"
require_pinned dart
require_pinned flutter

root="$(cd "$(dirname "$0")/.." && pwd -P)"
cd "$root"

version=""
yes=0
dry_run=0
skip_gate=0
while [ "$#" -gt 0 ]; do
  case "$1" in
    --yes) yes=1 ;;
    --dry-run) dry_run=1 ;;
    --skip-gate) skip_gate=1 ;;
    -*) die "\`$1\` is no option of the release." "bash scripts/release.sh --help" ;;
    *)
      [ -z "$version" ] || die "The release takes one version, and was given \`$version\` and \`$1\`." \
        "mise run release <version>, such as: mise run release 0.1.0"
      version="$1"
      ;;
  esac
  shift
done
[ -n "$version" ] || die "The release takes the version it releases." \
  "mise run release <version>, such as: mise run release 0.1.0"
if [ "$dry_run" -eq 0 ]; then
  [ "$skip_gate" -eq 0 ] || die "--skip-gate is for a dry run alone: a release is never made from a tree the gate did not pass." \
    "Run the release without --skip-gate, or the dry run with --dry-run."
  require_cmd git "git, which comes with Xcode's command line tools: xcode-select --install"
fi

entire="${RELEASE_ENTIRE_REMOTE:-origin}"
pub_url="${RELEASE_PUB_URL:-https://pub.dev}"
pub_url="${pub_url%/}"
# The public, read-only mirror on GitHub, which the Depot workflow mirror.yml pushes every push of
# `main` and every release tag to, from Entire. Nothing pushes to it by hand.
mirror="${RELEASE_MIRROR_URL:-https://github.com/mountaya/sdk-dart}"
mirror="${mirror%/}"
tag="v$version"
date="$(date -u +%Y-%m-%d)"
# The publishing order: each package's exact pins name only packages published before it, the
# pure packages before the Flutter ones.
packages="mountaya_client mountaya_geo mountaya_admin mountaya_navigation_flutter mountaya_elements_flutter"

# A repository at this root, before anything asks git about one.
if [ "$dry_run" -eq 0 ]; then
  toplevel="$(git rev-parse --show-toplevel 2>/dev/null || true)"
  if [ -z "$toplevel" ] || [ "$(cd "$toplevel" && pwd -P)" != "$root" ]; then
    die "$root is no git repository, so there is nothing to tag." \
      "Release from a clone of sdk-dart's repository on Entire: entire repo clone /et/mountaya/sdk-dart" \
      "Or rehearse everything but git and the publishing: mise run release $version --dry-run"
  fi
fi

refusals=()
refuse() {
  refusals+=("$1")
}

# The changelog copies lent to the packages, each removed on any exit: no package keeps one between
# releases.
lent=""
remove_lent() {
  local file
  for file in $lent; do
    rm -f "$file"
  done
  lent=""
}
trap remove_lent EXIT

# is_version <text>: MAJOR.MINOR.PATCH, each a number with no leading zero.
is_version() {
  printf '%s\n' "$1" | grep -Eq '^(0|[1-9][0-9]*)\.(0|[1-9][0-9]*)\.(0|[1-9][0-9]*)$'
}

# newer <a> <b>: whether version a comes after version b.
newer() {
  local a1 a2 a3 b1 b2 b3
  IFS=. read -r a1 a2 a3 <<<"$1"
  IFS=. read -r b1 b2 b3 <<<"$2"
  [ "$a1" -gt "$b1" ] && return 0
  [ "$a1" -lt "$b1" ] && return 1
  [ "$a2" -gt "$b2" ] && return 0
  [ "$a2" -lt "$b2" ] && return 1
  [ "$a3" -gt "$b3" ]
}

# unreleased_notes: the [Unreleased] section's text, its blank lines at either end left out.
unreleased_notes() {
  awk '
    /^## \[Unreleased\][[:space:]]*$/ { inside = 1; next }
    inside && /^## \[/ { exit }
    inside { lines[++n] = $0 }
    END {
      first = 1
      while (first <= n && lines[first] ~ /^[[:space:]]*$/) first++
      last = n
      while (last >= first && lines[last] ~ /^[[:space:]]*$/) last--
      for (i = first; i <= last; i++) print lines[i]
    }
  ' CHANGELOG.md
}

# released_section <version>: the heading of the version's own section where CHANGELOG.md holds
# one, as a release that stopped after its commit leaves it.
released_section() {
  local escaped
  escaped="$(printf '%s' "$1" | sed 's/\./\\./g')"
  grep -Ex "## \[$escaped\] - [0-9]{4}-[0-9]{2}-[0-9]{2}" CHANGELOG.md | sed -n 1p || true
}

# moved_changelog <version>: CHANGELOG.md as the release writes it, the notes under [Unreleased]
# moved to <version> and today's date; the file as it stands where it holds that section already.
moved_changelog() {
  if [ -n "$(released_section "$1")" ]; then
    cat CHANGELOG.md
    return 0
  fi
  awk -v version="$1" -v date="$date" '
    function emit(more,   first, last, i) {
      first = 1
      while (first <= n && lines[first] ~ /^[[:space:]]*$/) first++
      last = n
      while (last >= first && lines[last] ~ /^[[:space:]]*$/) last--
      print ""
      print "## [" version "] - " date
      print ""
      for (i = first; i <= last; i++) print lines[i]
      if (more) print ""
    }
    /^## \[Unreleased\][[:space:]]*$/ { print; inside = 1; next }
    inside && /^## \[/ { emit(1); inside = 0 }
    inside { lines[++n] = $0; next }
    { print }
    END { if (inside) emit(0) }
  ' CHANGELOG.md
}

# pub_versions <package>: the versions the package repository holds of a package, one a line,
# none where it holds the package at no version. It fails where the repository cannot be asked.
pub_versions() {
  local answer code
  answer="$(mktemp)"
  code="$(curl -sS -L --max-time 30 -o "$answer" -w '%{http_code}' \
    -H 'Accept: application/vnd.pub.v2+json' "$pub_url/api/packages/$1" 2>/dev/null || true)"
  case "$code" in
    200) tr ',' '\n' <"$answer" | sed -n 's/.*"version":"\([^"]*\)".*/\1/p' | sort -u ;;
    404) ;;
    *)
      rm -f "$answer"
      return 1
      ;;
  esac
  rm -f "$answer"
}

# pinned_pubspec <package>: the package's pubspec.yaml as the release needs it: the version, and
# every exact pin on another package of this repository, at <version>.
pinned_pubspec() {
  awk -v version="$version" -v packages=" $packages " '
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
  ' "packages/$1/pubspec.yaml"
}

# runner_of <package>: the pub a package is published with, flutter's for a Flutter package.
runner_of() {
  if grep -q '^  flutter:$' "packages/$1/pubspec.yaml"; then echo flutter; else echo dart; fi
}

# lend_changelog <package>: the root's changelog, as the release writes it for <version>, lent to a
# package that holds none, since pub.dev shows each package's own and pub asks it to name the
# version; removed on exit.
lend_changelog() {
  local file="packages/$1/CHANGELOG.md"
  [ ! -f "$file" ] || return 0
  moved_changelog "$version" >"$file"
  lent="$lent $file"
}

# publish_dry_run <package>: pub's own checks of a package, its changelog lent to it. pub warns on
# every exact pin, which SPEC.md section 10 asks for between the five packages, so a run whose
# every warning is such a pin passes; any other warning fails it.
publish_dry_run() {
  local directory="packages/$1" runner status=0 output warnings pins
  runner="$(runner_of "$1")"
  lend_changelog "$1"
  output="$(mktemp)"
  (cd "$directory" && "$runner" pub publish --dry-run) >"$output" 2>&1 || status=$?
  cat "$output"
  if [ "$status" -eq 65 ]; then
    warnings="$(sed -n 's/^Package has \([0-9][0-9]*\) warnings*\.$/\1/p' "$output" | head -n 1)"
    pins="$(grep -c '^\* Your dependency on "mountaya_[a-z_]*" should allow more than one version' "$output" || true)"
    if [ -n "$warnings" ] && [ "$warnings" = "$pins" ]; then
      info "pub warns on the exact pins between the packages alone, which the release train asks for."
      status=0
    fi
  fi
  rm -f "$output"
  return "$status"
}

# wait_listed <package>: polls the package repository until it lists <version>, for ten minutes.
wait_listed() {
  local tries=0 held
  while [ "$tries" -lt 60 ]; do
    if held="$(pub_versions "$1")" && printf '%s\n' "$held" | grep -qx "$version"; then
      return 0
    fi
    tries=$((tries + 1))
    sleep 10
  done
  return 1
}

# mirrored_tag: the object the mirror lists for the tag, nothing where it lists none or cannot be
# asked. A mirror asked over https never prompts for a login, so one it cannot read fails at once.
mirrored_tag() {
  GIT_TERMINAL_PROMPT=0 git ls-remote "$mirror" "refs/tags/$tag" 2>/dev/null | awk 'NR == 1 { print $1 }' || true
}

# gate <step> <command>...: one step of the gate, refused where it fails.
gate() {
  local step="$1"
  shift
  "$@" && return 0
  refuse "The gate failed at \`$step\`, so what would be released is not what passed.

  Fix: fix what it reported, commit, push, then run the release again."
  return 1
}

# A release that stopped part-way after its tag, run again: the tag here at HEAD, not on Entire.
resuming=0
if [ "$dry_run" -eq 0 ] && git rev-parse --quiet --verify "refs/tags/$tag" >/dev/null \
  && [ "$(git rev-parse "$tag^{commit}")" = "$(git rev-parse HEAD)" ]; then
  resuming=1
fi

# Entire, asked once for its `main` and the tag.
entire_known=0
entire_error=""
entire_main=""
entire_tag=""
if [ "$dry_run" -eq 0 ] && git remote get-url "$entire" >/dev/null 2>&1; then
  entire_known=1
  if answer="$(git ls-remote "$entire" refs/heads/main "refs/tags/$tag" 2>&1)"; then
    entire_main="$(printf '%s\n' "$answer" | awk '$2 == "refs/heads/main" { print $1 }')"
    entire_tag="$(printf '%s\n' "$answer" | awk -v ref="refs/tags/$tag" '$2 == ref { print $1 }')"
  else
    entire_error="$answer"
  fi
fi

# The packages to publish, in order, and those pub.dev lists at the version already, which a
# release run again after a stop skips.
to_publish="$packages"
listed_already=""

if ! is_version "$version"; then
  refuse "\`$version\` is no release version: a release is MAJOR.MINOR.PATCH, each a number with no
leading zero.

  Fix: run the release with a version such as 0.1.0."
else
  if [ "$dry_run" -eq 0 ]; then
    newest=""
    for existing in $(git tag --list 'v*'); do
      [ "$existing" != "$tag" ] || continue
      candidate="${existing#v}"
      is_version "$candidate" || continue
      if [ -z "$newest" ] || newer "$candidate" "$newest"; then
        newest="$candidate"
      fi
    done
    if [ -n "$entire_tag" ]; then
      refuse "\`$entire\` already holds $tag, so $version is released.

  Fix: release a version past $version."
    elif [ "$resuming" -eq 0 ] && git rev-parse --quiet --verify "refs/tags/$tag" >/dev/null; then
      refuse "$tag is already tagged here, on $(git rev-parse --short=12 "$tag^{commit}"), and this is $(git rev-parse --short=12 HEAD).

  Fix: where that release stopped part-way, check out \`main\` at $tag and run the release again: it
  publishes the packages $pub_url does not list yet, then pushes. Otherwise release a version past
  $version."
    elif [ -n "$newest" ] && ! newer "$version" "$newest"; then
      refuse "$version is not newer than v$newest, the newest tag, so a consumer asking for the newest
release would never get it.

  Fix: release a version past $newest."
    fi
  fi
  for package in $packages; do
    if ! held="$(pub_versions "$package")"; then
      refuse "$pub_url could not be asked which versions of $package it holds, and a version it holds
can never be published again.

  Fix: reach $pub_url, then run the release again."
      break
    fi
    for existing in $held; do
      is_version "$existing" || continue
      if [ "$existing" = "$version" ]; then
        if [ "$resuming" -eq 1 ]; then
          listed_already="${listed_already:+$listed_already }$package"
          continue
        fi
        refuse "$pub_url already holds $package $version, and a version is published once.

  Fix: release a version past $version."
        break 2
      elif newer "$existing" "$version"; then
        refuse "$pub_url holds $package $existing, newer than $version, so a consumer asking for the
newest release would never get this one.

  Fix: release a version past $existing."
        break 2
      fi
    done
  done
fi
if [ -n "$listed_already" ]; then
  to_publish=""
  for package in $packages; do
    case " $listed_already " in
      *" $package "*) ;;
      *) to_publish="${to_publish:+$to_publish }$package" ;;
    esac
  done
fi

# The version the five pubspecs name and pin one another at, moved in a commit of its own before
# the release, and `packageVersion`, which every request names the SDK by and which is printed
# from mountaya_client's.
for package in $packages; do
  pubspec="packages/$package/pubspec.yaml"
  if [ ! -f "$pubspec" ]; then
    refuse "$pubspec is missing, and the release publishes the five packages together.

  Fix: restore the package, then run the release again."
    continue
  fi
  is_version "$version" || continue
  written="$(mktemp)"
  pinned_pubspec "$package" >"$written"
  if ! cmp -s "$written" "$pubspec"; then
    refuse "$pubspec does not name $version, as its version and as every pin on another of the five
packages, and the release is $version:
$(diff -u "$pubspec" "$written" | sed -n '3,$p' | sed 's/^/    /' || true)

  Fix: write it as the lines above show, then print packageVersion again: mise run generate.
  Commit it, push, then run the release again."
  fi
  rm -f "$written"
done
package_version="packages/mountaya_client/lib/src/generated/package_version.dart"
stated="$(sed -n "s/^const core\.String packageVersion = '\([^']*\)';\$/\1/p" "$package_version" 2>/dev/null | sed -n 1p || true)"
if is_version "$version" && [ "$stated" != "$version" ]; then
  refuse "Every request names version ${stated:-none} (packageVersion, in $package_version), and the
release is $version, so the tag and what the requests say would part ways.

  Fix: print it again from mountaya_client's pubspec: mise run generate. Commit it, push, then run
  the release again."
fi

branch=""
if [ "$dry_run" -eq 0 ]; then
  if [ -n "$(git status --porcelain --untracked-files=normal)" ]; then
    refuse "The working tree holds changes no commit holds, so the tag would name a commit that is
not what passed the gate.

  Fix: commit or stash them (git status lists them), then run the release again."
  fi

  branch="$(git symbolic-ref --quiet --short HEAD || true)"
  if [ "$branch" != "main" ]; then
    refuse "The release stands on ${branch:-no branch}, and a release tags what is on \`main\`.

  Fix: check out \`main\` at the commit you mean to release, then run the release again."
  fi

  if [ "$entire_known" -eq 0 ]; then
    refuse "No remote named \`$entire\`, the repository on Entire, so neither \`main\` nor the tag would
reach anyone, the mirror included.

  Fix: git remote add $entire <the repository's address on Entire>, then run the release again."
  elif [ -n "$entire_error" ]; then
    refuse "Asking \`$entire\` for its \`main\` failed: $entire_error

  Fix: reach the remote, then run the release again."
  elif [ "$branch" = "main" ]; then
    head="$(git rev-parse HEAD)"
    # A release run again stands on its own commit, one past Entire's `main`, or on it.
    parent="$(git rev-parse --quiet --verify 'HEAD^' 2>/dev/null || true)"
    if [ -z "$entire_main" ]; then
      refuse "\`$entire\` holds no \`main\`, so the release would stand on a history nobody else has.

  Fix: git push $entire main, then run the release again."
    elif [ "$entire_main" != "$head" ] && { [ "$resuming" -eq 0 ] || [ "$entire_main" != "$parent" ]; }; then
      refuse "This commit (${head:0:12}) is not the one \`$entire\`'s \`main\` is at (${entire_main:0:12}).

  Fix: push \`main\`, or check out the commit \`$entire\` holds, then run the release again."
    fi
  fi
fi

if [ ! -f CHANGELOG.md ]; then
  refuse "CHANGELOG.md is missing, so the release would say nothing of what it carries.

  Fix: write CHANGELOG.md with an \`## [Unreleased]\` section holding the notes, commit it, then run
  the release again."
elif [ -z "$(released_section "$version")" ] && [ -z "$(unreleased_notes)" ]; then
  refuse "CHANGELOG.md has no section for $version: nothing is written under \`## [Unreleased]\`.

  Fix: write what $version carries under \`## [Unreleased]\`, commit it, then run the release again."
fi

# The siblings the gate reads beside this checkout, each clean at the commit siblings.lock pins, so
# the gate runs on what CI tested this commit against and pre-commit moves no pin in the release's
# commit.
if [ "$dry_run" -eq 0 ] && ! siblings="$(sh .agents/siblings at-pins 2>&1)"; then
  refuse "A sibling beside this checkout is not clean at the commit siblings.lock pins, so the gate
would not run on what CI tested this commit against:
$(printf '%s\n' "$siblings" | sed 's/^/  /')

  Fix: do what the lines above say for each (sh .agents/siblings status shows every pin beside its
  sibling), then run the release again."
fi

typescript="$(cd .. && pwd -P)/sdk-typescript"
for pair in "LICENSE.txt:LICENSE.txt" "LICENCE.fr.txt:LICENCE.fr.txt"; do
  source_name="${pair%%:*}"
  if [ ! -f "$typescript/$source_name" ]; then
    refuse "$typescript/$source_name is missing, so nothing holds the licence to the text the TypeScript
packages ship.

  Fix: clone sdk-typescript beside this repository, with: entire repo clone /et/mountaya/sdk-typescript,
  then run the release again."
    continue
  fi
  copies="$source_name"
  for package in $packages; do
    case "$source_name" in
      LICENSE.txt) copies="$copies packages/$package/LICENSE" ;;
      *) copies="$copies packages/$package/$source_name" ;;
    esac
  done
  for copy in $copies; do
    if [ ! -f "$copy" ] || ! cmp -s "$copy" "$typescript/$source_name"; then
      refuse "$copy differs from sdk-typescript's $source_name, and every package ships the TypeScript
packages' licence byte for byte.

  Fix: copy sdk-typescript's $source_name over it, commit it, then run the release again."
    fi
  done
done

gate=1
[ "$skip_gate" -eq 1 ] && gate=0
if [ "$gate" -eq 1 ]; then
  if [ "$(uname -s)" != "Darwin" ]; then
    refuse "This host is $(uname -s), and the gate builds the iOS side and runs the simulator's device
tests, which macOS alone runs.

  Fix: run the release on a Mac with the Xcode mise.toml's toolchain:check names."
  elif ! has_cmd xcrun || [ -z "$(xcrun simctl list devices booted 2>/dev/null | grep '(Booted)' || true)" ]; then
    refuse "No iOS simulator is booted, and the gate runs the device tests on one (mise run test:device).

  Fix: boot one: open -a Simulator, then run the release again."
  fi
  if ! has_cmd adb; then
    refuse "adb is not on PATH, so nothing can tell whether an emulator is running for the device tests.

  Fix: mise run android:packages, then run the release under mise: mise run release $version"
  elif [ -z "$(adb devices 2>/dev/null | awk 'NR > 1 && $2 == "device"')" ]; then
    refuse "No Android emulator is running, and the gate runs the device tests on one (mise run test:device).

  Fix: boot the AVD (mise run android:emulator creates it): emulator -avd mountaya-api37 -gpu host,
  then run the release again."
  fi
fi

# pub's login on this machine, read where `dart pub login` writes it, offline and never printed:
# the file, with the refresh token that keeps the login alive.
case "$(uname -s)" in
  Darwin) credentials="$HOME/Library/Application Support/dart/pub-credentials.json" ;;
  *) credentials="${XDG_CONFIG_HOME:-$HOME/.config}/dart/pub-credentials.json" ;;
esac
if [ "$dry_run" -eq 0 ]; then
  if [ ! -f "$credentials" ]; then
    refuse "No pub.dev login on this machine: $credentials is missing, so pub could publish nothing.

  Fix: dart pub login, as the person who publishes, then run the release again."
  elif ! grep -Eq '"refreshToken"[[:space:]]*:[[:space:]]*"[^"]+"' "$credentials"; then
    refuse "$credentials holds no refresh token, so pub's login cannot outlive its access token.

  Fix: dart pub logout, then dart pub login, then run the release again."
  fi
fi

if [ "${#refusals[@]}" -eq 0 ]; then
  if [ "$gate" -eq 0 ]; then
    warn "The gate is left out (--skip-gate): this dry run proves the packages alone."
  else
    info "Every check passed; running the gate (mise run disk:check, then mise run ci and mise run test:device)."
    # The disk check passes under CI without looking, so it runs on its own first.
    if gate "mise run disk:check" mise run disk:check \
      && gate "mise run ci" env CI=true mise run ci \
      && gate "mise run test:device" env CI=true mise run test:device; then
      ok "The gate passed."
    fi
  fi
fi

if [ "${#refusals[@]}" -gt 0 ]; then
  {
    echo ""
    echo "${PF_RED}${PF_BOLD}✗ The release of $version is refused.${PF_RESET}"
    for refusal in "${refusals[@]}"; do
      echo ""
      echo "$refusal"
    done
    echo ""
  } >&2
  exit 1
fi

# pub's own checks of every package still to publish, before anything is committed: a package pub
# refuses stops the release here, with nothing to undo.
for package in $to_publish; do
  info "pub publish --dry-run in packages/$package"
  publish_dry_run "$package" || die "pub refuses packages/$package as it stands, as the lines above say; nothing was committed, tagged, published or pushed." \
    "Fix what it reported, commit, push, then run the release again."
done
remove_lent

if [ "$dry_run" -eq 1 ]; then
  echo ""
  ok "The dry run of $version passed."
  echo "A release would now move [Unreleased] to $version, commit it, tag $tag, publish"
  echo "$packages in that order,"
  echo "push main and then $tag to $entire, and wait for $mirror to list $tag."
  exit 0
fi

entire_url="$(git remote get-url "$entire")"
section="$(released_section "$version")"
moved=1
[ -n "$section" ] || moved=0

# step <line> [<line>]: one numbered step of what the release does.
steps=0
step() {
  steps=$((steps + 1))
  echo "  $steps. $1"
  [ -z "${2:-}" ] || echo "     $2"
}

echo ""
echo "${PF_BOLD}The release of $version:${PF_RESET}"
if [ "$resuming" -eq 1 ]; then
  step "$tag is made here already, on $(git rev-parse --short=12 HEAD), with ${section#"## "}:" \
    "no commit and no tag; the release goes on from where it stopped."
elif [ "$moved" -eq 0 ]; then
  step "CHANGELOG.md: the notes under [Unreleased] become [$version] - $date."
  step "A commit on main, \"version: Release $tag\", holding that change and nothing else, and the" \
    "annotated tag $tag on it."
else
  step "CHANGELOG.md already holds ${section#"## "}, committed: nothing to move, and no commit;" \
    "the annotated tag $tag on this commit."
fi
if [ -n "$to_publish" ]; then
  step "pub.dev: $to_publish, published in that order, the changelog lent to each, each listed" \
    "before the next.${listed_already:+ $pub_url lists $listed_already at $version already.}"
else
  step "pub.dev: nothing to publish, since $pub_url lists all five at $version already."
fi
step "main at that commit, pushed to $entire ($entire_url), then $tag."
step "A wait, up to ten minutes, until the mirror, $mirror, lists $tag:" \
  "the Depot workflow mirror.yml pushes it there from $entire."
echo ""
if [ "$yes" -eq 0 ]; then
  [ -t 0 ] || die "The release asks before it commits, and nothing can answer here." \
    "Run it from a terminal, or pass --yes once you have read what it does."
  printf 'Release %s? [y/N] ' "$version"
  read -r answer
  case "$answer" in
    y | Y | yes | Yes) ;;
    *) die "The release of $version was not made: nothing was committed, tagged, published or pushed." ;;
  esac
fi

if [ "$resuming" -eq 0 ]; then
  if [ "$moved" -eq 0 ]; then
    moved_file="$(mktemp)"
    moved_changelog "$version" >"$moved_file"
    mv "$moved_file" CHANGELOG.md
    git add CHANGELOG.md
    if ! git commit --quiet -m "version: Release $tag"; then
      die "The commit \"version: Release $tag\" was stopped, by pre-commit as the lines above say: nothing was tagged, published or pushed, and CHANGELOG.md holds the moved notes, staged." \
        "Put CHANGELOG.md back as it was: git restore --staged --worktree CHANGELOG.md" \
        "Fix what pre-commit reported in a commit of its own, push it, then run the release again."
    fi
    ok "Committed CHANGELOG.md as \"version: Release $tag\"."
    section="## [$version] - $date"
  fi

  message="$(mktemp)"
  {
    echo "sdk-dart $version"
    echo ""
    awk -v heading="$section" '
      $0 == heading { inside = 1; next }
      inside && /^## \[/ { exit }
      inside { print }
    ' CHANGELOG.md | sed '/./,$!d'
  } >"$message"
  git tag --annotate --cleanup=verbatim "$tag" --file "$message"
  rm -f "$message"
  ok "Tagged $tag on $(git rev-parse --short=12 HEAD)."
fi

published=""
for package in $to_publish; do
  runner="$(runner_of "$package")"
  lend_changelog "$package"
  info "Publishing $package $version with $runner pub publish."
  if ! (cd "packages/$package" && "$runner" pub publish --force); then
    die "Publishing $package failed; published so far: ${published:-nothing}. The commit and $tag are made here, and nothing is pushed." \
      "Once $pub_url takes it, run the release again with $tag at HEAD: it publishes what $pub_url does not list yet, in order, then pushes."
  fi
  published="${published:+$published }$package"
  info "Waiting for $pub_url to list $package $version."
  wait_listed "$package" || die "$pub_url does not list $package $version after ten minutes, and the next package pins it exactly." \
    "Once it is listed, run the release again with $tag at HEAD: it publishes the packages after it, in order, then pushes."
  ok "$pub_url lists $package $version."
done
remove_lent

# Entire takes no atomic push, so main goes first and the tag after it: a tag on Entire then always
# names a commit its main holds, and a push that stops between the two leaves only the tag to push.
if ! git push "$entire" "HEAD:refs/heads/main"; then
  die "Pushing main to $entire failed; the five packages are on $pub_url, and the commit and the tag are made here." \
    "Once $entire is reachable: git push $entire HEAD:refs/heads/main && git push $entire refs/tags/$tag" \
    "Then wait for the mirror to list it: git ls-remote $mirror refs/tags/$tag"
fi
ok "Pushed main to $entire."
if ! git push "$entire" "refs/tags/$tag"; then
  die "Pushing $tag to $entire failed; the five packages are on $pub_url, main is pushed there, and the tag is made here alone." \
    "Once $entire is reachable: git push $entire refs/tags/$tag" \
    "Then wait for the mirror to list it: git ls-remote $mirror refs/tags/$tag"
fi
ok "Pushed $tag to $entire."

info "Waiting for the mirror, $mirror, to list $tag; mirror.yml pushes it there from $entire."
made="$(git rev-parse "refs/tags/$tag")"
listed=""
tries=0
while :; do
  listed="$(mirrored_tag)"
  [ -z "$listed" ] || break
  tries=$((tries + 1))
  [ "$tries" -lt 40 ] || break
  sleep 15
done
if [ -z "$listed" ]; then
  die "The mirror, $mirror, does not list $tag after ten minutes. The release itself is done: the five packages are on $pub_url, and main and $tag are on $entire." \
    "The Depot workflow mirror.yml pushes them to the mirror: depot ci run list shows its runs, and depot ci logs <run> the one for $tag." \
    "Once it has run, git ls-remote $mirror refs/tags/$tag lists the tag; the release is not run again."
elif [ "$listed" != "$made" ]; then
  die "The mirror, $mirror, lists a $tag other than this one (${listed:0:12}, where this release tagged ${made:0:12}). The release itself is done: the five packages are on $pub_url, and main and $tag are on $entire." \
    "Only mirror.yml writes to the mirror, and never by force: depot ci run list shows its runs, and depot ci logs <run> what it pushed."
fi
ok "The mirror lists $tag."

echo ""
ok "Released $version: $packages, on $pub_url."
echo "  Their source, which every pubspec names: $mirror"
