#!/usr/bin/env bash
# USAGE-START
# Releases sdk-dart: the annotated tag v<X.Y.Z> on the commit CI passed, pushed to the repository on
# Entire, then its five packages published to pub.dev in the order their exact pins need, then the
# wait for the public mirror on GitHub, where mirror.yml makes its GitHub Release (SPEC.md
# section 10).
#
#   mise run release <X.Y.Z> [--yes]
#   mise run release <X.Y.Z> --check
#   mise run release <X.Y.Z> --credentials
#
# A release is three steps, the first two yours or the workspace release's (`mise run release` in
# ../platform): `mise run version <X.Y.Z>` writes the version into the files; you commit them as
# "version: Release v<X.Y.Z>" and push main, which runs CI; then this, once CI finished green on
# that commit. It makes no commit and pushes no main. It runs from `main`, clean, at the commit
# Entire's `main` is at, and asks before it does anything; --yes answers yes. --check runs every
# check, says what a release would do, and changes nothing. --credentials checks pub.dev's login
# alone, offering `mise exec -- dart pub login` where a terminal is attached, and nothing else: the
# workspace's release asks it first, before it waits on CI.
#
# Run again after a stop, it resumes from what the remotes and pub.dev hold: mise run ci:local is
# not run again on a commit it passed on, a tag made here or on Entire is kept, and a package
# pub.dev lists at the version is not published again.
#
# The repository on Entire is the remote `origin`; RELEASE_ENTIRE_REMOTE names another,
# RELEASE_MIRROR_URL another mirror and RELEASE_PUB_URL another package repository than pub.dev,
# such as stand-ins for a test. RELEASE_WAIT_SECONDS (600) bounds each wait, for pub.dev to list a
# package and for the mirror to list the tag, asking every RELEASE_POLL_SECONDS (15), and
# RELEASE_PACE_SECONDS (300) is the pause after every fourth package new to pub.dev.
# USAGE-END
#
# The checks refuse, every refusal told together with what to do, before anything happens: what
# release_checks refuses (a dirty tree, a branch other than `main`, a HEAD other than Entire's
# `main`, a tag already made elsewhere, a version not past every `v*` tag, a commit CI did not
# finish green on); a file that states another version than the release, as
# `bash scripts/version.sh --check` lists them, CHANGELOG.md's dated section among them; a sibling
# checkout not clean at the commit siblings.lock pins; a licence text that differs from
# sdk-typescript's bytes; pub.dev holding a package at the version where no tag here names it, or at
# a newer one; no pub.dev login on this machine, where a package is left to publish; and, where
# mise run ci:local has not passed on this commit yet, a host other than macOS, or no iOS simulator
# booted, or no Android emulator running.
#
# Then, once answered: `mise run disk:check` and `CI=true mise run ci:local`, unless ci:local passed
# here on this commit already; `pub publish --dry-run` in each package pub.dev lacks, the root's
# changelog lent to it, so a package pub refuses stops the release before the tag; the annotated tag
# v<X.Y.Z>, noted with the version's CHANGELOG.md section; the tag alone pushed to Entire; each
# package pub.dev does not list at the version published in order, mountaya_client, mountaya_geo,
# mountaya_admin, mountaya_navigation_flutter and mountaya_elements_flutter, each waited on until
# pub.dev lists it, since the next one pins it exactly; and the wait for the mirror. pub.dev creates
# no more than four new packages for an account in a few minutes, so the release pauses after every
# fourth new one, and a refusal for that reason stops it until a few minutes have passed. The
# changelog copies are removed on any exit, since no package keeps one between releases.
set -euo pipefail

# shellcheck source=lib/common.sh
. "$(dirname "$0")/lib/common.sh"
# shellcheck source=lib/release.sh
. "$(dirname "$0")/lib/release.sh"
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
check=0
credentials_only=0
while [ "$#" -gt 0 ]; do
  case "$1" in
    --yes) yes=1 ;;
    --check) check=1 ;;
    --credentials) credentials_only=1 ;;
    --dry-run | --skip-gate)
      die "\`$1\` is no option of the release any more: --check runs every check and changes nothing, and CI finished green on the commit stands for the gate." \
        "mise run release <X.Y.Z> --check"
      ;;
    -*) die "\`$1\` is no option of the release." "bash scripts/release.sh --help" ;;
    *)
      [ -z "$version" ] || die "The release takes one version, and was given \`$version\` and \`$1\`." "mise run release <X.Y.Z>"
      version="$1"
      ;;
  esac
  shift
