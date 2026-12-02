# AGENTS.md

`sdk-dart` is Mountaya's Dart and Flutter SDK, built and not yet released: five packages in one pub
workspace, `mountaya_client`, `mountaya_geo`, `mountaya_admin`, `mountaya_navigation_flutter` and
`mountaya_elements_flutter`, on one release train whose first version is 0.1.0. Every mutating git
command is the person's.

**`SPEC.md` beside this file is what the SDK is.** It is the specification: scope, the package graph,
the generated surface, transport behaviour, the naming law, the layout law, the boundary rules, the
elements family and navigation, conformance, release, and the divergences this SDK takes
deliberately. Read it before anything else here, and change it before the code where the two would
disagree.

**The bar is the native SDKs' first release, and it is met.** The contract is the `schemas` checkout:
v0.10.0, `sdk/registry.yaml` at version 21 with 263 capabilities. Like
`sdk-swift` and `sdk-kotlin`, this SDK passes 227 of them and scopes 36, the 35 `studio.*` entries and
`transport.browser.secret-key`, with none failing. No failure is expected: a runner that fails is a
defect here or in the contract, and is never left failing.

## The contract, and where it is not

**The contract is `mountaya/schemas`, and it is the contract for every SDK at once.** It is read
from the sibling checkout, `../schemas`, or from wherever `MOUNTAYA_SCHEMAS_DIR` points.

- `openapi/api.yaml`, `openapi/tiles.yaml` and `graphql/data/*.graphqls` describe the SHAPES.
  `sdk/model.json` restates them as one language-neutral document, built there, and it is what this
  repository's printer reads. A generated file is never hand-edited: a wrong shape is a defect in
  the description.
- `sdk/elements/` holds the words, the design tokens and the glyph table the elements put on
  screen, with the notice the glyphs carry. The printer reads them too, into `mountaya_geo`.
- `sdk/SPEC.md`, `sdk/registry.yaml` and `sdk/fixtures/**.json` describe the BEHAVIOUR: when a
  request is repeated, how a session token is kept fresh, which failure maps to which class, how an
  elevation series is derived, how a navigation engine reads a position, what a map tells. Those are
  contract too, and no bundle can express them.

**`mountaya/sdk-typescript` is not the reference.** It is the first implementation of the same
contract. Writing this SDK against that one would make it a translation of a TypeScript module list
rather than an implementation of an agreement, which is the soft form of the dependency the "100%
native, no bridges" rule exists to forbid. Where a question is not answered by `SPEC.md` here or by
`sdk/SPEC.md` there, the answer is to settle it in `schemas` and write it down, not to read it off
another language. The same holds for `sdk-swift` and `sdk-kotlin`: their answers are corroboration
where the contract is silent, and `SPEC.md` names each one it takes.

**Parity is proven against JSON.** The conformance suite loads `sdk/registry.yaml` and runs each
fixture's cases; a Dart test reads a JSON file and knows nothing about any other SDK. That is what
makes "no bridges" checkable rather than aspirational.

**`CONTRACT-GAPS.md` in `sdk-swift` is the list of what the contract leaves open**, for every SDK,
with `sdk-dart`'s answer in each row. This repository reads it and keeps no copy, since two copies
would disagree. A question the fixtures do not answer becomes a row there, with what each SDK does
until the contract answers it; it never becomes a guess presented as the contract.

## The shared setup

Ask first, then follow `SPEC.md`. Do not add a package, a topic, a widget, a dependency or a gate on
an assumption `SPEC.md` does not state.

`node ../ai/scripts/apply.mjs --check` holds the repository to the shared setup. It reads:

- **`mise.toml`**, its tasks written as `[tasks.<name>]` tables, with a `ci` and a `lint` task, a
  `min_version`, and the `depot` and `oras` pins the rendered CI job runs. It is the one place a tool
  version is written: the Flutter SDK (not a separate Dart SDK), Java and the Android SDK as
  `sdk-kotlin` pins them, and every other tool a command runs.
