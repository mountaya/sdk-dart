#!/usr/bin/env bash
# USAGE-START
# Refuses to run the gate on a toolchain other than the one mise.toml names.
#
#   bash scripts/check-toolchain.sh <xcode version>
#
# mise installs the Flutter SDK, the JDK and the Android SDK's tools it pins, and Flutter picks a
# JDK of its own accord: JAVA_HOME where it is set, else the directory `flutter config --jdk-dir`
# names, else Android Studio's. So the JDK Flutter reports is compared with the `java` pin, read
# from mise.toml. On macOS the iOS builds go through Xcode, which mise cannot install, so the
# version `mise run toolchain:check` passes is asserted instead. A gate that passed on another
# toolchain says nothing about this one.
# USAGE-END
set -euo pipefail

# shellcheck source=lib/common.sh
. "$(dirname "$0")/lib/common.sh"
answer_help "$@"
require_pinned flutter
require_pinned java

xcode_version="${1:-}"
[ -n "$xcode_version" ] || die "The toolchain check takes the Xcode version mise.toml names." "bash scripts/check-toolchain.sh --help"

cd "$(dirname "$0")/.."

flutter_pin="$(sed -n 's/^flutter = "\([^"]*\)".*/\1/p' mise.toml | head -n 1)"
java_pin="$(sed -n 's/^java = "\([^"]*\)".*/\1/p' mise.toml | head -n 1)"
[ -n "$flutter_pin" ] && [ -n "$java_pin" ] || die "mise.toml pins no flutter or no java."

reported_flutter="$(flutter --version --machine 2>/dev/null | sed -n 's/.*"frameworkVersion": *"\([^"]*\)".*/\1/p' | head -n 1)"
if [ "$reported_flutter" != "$flutter_pin" ]; then
  die "mise.toml pins Flutter ${flutter_pin}, and the flutter on PATH is ${reported_flutter:-unknown}." \
    "mise install, then run the gate under mise: mise run ci"
fi

# temurin-21.0.13+9.0.LTS is Java 21.0.13+9 as the JDK reports itself.
java_version="${java_pin#*-}"
java_version="${java_version%%.0.LTS}"
java_version="${java_version%.LTS}"
reported_java="$(flutter doctor -v 2>/dev/null | sed -n 's/^ *• Java version \(.*\)$/\1/p' | head -n 1)"
case "$reported_java" in
  *"$java_version"*) ;;
  *)
    die "mise.toml pins Java ${java_pin}, and Flutter builds Android with: ${reported_java:-no JDK it reports}." \
      "Run the gate under mise, which sets JAVA_HOME to the pinned JDK: mise run ci" \
      'Or point Flutter at it: flutter config --jdk-dir "$(mise where java)"'
    ;;
esac

case "$(uname -s)" in
  Darwin)
    require_cmd xcodebuild "Xcode, installed by hand from the App Store or developer.apple.com"
    xcode="$(xcodebuild -version | sed -n 1p)"
    if [ "$xcode" != "Xcode ${xcode_version}" ]; then
      die "mise.toml names Xcode ${xcode_version}, and the selected one is ${xcode}." \
        "Install Xcode ${xcode_version}, then select it: sudo xcode-select -s /Applications/Xcode.app"
    fi
    ok "The toolchain is the pinned one: Flutter ${flutter_pin}, Java ${java_version}, Xcode ${xcode_version}."
    ;;
  *)
    ok "The toolchain is the pinned one: Flutter ${flutter_pin}, Java ${java_version}; no Xcode off macOS."
    ;;
esac