done
[ -n "$version" ] || die "The release takes the version it releases." "mise run release <X.Y.Z>, such as: mise run release 0.2.0"

entire="${RELEASE_ENTIRE_REMOTE:-origin}"
pub_url="$(printf '%s' "${RELEASE_PUB_URL:-https://pub.dev}" | sed 's#/$##')"
wait_limit="${RELEASE_WAIT_SECONDS:-600}"
poll="${RELEASE_POLL_SECONDS:-15}"
pace="${RELEASE_PACE_SECONDS:-300}"
tag="v$version"
# The publishing order: each package's exact pins name only packages published before it, the
# pure packages before the Flutter ones.
packages="mountaya_client mountaya_geo mountaya_admin mountaya_navigation_flutter mountaya_elements_flutter"
# pub.dev creates no more than this many new packages for one account in a few minutes.
new_burst=4

# pub_versions <package>: the versions pub.dev holds of a package, in $pub_held, and whether it knows
# no such package, in $pub_new (1 where it answers 404). It fails where pub.dev cannot be asked.
pub_versions() {
  local answer code
  pub_held=""
  pub_new=0
  answer="$(mktemp)"
  code="$(curl -sS -L --max-time 30 -o "$answer" -w '%{http_code}' -H 'Accept: application/vnd.pub.v2+json' \
    -H 'Cache-Control: no-cache' "$pub_url/api/packages/$1" 2>/dev/null || true)"
  case "$code" in
    200) pub_held="$(tr ',' '\n' <"$answer" | sed -n 's/.*"version":"\([^"]*\)".*/\1/p' | sort -u | tr '\n' ' ')" ;;
    404) pub_new=1 ;;
    *)
      rm -f "$answer"
      return 1
      ;;
  esac
  rm -f "$answer"
}

# pub_listed <package>: whether pub.dev lists the package at the version, read from the one address
# it never caches (`no-store`): 0 where it does, 1 where it does not, 2 where it cannot be asked.
pub_listed() {
  local code
  code="$(curl -sS -L --max-time 30 -o /dev/null -w '%{http_code}' -H 'Accept: application/vnd.pub.v2+json' \
    -H 'Cache-Control: no-cache' "$pub_url/api/packages/$1/versions/$version" 2>/dev/null || true)"
  case "$code" in
    200) return 0 ;;
    404) return 1 ;;
    *) return 2 ;;
  esac
}

# runner_of <package>: the pub a package is published with, flutter's for a Flutter package.
runner_of() {
  if grep -q '^  flutter:$' "packages/$1/pubspec.yaml"; then echo flutter; else echo dart; fi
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

# lend_changelog <package>: the root's changelog, which names the version's dated section, lent to
# a package that holds none, since pub.dev shows each package's own and pub asks it to name the
# version; removed on exit.
lend_changelog() {
  local file="packages/$1/CHANGELOG.md"
  [ ! -f "$file" ] || return 0
  cp CHANGELOG.md "$file"
  lent="$lent $file"
}

# publish_dry_run <package>: pub's own checks of a package, its changelog lent to it. pub warns on
# every exact pin, which SPEC.md section 10 asks for between the five packages, so a run whose
# every warning is such a pin passes; any other warning fails it.
publish_dry_run() {
  local runner status=0 output warnings pins
  runner="$(runner_of "$1")"
  lend_changelog "$1"
  output="$(mktemp)"
  (cd "packages/$1" && "$runner" pub publish --dry-run) >"$output" 2>&1 || status=$?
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

# wait_listed <package>: polls pub.dev until it lists the package at the version, for
# RELEASE_WAIT_SECONDS at most.
wait_listed() {
  local waited=0
  while :; do
    pub_listed "$1" && return 0
    [ "$waited" -lt "$wait_limit" ] || return 1
    sleep "$poll"
    waited=$((waited + poll))
  done
}

# pub's login on this machine, read where `dart pub login` writes it, offline and never printed: the
# file, with the refresh token that keeps the login alive.
case "$(uname -s)" in
  Darwin) credentials="$HOME/Library/Application Support/dart/pub-credentials.json" ;;
  *) credentials="${XDG_CONFIG_HOME:-$HOME/.config}/dart/pub-credentials.json" ;;