- **`.agents/manifest.json`**, which `node ../ai/scripts/apply.mjs` renders the rest of `.agents/`,
  the git hooks and the CI job from, never edited by hand: `"siblings": ["schemas", "ai"]`, since
  the gate reads the contract and the Dart skill beside this checkout and both are published;
  `"setup": ["mise run android:packages"]`; `"clis"` naming `dart`, `flutter` and every Android tool
  a script calls; and `permissions.deny` refusing an agent `dart pub publish`,
  `flutter pub publish`, `mise run release` and `bash scripts/release.sh`; `mise run
  clean:toolchains` and `bash scripts/clean-toolchains.sh`; `mise run android:packages`,
  `mise run android:emulator`, `android sdk install`, `sdkmanager` and `avdmanager create`, which
  record the Android SDK's licences as accepted; and edits under the generated directories, the
  core's three surface libraries `lib/{data,rest,tile}_schema.dart` and the admin unit's
  `lib/admin_schema.dart`, and Pigeon's output under `lib/src/seams/pigeon/` and the plugins'
  `*.g.kt` and `*.g.swift`; and edits of what a task prints, the third-party notices the elements
  printer writes, `THIRD-PARTY-NOTICES.txt` at the root and in each package, the READMEs' snippets
  `consumer/*/lib/readme_snippets.dart` that `mise run readme` prints, and the API baselines under
  `tool/api/` that `mise run api:update` rewrites.
- **`scripts/*.sh`**, each with `set -euo pipefail`, an answer to `--help` and a check for each CLI it
  runs, which `README.md`'s Requirements names.
- **`README.md`**, with `## Requirements`, `## Setup` and `## Commands`.

`node ../ai/scripts/apply.mjs` renders the git hooks into the git repository, and pre-commit writes
`siblings.lock`, pinning the pushed `schemas` and `ai` commits a commit was tested against; `--check`
requires neither, and the rendered CI job fetches both at the commits the lock pins.

## Commands

`mise.toml` holds them all; `mise tasks` lists them with their descriptions.

