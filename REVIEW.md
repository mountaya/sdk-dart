# REVIEW.md

What a failure looks like in this repository. A reviewer, an agent's or a person's, reads it before
a diff. Style is not a finding here: `dart format`, the analyzer and `mise run lint` own it.

## What breaks parity

- **A capability with neither a runner nor a scope sentence.** Each `sdk/registry.yaml` id has a
  runner, one test per case named `<id> · <case>`, or a bold sentence in `SPEC.md` §11 behind its
  `scoped` column; `mise run ci:coverage` and the suite hold both (`SPEC.md` §9).
- **A fixture's new cases left unanswered.** A contract bump is printed and reported, and every
  runner reads each case its fixture now holds: the box cases of `map.camera.fit-options` came with
  contract v0.10.0 and needed a branch of their own (f76df52). A case gets a value or a refusal,
  never a skip.
- **A fixture, a tolerance or a refusal bent to pass.** A disagreement is a defect here or in
  `schemas`, and a refusal is compared by the class name it declares, never its message (§9).
- **A divergence with no sentence.** A departure from `../schemas/sdk/SPEC.md` is a bullet of
  `SPEC.md` §11, and a question the contract leaves open a row of `CONTRACT-GAPS.md` in
  `sdk-swift`, never a guess.
- **A report against a stale model.** `mise run conformance:report` runs after `mise run
  generate`, so its `modelDigest` names the files on disk (§9).

## What breaks a consumer

- **A published name changed without its baseline.** A line removed or changed under `tool/api/`
  is a break: it moves with `mise run api:update`, a `CHANGELOG.md` note under `[Unreleased]`, and
  the registry's `dart` column (`ci:coverage`). A required constructor parameter added to a printed
  type is one (`CHANGELOG.md`, 0.2.0).
- **A printed file edited by hand.** `mise run generate:check` fails on it, and the defect it hid is
  in `schemas` or a Pigeon declaration (`AGENTS.md`, Invariants).
- **A README out of step.** A Dart fence changed without `mise run readme`, or a floor raised in a
  pubspec, `Package.swift`, podspec or `build.gradle.kts` without the floors table
  (`mise run lint:readme`, `SPEC.md` §2).
- **A server's credential in a Flutter build.** The core's and the admin unit's conditional exports
  keep the secret key and `constructWebhookEvent` out wherever `dart:ui` exists (§4, §11); an
  export that goes around them hands a phone a server's key.

## What breaks a layer

- **A rule in a widget or a native side.** A rule a Swift or Kotlin port would need lives in
  `mountaya_geo` unless a `map.*` capability proves it, and Swift or Kotlin code reads the platform
  and decides nothing (`SPEC.md` §7, `mise run lint:boundaries`).
- **A dependency across the boundary.** Flutter reached from a pure package, `maplibre_gl` from
  anything but the elements, the admin unit from another package, or a state-management, location
  or speech plugin in a Flutter package (`mise run lint:resolution`, §7).
- **Work on the wrong isolate or thread.** A body above `decodeOffIsolateAbove` decoded on the
  calling isolate, a `select` or `query` function that captures what an isolate cannot be sent
  (§4), or, on iOS, a voice or the location services read on the main thread (§8).
- **A hot path without its budget.** A path `sdk/hot-paths.yaml` lists for `dart` keeps a live
  `hot-path budget <id>:` test against its `<id>Budget` constant (`mise run lint:hot-paths`); a
  budget raised to pass is a regression.

## What breaks on one platform

- **A platform path no test runs.** MapLibre on iOS threw on a GeometryCollection, which Android
  drew, and ended the app (33534c9). A renderer change keeps a host test over
  `ScriptedMapSurface` and, where the platform decides, a device test (`mise run test:device`,
  Trail's journey); the Android sides keep JVM tests under `android/src/test/`.
- **A size baseline rewritten to pass.** `tool/size/<platform>.json` moves for a deliberate change,
  a new Flutter pin or a new scenario, never to quiet `mise run size:check` (`SPEC.md` §7).

## What breaks the release

- **A release step with no case.** `scripts/release.sh` once pushed `main` and the tag in one
  atomic push, which Entire refuses (88e40d9): a change to `release.sh` or `version.sh` keeps its
  case in `scripts/release.test.sh` (`mise run test:release`).
- **A file the ignore rule hides.** The coverage gate's sources sat under a `coverage/` that
  `.gitignore` drops, so no clone had them (02d1c23); a new directory is checked with
  `git status --ignored`.
- **A credential's shape in Trail.** No key or session token in a committed file, each step marked
  `// trail: <id>`, the demo itinerary byte for byte the contract's (`mise run lint:trail`).
- **A licence copy that differs** from `sdk-typescript`'s, byte for byte (`mise run lint:licence`).