esac
logged_in() { [ -f "$credentials" ] && grep -Eq '"refreshToken"[[:space:]]*:[[:space:]]*"[^"]+"' "$credentials"; }

# check_login <offer>: refuses where pub has no login here; where <offer> is 1 and a terminal is
# attached, it offers to log in first, never in an agent's shell (Claude Code sets CLAUDECODE in
# every shell it starts), since the login is the person's.
check_login() {
  local answer
  logged_in && return 0
  if [ "$1" -eq 1 ] && [ -t 0 ] && [ -z "${CLAUDECODE:-}" ]; then
    printf 'No pub.dev login on this machine. Log in now, as the person who publishes (mise exec -- dart pub login)? [y/N] '
    read -r answer || answer=""
    case "$answer" in
      y | Y | yes | Yes) mise exec -- dart pub login || true ;;
    esac
  fi
  if [ ! -f "$credentials" ]; then
    release_refuse "No pub.dev login on this machine: $credentials is missing, so pub could publish nothing.

  Fix: mise exec -- dart pub login, as the person who publishes, then run the release again."
  elif ! logged_in; then
    release_refuse "$credentials holds no refresh token, so pub's login cannot outlive its access token.

  Fix: mise exec -- dart pub logout, then mise exec -- dart pub login, then run the release again."
  fi
}

# --credentials: the login alone, which the workspace's release asks first, before it waits on CI
# and runs any suite.
if [ "$credentials_only" -eq 1 ]; then
  check_login 1
  release_refused "sdk-dart $version"
  ok "pub.dev's login is on this machine, with its refresh token: nothing else was checked."
  exit 0
fi

release_checks "$entire" "$version"

# A release that stopped part-way after its tag, run again: release_checks has refused a tag here on
# another commit, so a tag here is on this one.
resuming=0
here_tag="$(git rev-parse -q --verify "refs/tags/$tag" 2>/dev/null || true)"
[ -z "$here_tag" ] || resuming=1
entire_tag="$(release_remote_tag "$entire" "$tag")"

# Every file that states the version, as `mise run version` writes them, CHANGELOG.md's dated
# section among them.
if release_is_version "$version" && ! stated="$(bash scripts/version.sh --check "$version" 2>&1)"; then
  release_refuse "A file states another version than $version, so the tag and what pub.dev and every request say
would part ways:
$stated

  Fix: mise run version $version, commit it as \"version: Release $tag\", push main, then run the
  release again once CI passed."
fi

# The siblings beside this checkout, each clean at the commit siblings.lock pins, so ci:local runs
# on what CI tested this commit against.
if ! siblings="$(sh .agents/siblings at-pins 2>&1)"; then
  release_refuse "A sibling beside this checkout is not clean at the commit siblings.lock pins, so ci:local would
not run on what CI tested this commit against:
$(printf '%s\n' "$siblings" | sed 's/^/  /')

  Fix: do what the lines above say for each (sh .agents/siblings status shows every pin beside its
  sibling), then run the release again."
fi

typescript="$(cd .. && pwd -P)/sdk-typescript"
for source_name in LICENSE.txt LICENCE.fr.txt; do
  if [ ! -f "$typescript/$source_name" ]; then
    release_refuse "$typescript/$source_name is missing, so nothing holds the licence to the text the TypeScript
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
      release_refuse "$copy differs from sdk-typescript's $source_name, and every package ships the TypeScript
packages' licence byte for byte.

  Fix: copy sdk-typescript's $source_name over it, commit it, push main, then run the release again
  once CI passed."
    fi
  done
done

# What pub.dev holds: a version is published once, and none may be newer than the release. A
# package it lists at the version already, read without its cache, is one a release that stopped
# part-way published, which it skips.
to_publish=""
listed_already=""
new_packages=""
if release_is_version "$version"; then
  for package in $packages; do
    listed=0
    pub_listed "$package" || listed=$?
    if [ "$listed" -eq 2 ] || ! pub_versions "$package"; then
      release_refuse "$pub_url could not be asked which versions of $package it holds, and a version it holds
can never be published again.

  Fix: reach $pub_url, then run the release again."
      to_publish=""
      break
    fi
    [ "$pub_new" -eq 0 ] || new_packages="${new_packages:+$new_packages }$package"
    for existing in $pub_held; do
      release_is_version "$existing" || continue
      if [ "$existing" != "$version" ] && release_newer "$existing" "$version"; then
        release_refuse "$pub_url holds $package $existing, newer than $version, so a consumer asking for the newest