```bash
mise run ci                   # the gate: clean, disk:check, toolchain:check, test:release, test:pure, test:workspace, test:plugins:android, lint, gates, ci:coverage, generate:check, publish:check, build, size:check
mise run ci:quick             # what pre-commit runs: the format check and the lints
mise run ci:coverage          # every capability with no runner and no scope sentence, and every name of the registry's `dart` column the API baselines do not declare exactly
mise run gates                # lint:suppressions, lint:boundaries, lint:hot-paths, lint:trail, lint:resolution, api:check, lint:changelog, lint:licence, lint:readme, lint:skills
mise run lint:hot-paths       # every hot path schemas' sdk/hot-paths.yaml lists for dart, held to a live budget test asserting a count against its const <id>Budget
mise run lint:trail           # Trail under examples/ held to schemas' sdk/trail.yaml: each step marked `// trail: <id>`, no key's or session token's shape in a committed file, the demo itinerary byte for byte, examples/LICENSE
mise run lint:skills          # the Dart skill's snippets in ../ai, compiled in uncommitted consumers, its floors held to the pubspecs; fails where ../ai holds no skill
mise run test:pure            # the pure packages as a Dart backend takes them, through consumer/pure, and Trail's session server
mise run test:workspace       # the workspace on the Flutter SDK: resolve, analyse, every member's suite
mise run test:plugins:android # the plugins' Android sides' unit tests on the JVM, through consumer/flutter_app's Gradle project; the iOS sides hold none
mise run publish:check        # dart pub publish --dry-run in each package
mise run build:android        # the outside-in Flutter app for Android
mise run build:ios            # the outside-in Flutter app for iOS, on macOS
mise run size:check           # each share of Trail's release build the SDK adds, trail.yaml's placeholders compiled in, against tool/size/<platform>.json, iOS on macOS
mise run readme               # print the READMEs' Dart snippets into the consumers after changing one
mise run snippets -- <file.md> # the Dart fences of the Markdown documents named, compiled in uncommitted consumers under build/doc_snippets/; names no other repository
mise run clean                # delete what this repository's builds left behind, inside it alone; `-- --all` every build directory, `-- --dry-run` only lists
mise run clean:toolchains     # the person's, denied to an agent: list the machine-wide toolchains no Mountaya checkout pins; `-- --yes` deletes them
mise run disk:check           # refuse to start the gate where the disk lacks room for it
mise run toolchain:check      # the Xcode version and the Java Flutter uses
mise run android:packages     # the person's: the Android platform, build tools and NDK the builds name, their licences accepted
mise run android:emulator     # the person's: the emulator the device tests run on, its licences accepted
mise run lint                 # lint:format, lint:analyze, lint:structure, lint:naming and the language gate, public_member_api_docs in every package among it
mise run format               # format every hand-written file
mise run build                # build the two plugins' Android sides (and their iOS sides on macOS) and the outside-in apps
mise run test                 # every suite on this machine: the VM's, Flutter's host runner and the plugins' JVM tests
mise run test:floor           # the suites at the Dart and Flutter floors the pubspecs admit
mise run test:device          # the plugins' native sides and the live map, then Trail's journey, on a simulator and an emulator; MOUNTAYA_DEVICE=<id> on one
mise run trail:session        # Trail's session server on 127.0.0.1:8787, minting with MOUNTAYA_PUBLISHABLE_KEY and MOUNTAYA_SECRET_KEY from your shell
mise run generate             # print the model's surface, the elements' tables and Pigeon's channels
mise run generate:check       # fail where a printed file differs from what its source prints
mise run api:update           # rewrite tool/api/<package>.txt after a deliberate API change
mise run conformance          # only the contract's fixtures
mise run conformance:report   # writes sdk/reports/dart.json in the contract checkout
mise run test:release         # version.sh and release.sh against a scratch clone, bare remotes and fakes of depot, mise, pub and pub.dev; no network
mise run version <X.Y.Z>      # writes the release into the files: the pubspecs and their pins, the podspecs, the Android builds, packageVersion, the changelog; an agent may run it
mise run ci:local             # the part of the gate CI never runs, on macOS: the Xcode check, the iOS build, the iOS size check, the device tests
mise run release <X.Y.Z>      # the person's, once CI passed on the pushed version commit: the checks, ci:local, the publish dry runs, the tag and its push, pub.dev in order, the mirror; resumes when run again
mise run release <X.Y.Z> --check  # the person's: every check, and what a release would do; nothing run, tagged, pushed or published
mise run release <X.Y.Z> --credentials  # the person's: the pub.dev login alone, offering mise exec -- dart pub login where a terminal is attached
mise run release <X.Y.Z> --devices  # start what ci:local's device tests run on where none runs, an iOS simulator and the Android emulator, and nothing else
```

A release is `mise run version <X.Y.Z>`, then the person's commit "version: Release v<X.Y.Z>" and
push of `main`, then CI, then `mise run release <X.Y.Z>` once CI finished green on that commit. The
release makes no commit and pushes no `main`: it tags the commit CI passed, pushes the tag, then
publishes what pub.dev lacks, and run again after a stop it resumes from what Entire, the mirror
and pub.dev hold (`SPEC.md` §10).

The switches a run reads:

| Variable | Does |
| --- | --- |
| `MOUNTAYA_SCHEMAS_DIR` | where the contract is read from, `../schemas` by default |
| `MOUNTAYA_AI_DIR` | where `lint:skills` reads the Dart skill from, `../ai` by default |
| `MOUNTAYA_CONFORMANCE_ONLY` | runs the conformance runners of the ids it names, comma-separated |
| `MOUNTAYA_CONFORMANCE_REPORT=check` | compares a run with the report already written rather than writing one |
| `MOUNTAYA_GOLDEN=write` | rewrites the printer's golden files after a deliberate change |
| `MOUNTAYA_API_BASELINE=write` | rewrites the public API baseline, which `api:update` sets |
| `MOUNTAYA_README=write` | rewrites the README's extracted snippets |
| `MOUNTAYA_SIZE_BASELINE=write` | records the size gate's baselines under `tool/size/` after a deliberate change, or for a new Flutter pin or scenario |
| `MOUNTAYA_MIN_FREE_GB` | the free space `disk:check` asks for instead of its own figure |
| `MOUNTAYA_DEVICE` | the one simulator or emulator `test:device` runs on, by its `flutter devices` id, leaving every other booted one alone |

## What is settled

- **The units are five packages in one pub workspace, on one release train.** `mountaya_client` is
  the transport's core, in pure Dart, with the generated wire surface but the admin unit's.
  `mountaya_admin` is the transport's admin unit, the contract's: the `admin` group's operations,
  `postSession` among them, hung on `Mountaya` by `extension ClientAdmin`, its own types in
  `admin_schema.dart` and webhook receiving with its refusal, in pure Dart, depending on the core
  alone and depended on by nothing here, so an app that draws a map or navigates links none of it.
  `mountaya_geo` is the geo layer, in pure Dart: the rules, the engines every widget renders, the
  elements' printed words, tokens and glyphs, and navigation's rules, vocabulary and machine,
  `RouteFollowingEngine`.
  `mountaya_navigation_flutter` is the engine a Flutter app navigates with, `DeviceNavigationEngine`,
  written in Dart over that machine. `mountaya_elements_flutter` is the elements binding over
  `maplibre_gl`, and owns the `map` layer's engines. They are one repository because they are one
  release train: an exact pin between two repositories means publishing one, waiting for pub.dev,
  bumping the other and publishing again, with a window in between where the set is unreleasable.
- **Pub and mise drive the workspace, and nothing else.** No Melos: pub resolves, analyses and
  formats the members as one, and `tool/workspace.dart` runs each member's suite with the runner it
  needs, the member list read from the root's `workspace:`.
- **The repository boundary decides nothing a consumer sees.** Dependencies are per pubspec: a Dart
  backend runs `dart pub add mountaya_client` and resolves pure packages alone, `mountaya_admin`
  beside it where it mints sessions or receives webhooks. `SPEC.md` §7's resolution walk holds
  that, not the directory layout.
- **The order is transport, then the renderer-free geo layer and the admin unit, then the Flutter
  packages.** `mountaya_client` comes first because Geo and the admin unit name its wire vocabulary
  and everything above stands on both; the release publishes client, geo, admin, navigation,
  elements.
- **Generated code lives in four places, and none is hand-edited.** The client's wire surface, the
  admin unit's, split from it by the `unit` `sdk/model.json` states, and Geo's elements data are
  printed by this repository's printer, and each plugin's channel by Pigeon.
- **Navigation is a Dart engine with native seams.** `DeviceNavigationEngine` is Dart over Geo's
  machine, and its guidance says each maneuver by Geo's plan, `geo.navigation.prompts`. The
  plugin's native code reads the device's location and speaks, printed by Pigeon and deciding
  nothing. No navigation library and no sibling SDK is linked.
- **The elements package has a native side too.** It reads the device's geolocation for the map, as
  the native SDKs' elements units do, and the time zone the device keeps, which Dart cannot read
  and `formatDateTime` takes, opens a link in the app the device opens it in, and holds any
  MapLibre Native hook the map needs that `maplibre_gl` does not reach: MapLibre's request hook,
  which hands the map's own requests their headers (`SPEC.md` §8).
- **There is no transport binding.** No Flutter package holds a provider, an inherited client or a
  session engine's lifecycle: the app makes its `Mountaya` and its `MapEngine` and hands them down,
  and nothing below the app constructs a client.
- **No rule lives in a Flutter package, with one exception the native SDKs share.** The `map`
  layer's rules, which the 45 `map.*` capabilities prove, belong to the elements binding's engines;
  every other rule lives in `mountaya_geo`, the guidance's plan and the prompt due among them, and
  the navigation package holds no `rules/` at all. A capability id outside the `map` layer that
  appears in a Flutter package fails the gate.
- **This SDK ships for Flutter on Android and iOS, and for nothing else.** No web build and no
  desktop build is published. The three pure packages also build and test on the Dart VM, where
  their conformance suite runs and where a Dart server or command-line tool may use them, the
  secret key, the core's, and webhook verification, the admin unit's, included.
  `transport.browser.secret-key` is scoped, with the conditional exports that leave both out of
  every Flutter build standing in its place, and `transport.browser.cookie-mode` is run.
- **Callbacks speak Flutter's tense.** The contract's closed handler set is spelled `onChanged`,
  `onSelected`, `onToggled` and their compounds, and `SPEC.md` §5 maps each to the native SDKs' word.
- **The studio is TypeScript-only.** No studio package is written here.
- **An `operationId` is the method name verbatim, with no rename table; the contract freezes it from
  1.0.** Below 1.0 a contract minor may rename one, and a minor here carries it.
- **Every capability in `sdk/registry.yaml` needs a conformance runner here, or is scoped with its
  sentence in `SPEC.md` §11.** The `studio.*` entries are scoped by layer and
  `transport.browser.secret-key` by id; nothing else is, and no failure is expected.
- **Trail is the one sample app, and what the size gate measures.** The contract's
  `sdk/trail.yaml` says what it does; `examples/trail` is the Flutter app, which never takes the
  admin unit, and `examples/trail_session` its session server on the Dart VM, both MIT-licensed
  under `examples/LICENSE`. Each step's code carries a `// trail: <id>` marker, which `lint:trail`
  holds to the scenario, and the on-screen words are the same English in all three native SDKs'
  Trails. The size gate builds Trail in release with the scenario's placeholders, one share per
  package, and its journey is `test:device`'s last suite (`SPEC.md` §7).

## Where things are

| Path | Holds |
| --- | --- |
| `pubspec.yaml` | the workspace: its members under `workspace:`, and the one `pubspec.lock` beside it |
| `packages/mountaya_client/` | the transport's core; `lib/src/generated/` and the three `lib/*_schema.dart` surface libraries are printed; `ClientUnitReads`, the package-scoped seam the admin unit calls through, beside `Mountaya` (`lib/src/transport/engines/`), and `WebhookSignatureException`, package-scoped in the error ladder (`lib/src/errors/`); its runners under `test/conformance/transport/` |
| `packages/mountaya_admin/` | the transport's admin unit; `lib/src/generated/` and `lib/admin_schema.dart`, the types only the unit reaches, are printed; `ClientAdmin`, the extension that hangs `admin` on `Mountaya` (`lib/src/transport/`), webhook receiving (`lib/src/webhooks/`), and from its barrel `WebhookSignatureException`, which the core's ladder declares and its compile-time barrier (`lib/src/server/`); its runners under `test/conformance/transport/` |
| `packages/mountaya_geo/` | the geo layer, one topic per family under `lib/src/`, each with its `<topic>.dart` library; `lib/src/generated/` holds the printed elements data; its runners under `test/conformance/geo/` |
| `packages/mountaya_navigation_flutter/` | `DeviceNavigationEngine` (`lib/src/navigation/`), the engine that says its prompts (`lib/src/guidance/`) and its seams (`lib/src/seams/`); `pigeons/`, `ios/` and `android/` hold the channel and its native sides, the Android side's JVM unit tests under `android/src/test/` |
| `packages/mountaya_elements_flutter/` | `MapEngine` and the request rules an app hands it, `MapRequestRule` (`lib/src/map/`), the magnet (`lib/src/edit/`), the seams (`lib/src/seams/`): the device's geolocation, language and time zone, the link opener, and MapLibre's request hook, which applies the client's rules and the app's; and `MapView` with every widget over `maplibre_gl` (`lib/src/renderer/`); `pigeons/`, `ios/` and `android/` hold the channel and its native sides, the Android side's JVM unit tests under `android/src/test/`; its `map.*` runners under `test/conformance/map/` |
| `tool/` | the printer (`lib/src/printer/`, run by `generate.dart`), the conformance harness (`lib/conformance.dart`) and what the two transport units' tests share (`lib/transport_testing.dart`), `workspace.dart`, every gate, Trail's scenario gate among them (`lint_trail.dart`), `pigeon.dart`, `unicode_tables.dart`, `benchmark.dart`, the hot paths' timings run by hand, the API baselines under `tool/api/`, and the size gate's (`size_gate.dart`) under `tool/size/` |
| `consumer/` | the outside-in consumers, `pure/` and `flutter_app/` (`SPEC.md` §7), which compile the READMEs' snippets and run the plugins' device suites under `flutter_app/integration_test/` |
| `examples/` | Trail (`SPEC.md` §7), MIT-licensed (`LICENSE`): `trail/`, the Flutter app the size gate builds, its demo itinerary a copy of the contract's (`assets/itinerary.json`), its `trail` method channel's native halves in `ios/Runner/AppDelegate.swift` and `android/.../MainActivity.kt`, its settings in a gitignored `.env` beside `.env.example`, and its journey under `integration_test/`; `trail_session/`, the session server `mise run trail:session` runs |
| `scripts/` | `clean.sh`, `clean-toolchains.sh`, `check-disk.sh`, `check-toolchain.sh`, `run-pure-tests.sh`, `run-floor-tests.sh`, `run-device-tests.sh`, `version.sh`, `release.sh`, `release.test.sh`; `lib/` (`common.sh`, `release.sh`, `upkeep.sh`), rendered by `ai`; `README.md`, the catalog |