release would never get this one.

  Fix: release a version past $existing."
      fi
    done
    if [ "$listed" -eq 0 ]; then
      if [ "$resuming" -eq 0 ]; then
        release_refuse "$pub_url holds $package $version, and no $tag here names this commit, so $version was
published from elsewhere: a version is published once.

  Fix: release a version past $version."
      fi
      listed_already="${listed_already:+$listed_already }$package"
    else
      to_publish="${to_publish:+$to_publish }$package"
    fi
  done
fi

# The login, asked for only while a package is left to publish; where a terminal is attached and
# --check is not given, the release offers to log in.
if [ -n "$to_publish" ]; then
  if [ "$check" -eq 1 ]; then check_login 0; else check_login 1; fi
fi

# The devices and the Xcode ci:local runs on, asked for only where it has not passed on this commit.
ci_local_done=0
if release_ran ci-local "$release_head"; then
  ci_local_done=1
else
  if [ "$(uname -s)" != Darwin ]; then
    release_refuse "This host is $(uname -s), and mise run ci:local builds the iOS side and runs the simulator's
device tests, which macOS alone runs.

  Fix: run the release on a Mac with the Xcode mise.toml's toolchain:check names."
  elif ! has_cmd xcrun || [ -z "$(xcrun simctl list devices booted 2>/dev/null | grep '(Booted)' || true)" ]; then
    release_refuse "No iOS simulator is booted, and mise run ci:local runs the device tests on one.

  Fix: boot one (open -a Simulator), then run the release again."
  fi
  if ! has_cmd adb; then
    release_refuse "adb is not on PATH, so nothing can tell whether an emulator is running for the device tests.

  Fix: mise run android:packages, then run the release under mise: mise run release $version"
  elif [ -z "$(adb devices 2>/dev/null | awk 'NR > 1 && $2 == "device"')" ]; then
    release_refuse "No Android emulator is running, and mise run ci:local runs the device tests on one.

  Fix: boot the AVD (mise run android:emulator creates it): emulator -avd mountaya-api37 -gpu host,
  then run the release again."
  fi
fi

release_refused "sdk-dart $version"

short="$(git rev-parse --short=12 HEAD)"
new_count=0
for package in $to_publish; do
  case " $new_packages " in *" $package "*) new_count=$((new_count + 1)) ;; esac
done
echo ""
echo "${PF_BOLD}The release of sdk-dart $version:${PF_RESET}"
if [ "$ci_local_done" -eq 1 ]; then
  echo "  1. mise run ci:local passed on $short already: it is not run again."
else
  echo "  1. mise run disk:check, then mise run ci:local on $short: the iOS build and size check and the"
  echo "     device tests, the part of the gate CI never runs."
fi
if [ -n "$to_publish" ]; then
  echo "  2. pub publish --dry-run in each package pub.dev lacks, the changelog lent to it."
else
  echo "  2. No dry run: pub.dev lists every package at $version already."
fi
if [ "$resuming" -eq 1 ]; then
  echo "  3. $tag is tagged here already, on $short: it is kept."
else
  echo "  3. The annotated tag $tag on $short, noted with CHANGELOG.md's $version section."
fi
if [ -n "$entire_tag" ]; then
  echo "  4. $entire holds $tag already."
else
  echo "  4. $tag pushed alone to $entire ($(git remote get-url "$entire")): main is there already."
fi
if [ -n "$to_publish" ]; then
  echo "  5. Published to $pub_url in this order, each listed there before the next:"
  echo "     $to_publish."
  [ -z "$listed_already" ] || echo "     It lists $listed_already at $version already."
  if [ "$new_count" -gt "$new_burst" ]; then
    echo "     $new_count of them are new to $pub_url, which creates $new_burst new packages for an account in a few"
    echo "     minutes: the release pauses $pace seconds after every fourth new one."
  fi
else
  echo "  5. Nothing to publish: $pub_url lists all five at $version already."
fi
echo "  6. A wait until the mirror, $RELEASE_MIRROR, lists $tag: mirror.yml pushes it and makes its"
echo "     GitHub Release."
echo ""
if [ "$check" -eq 1 ]; then
  ok "Every check passed: nothing was run, tagged, pushed or published."
  exit 0