## Key rules

- **Git is strictly read-only.** `git diff`, `git log`, `git blame`, `git show`, `git status` only.
  Every mutating command is the user's, and no agent commits.
- **Never hand-edit a generated file.** The next regeneration overwrites it, and the defect it was
  papering over is in `mountaya/schemas`, or in a channel's Pigeon declaration.
- **Never edit a fixture to make a test pass.** A disagreement is a defect here or a defect in the
  contract, and the second one is fixed in `schemas` under a new tag.
- **A rule a Swift or Kotlin port would need belongs in `mountaya_geo`**, unless a `map.*` capability
  proves it. A rule in a widget is one a second language has to rediscover by reading the widget,
  and a rule in a native side is one this SDK has written twice.
- **No suppression without its sentence.** An `// ignore:` or `// ignore_for_file:` outside the
  generated directories is an exemption the gate counts, each with the sentence that makes it true.
- **A floor moves in its build file and in the README's floors table together.** A pubspec's
  `environment`, a plugin's `Package.swift`, podspec and `build.gradle.kts` state each floor, and
  `mise run lint:readme` fails where the table under the README's Install trails one; no other
  prose states a floor's number (`SPEC.md` §2).
- **Never accept a licence on the user's behalf.** The Android SDK's licences, Xcode's and any other
  a tool asks for are the person's to accept.
- **A build never installs an SDK package.** Each Android project's `gradle.properties`, the
  consumer's and Trail's, sets `android.builder.sdkDownload=false`, so a missing platform, NDK or
  build tools fails the build rather than being installed with its licence; `mise run
  android:packages` installs them, and it is the person's.
- **Never delete outside the repository.** `mise run clean`, which the gate runs first, deletes
  build output inside this repository alone. The machine-wide toolchains, mise's installs, the
  shared Android SDK and its emulator devices, are the person's, pruned by
  `mise run clean:toolchains`, which lists by default and deletes only with `-- --yes`.
- **Ask before deciding.** Where `SPEC.md` is silent, ask, then write the answer into `SPEC.md`. This
  repository ships to consumers who cannot be refactored.

<!-- mountaya-ai:tooling:begin -->
<!-- Generated by mountaya/ai (scripts/apply.mjs). Edit .agents/manifest.json instead. -->

## Agent tooling

`entire` and `mise` are required. Every other tool here is optional, and nothing in the repository fails without it.

| Tool | What it does here | Install | Without it |
| --- | --- | --- | --- |
| `entire` (required) | Hosts every Mountaya repository and records agent sessions as checkpoints linked to commits; its git hooks record every session. Its Graph plugin answers structural questions (where a symbol is defined, what calls it, what a change breaks); its Brain plugin holds the memory of past work. | CLI 0.12.2 or newer: `brew install --cask entireio/tap/entire` (Linux: `curl -fsSL https://entire.com/install.sh \| bash`), then `entire login`. Plugins: `entire plugin install brain` (0.4.0 or newer) and `entire plugin install graph` (0.6.0 or newer), then `entire brain setup --no-backfill --no-daemon`. For recall across repositories: `entire brain workspace create mountaya`, then `entire brain workspace add mountaya <path>` for each checkout | Nothing can be cloned or pushed, sessions are not recorded and the git hooks skip Entire's steps. Without the plugins, fall back to search and reading files. |
| `mise` (required) | Installs every tool the repository's commands run, at the version its `mise.toml` pins (Node, Go, the linters, the CLIs), and the git hooks run every step on them. Docker Desktop is the one tool installed by hand. | `sh .agents/setup` installs it (`brew install mise`), then add `eval "$(mise activate zsh)"` (or bash, fish) to your shell profile so a shell in the repository uses the pinned tools | The git hooks refuse every step, and a command runs on whatever version the shell happens to have. |
| `rtk` | Rewrites shell commands so their output costs fewer tokens. A user-level hook, never a repository setting. | brew install rtk, then add the `rtk hook claude` PreToolUse hook to ~/.claude/settings.json | Nothing breaks. Command output is unfiltered. |
| `context-mode` | Runs large-output work (logs, JSON, web pages) in a sandbox so only the answer enters the conversation. | claude plugin marketplace add github:mksglu/context-mode | The `ctx_*` tools do not exist. Read files with offset and limit instead. |