fi
release_confirm "sdk-dart $version" "$yes"

release_lock
# release_lock's trap removes the lock on exit; the changelog copies go with it.
trap 'remove_lent; rm -f "$RELEASE_LOCK"' EXIT

if [ "$ci_local_done" -eq 1 ]; then
  ok "mise run ci:local passed on $short already."
else
  # The disk check passes under CI without looking, so it runs on its own first.
  info "mise run disk:check, then mise run ci:local on $short."
  mise run disk:check || die "The disk check refused, as the lines above say: nothing was tagged, pushed or published." \
    "Make the room it asks for, then run the release again."
  CI=true mise run ci:local || die "mise run ci:local failed on $short, as the lines above say: nothing was tagged, pushed or published." \
    "Where the commit is at fault, fix it in a commit of its own, push it, then release that commit once CI passed on it." \
    "Where the machine was (a device that went away, a test that passes on a second run), run the release again."
  release_record ci-local "$release_head"
  ok "mise run ci:local passed on $short."
fi

# pub's own checks of every package still to publish, before the tag: a package pub refuses stops
# the release here, with nothing to undo.
for package in $to_publish; do
  info "pub publish --dry-run in packages/$package"
  publish_dry_run "$package" || die "pub refuses packages/$package as it stands, as the lines above say: nothing was tagged, pushed or published." \
    "Fix what it reported in a commit of its own, push it, then release that commit once CI passed on it."
done
remove_lent

notes="$(mktemp)"
release_notes CHANGELOG.md "$version" >"$notes"
release_tag "$tag" "sdk-dart $version" "$notes"
rm -f "$notes"
release_push_tag "$entire" "$tag"

# Each package pub.dev does not list at the version, asked again here without its cache, in order.
published=""
new_made=0
for package in $packages; do
  listed=0
  pub_listed "$package" || listed=$?
  if [ "$listed" -eq 0 ]; then
    ok "$pub_url lists $package $version already."
    continue
  fi
  [ "$listed" -eq 1 ] || die "$pub_url could not be asked whether it lists $package $version; published so far: ${published:-nothing}. $tag is on $entire." \
    "Once $pub_url is reachable, run the release again: it publishes what $pub_url lacks, in order, then waits for the mirror."
  case " $new_packages " in
    *" $package "*)
      if [ "$new_made" -gt 0 ] && [ $((new_made % new_burst)) -eq 0 ]; then
        info "$pub_url creates $new_burst new packages for an account in a few minutes, and $package is new too: pausing $pace seconds."
        sleep "$pace"
      fi
      new_made=$((new_made + 1))
      ;;
  esac
  runner="$(runner_of "$package")"
  lend_changelog "$package"
  info "Publishing $package $version with $runner pub publish."
  output="$(mktemp)"
  status=0
  (cd "packages/$package" && "$runner" pub publish --force) 2>&1 | tee "$output" || status=$?
  if [ "$status" -ne 0 ]; then
    if grep -Eiq 'rate limit|in the last few minutes' "$output"; then
      rm -f "$output"
      die "$pub_url refused $package for its rate limit, as the lines above say (it creates no more than $new_burst new packages for an account in a few minutes); published so far: ${published:-nothing}. $tag is on $entire." \
        "Run the release again in a few minutes: it publishes what $pub_url lacks, in order, then waits for the mirror."
    fi
    rm -f "$output"
    die "Publishing $package failed, as the lines above say; published so far: ${published:-nothing}. $tag is on $entire." \
      "Once what it reported is fixed outside the repository (the login, $pub_url), run the release again: it publishes what $pub_url lacks, in order, then waits for the mirror." \
      "Where the package itself is at fault, it cannot change under $tag: release a version past $version."
  fi
  rm -f "$output"
  published="${published:+$published }$package"
  info "Waiting for $pub_url to list $package $version."
  wait_listed "$package" || die "$pub_url does not list $package $version after $wait_limit seconds, and the next package pins it exactly." \
    "Once it is listed, run the release again: it publishes the packages after it, in order, then waits for the mirror."
  ok "$pub_url lists $package $version."
done
remove_lent

release_wait_mirror "$tag"
echo ""
ok "sdk-dart $version is released: $packages, on $pub_url; $RELEASE_MIRROR/releases/tag/$tag"