`sh .agents/setup` installs or updates everything this table names, and checks the rest. It is the person's to run; an agent runs it with `--check` only, to report what is missing.

### Code structure

Ask Entire Graph before searching by hand: `entire graph query --profile full "<the task in one sentence>"` finds the code for a task, and `entire graph impact --symbol <name>` shows what a change to a symbol reaches. `entire graph agent-guide` is the reference for the installed version; the `graph-first` skill says when to use which.

<!-- entire-agent:begin -->
### Memory of past work

- Start a substantial task with `entire brain brief "<task>" --json`. Look for earlier work with `entire search "<topic>" --compact`, and across every Mountaya repository with `entire brain workspace query mountaya "<query>"`.
- Record a decision, gotcha or invariant the code cannot show with `entire brain remember "<fact>" --kind decision|gotcha|invariant`, and read them back with `entire brain recall "<query>"`. `--path` takes a taxonomy path (`architecture.billing.decision`), never a file; `recall --locus <file or symbol>` narrows to code. A fact about the repository goes to Brain, which every agent shares; an agent's own memory is for the person's preferences.
- Brain records into the repository the command runs in, and Entire records a session in the repository its working directory is in. So a session that changes a sibling works inside it: `cd ../<repo>` stays there for a session that lists it among its working directories, as platform's lists every sibling, Entire then records the session there too, and the commit the person makes there links its checkpoint. Read the sibling's AGENTS.md before changing it, since its rules do not load from here. A fact about a sibling is recorded from inside it (`cd ../<repo> && entire brain remember ...`), and one that holds in every repository with `--global`.
- Before changing a line you do not understand, ask `entire why <file>:<line>`: it names the commit, the checkpoint and the prompt behind it.
- Brain and checkpoints say what was decided and what went wrong before. Current source and a passing test outrank both.
- `entire brain setup` without `--no-backfill --no-daemon` installs a background service and spends model tokens distilling past sessions. Choose that deliberately: `entire brain workspace watch mountaya` keeps every brain of the workspace fresh and spends none.
<!-- entire-agent:end -->

### Review and CI

- Before you report a change done, run `sh .agents/siblings gate`. It runs the quick gate (`mise run ci:quick`) of every repository checked out beside this one that the change reaches, one at a time, with the render check of each one ai renders where ai changed and `mise run generate:check` where a sibling it reads changed; `sh .agents/siblings impact` lists them first, and why. A change to ai or schemas is done once every repository it reaches passes.
- CI runs on Depot for every push to Entire (`.depot/workflows/ci.yml`): the gate, `mise run ci` (tests and the build), each job a check on the commit. Pre-commit runs formatting and linting (`mise run ci:quick`). Run the gate yourself before you report a change done. `depot ci run list` and `depot ci logs <run>` read CI's runs, and `depot ci run --workflow .depot/workflows/ci.yml` runs CI's own gate on your uncommitted changes, with the Depot CLI `mise.toml` pins (an older one finds no repository behind an `entire://` remote).
- CI builds against the sibling commits `siblings.lock` pins, fetched as the bundles each sibling's own CI publishes on every push. Pre-commit stops while any sibling checked out beside this one has uncommitted or untracked files or a HEAD no remote branch holds, naming each one and what to do. It then pins each sibling whose HEAD moved forward and stages the lock, so a commit pins the sibling commits it was tested against: it stops on a HEAD behind or diverged from its pin, it keeps the pins of a commit that changes the lock itself or concludes a merge, and `SIBLINGS_ALLOW_DRIFT=<name>` leaves a pin where it is, never past uncommitted or unpushed work. Pre-push stops a push whose commit carries no lock, which CI's checkout stops on, or whose pin no remote branch holds or its sibling's CI never ran on, so no bundle of it exists. `sh .agents/siblings status` shows each pin beside its sibling's HEAD and CI run, `sh .agents/siblings pin` moves pins by hand, and `sh .agents/siblings at-pins`, which a release runs before it tags, stops unless every sibling is checked out, clean and at its pin.
- A release of this repository runs with the rest of the workspace's, from ../platform (`mise run release`), and is a person's. `mise run version <X.Y.Z>` writes it into the files, and an agent may run it; `mise run ci:local` is the part of the gate CI cannot run, which the release runs on the commit it tags; `mise run release <X.Y.Z>` tags the pushed commit CI passed, publishes what a registry lacks and waits for the mirror, and run again it resumes where it stopped.
- Every push of `main` and of a release tag (`v*`) also reaches the read-only public mirror, https://github.com/mountaya/sdk-dart, which Depot CI pushes (`.depot/workflows/mirror.yml`); where it cannot, a person runs `bash .agents/mirror` from a clone, and nothing else writes it. Published metadata and links for readers name the mirror; contributors clone, push and review here.
- Review happens on Entire trails. Read one with `entire trail show <number>` and answer its findings with `entire trail finding` (the `address-findings` skill). Creating, approving and merging a trail is the person's.
- Entire's repository, trail, login and setup commands are the person's too: suggest them, never run them.

### Shared conventions

Claude Code: model `claude-opus-5-5`, effort `xhigh`, plugins `mountaya-core@mountaya`, `entire@entire-skills`, `mountaya-dart@mountaya`, `mountaya-flutter@mountaya`, all set in `.claude/settings.json`.

Any other agent: the same conventions are plain skills in the `mountaya/ai` repository (https://github.com/mountaya/ai), installed for your user (`-g`) rather than into this repository. `sh .agents/setup` does it for Codex and Cursor; by hand, from a checkout beside this one:

```bash
npx skills add ../ai -g --skill dart-conventions --skill flutter-conventions --skill graph-first --skill retrieve-via-ctx
```

Entire's own skills (search, explain, recall, review, address-findings and the rest) come with `entire@entire-skills` in Claude Code. Any other agent installs them with `npx skills add https://github.com/entireio/skills -g --all`.

<!-- mountaya-ai:tooling:end -->
