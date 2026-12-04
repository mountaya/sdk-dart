# AGENTS.md

`sdk-dart` is Mountaya's Dart and Flutter SDK: five packages in one pub workspace, released together
at one version. `mountaya_client` (the transport's core), `mountaya_admin` (its admin unit) and
`mountaya_geo` (the geo layer) are pure Dart and run on the Dart VM too;
`mountaya_navigation_flutter` and `mountaya_elements_flutter` are Flutter plugins for Android and
iOS, and no other target is built.

## Read by section

`SPEC.md` beside this file is what this SDK is, and `../schemas/sdk/SPEC.md` is the behaviour every
SDK shares. Both run to hundreds of kilobytes: never read either whole. List the sections, then read
the one you touch:

```bash
grep -n '^## \|^### ' SPEC.md
grep -n '^## \|^### ' ../schemas/sdk/SPEC.md
```

`SPEC.md` changes before the code where the two would disagree. The `mountaya-sdk-parity` skill is
the parity workflow: the contract in `../schemas`, the runner or scope sentence each capability
owes, published names, the report and `CONTRACT-GAPS.md`. `mountaya-dart-conventions` and
`mountaya-flutter-conventions` hold the language style. `REVIEW.md` says what a defect looks like.

## Commands

`mise tasks` lists every task with what it does, and `README.md`'s Commands adds the `MOUNTAYA_*`
switches a run reads. The ones that gate a change:

```bash
mise run ci:quick             # what pre-commit runs: the format check, the analyzer and the lints
mise run ci                   # the gate CI runs; it requires the contract checkout
mise run gates                # suppressions, boundaries, hot-path budgets, Trail, resolution, API baseline, changelog, licence, README
mise run generate:check       # a printed file that differs from what its source prints
mise run conformance          # the contract's fixtures; MOUNTAYA_CONFORMANCE_ONLY=<id>,<id> narrows them
mise run ci:coverage          # a capability with no runner and no scope sentence, a published name the baselines lack
mise run api:update           # rewrite tool/api/<package>.txt after a deliberate API change; its diff is the review
mise run readme               # print the READMEs' snippets into consumer/ after changing one
mise run conformance:report   # write sdk/reports/dart.json into ../schemas, and only on request
```

One test, from its package's directory: `mise exec -- dart test <file>` in a pure package,
`mise exec -- flutter test <file>` in a Flutter one, and `--name '<id> · <case>'` picks one
conformance case. The iOS builds, the device tests and `mise run ci:local` need macOS.

`packages/` holds the five packages, laid out by `SPEC.md` §6; `tool/` the printer, the conformance
harness, the gates and the API baselines; `consumer/` the outside-in consumers that compile the
READMEs' snippets; `examples/` Trail, the sample app the size gate builds (`SPEC.md` §7); `scripts/`
the shell scripts, listed in `scripts/README.md`.

## Invariants

- **Ask before deciding.** Where `SPEC.md` is silent, ask, then write the answer into it. Add no
  package, topic, widget, dependency or gate on an assumption it does not state: this repository
  ships to consumers who cannot be refactored.
- **A printed file is never edited by hand.** `mise run generate` prints each package's
  `lib/src/generated/`, the core's `lib/{data,rest,tile}_schema.dart` and the admin unit's
  `lib/admin_schema.dart` from `../schemas`, Pigeon's `lib/src/seams/pigeon/`, `*.g.kt` and
  `*.g.swift` from each plugin's `pigeons/`, and the `THIRD-PARTY-NOTICES.txt` files;
  `mise run readme` prints `consumer/*/lib/readme_snippets.dart`, and `mise run api:update`
  `tool/api/`. A wrong shape is a defect in `schemas` or in a Pigeon declaration.
- **A fixture is never edited to make a test pass, and no runner is left failing.** Every capability
  has a runner or a scope sentence in `SPEC.md` §11; a disagreement is a defect here or in the
  contract, and the second is fixed in `schemas` under a new tag.
- **A rule lives below the widgets.** A rule a Swift or Kotlin port would need belongs in
  `mountaya_geo`, unless a `map.*` capability proves it, and then in the elements binding's engines.
  A capability id outside the `map` layer in a Flutter package fails the gate (`SPEC.md` §9), and no
  Flutter package holds a provider or constructs a client (§1).
- **No suppression without its sentence.** An `// ignore:` or `// ignore_for_file:` outside the
  printed files carries the sentence that makes it true (`mise run lint:suppressions`).
- **A floor moves in its build file and in the README's floors table together**
  (`mise run lint:readme`), and no other prose states a floor's number (`SPEC.md` §2).
- **`mise.toml` is the one place a tool version is written** (`SPEC.md` §10). The rest of the shared
  setup is `node ../ai/scripts/apply.mjs --check .`'s: tasks as `[tasks.<name>]` tables, each
  `scripts/*.sh` with `set -euo pipefail`, an answer to `--help` and a check for each CLI it runs,
  which README's Requirements names, and `.agents/manifest.json` the source of every rendered file.
- **Nothing is done on the person's behalf.** Git is read-only for an agent (diff, log, show,
  status, blame). No licence is accepted and no Android SDK package installed for them:
  `mise run android:packages` and `android:emulator` are theirs, as are `mise run release`,
  `mise run clean:toolchains` and any `pub publish`, and nothing outside the repository is deleted.
  An agent may run `mise run version <X.Y.Z>`, which writes files alone.

<!-- mountaya-ai:tooling:begin -->
<!-- Generated by mountaya/ai (scripts/apply.mjs). Edit .agents/manifest.json instead. -->

## Agent tooling

`entire` and `mise` are required; `CONTRIBUTING.md` says how to install them and what else helps. `sh .agents/setup --check` reports what is missing (running it without `--check` is the person's).

- **Skills** are in `.agents/skills/`, where Codex and Cursor read them and Claude Code reads them through `.claude/skills/`. `mountaya-dart-conventions`, `mountaya-flutter-conventions`, `mountaya-sdk-parity` are rendered from mountaya/ai's `conventions/`: change them there, never here.
- **Code structure:** `entire graph query --profile full "<the task in one sentence>"` finds the code for a task, and `entire graph impact --symbol <name>` shows what a change to a symbol reaches, before you search by hand.

<!-- entire-agent:begin -->
### Memory of past work

- Start a substantial task with `entire brain brief "<task>" --json`, and look for earlier work with `entire search "<topic>" --compact` (across every Mountaya repository: `entire brain workspace query mountaya "<query>"`).
- Before editing a file, `entire brain recall --locus <file>` lists what Brain knows about it (Claude Code is shown it on its own). Before changing a line you do not understand, ask `entire why <file>:<line>`.
- Record a durable decision, gotcha or invariant the code cannot show with `entire brain remember "<fact>" --kind decision|gotcha|invariant`, naming the file or symbol it is about so it surfaces there. `--path` takes a taxonomy path (`architecture.billing.decision`), never a file. Facts about a repository go to Brain, which every agent shares; an agent's own memory holds only the person's preferences.
- Brain and Entire record in the repository a command or session runs in: change a sibling from inside it (`cd ../<repo>`), after reading its AGENTS.md, and record a fact about it from there.
- Brain and checkpoints say what was decided and what failed before. Current source and a passing test outrank both.
<!-- entire-agent:end -->

### Review and CI

- Before you report a change done, run `sh .agents/siblings gate`. It runs the quick gate (`mise run ci:quick`) of every repository checked out beside this one that the change reaches, one at a time, with the render check of each one ai renders where ai changed and `mise run generate:check` where a sibling it reads changed; `sh .agents/siblings impact` lists them first, and why. A change to ai or schemas is done once every repository it reaches passes.
- CI runs on Depot for every push to Entire (`.depot/workflows/ci.yml`): the gate, `mise run ci` (tests and the build), each job a check on the commit. Pre-commit runs formatting and linting (`mise run ci:quick`). Run the gate yourself before you report a change done. `depot ci run list` and `depot ci logs <run>` read CI's runs, and `depot ci run --workflow .depot/workflows/ci.yml` runs CI's own gate on your uncommitted changes, with the Depot CLI `mise.toml` pins (an older one finds no repository behind an `entire://` remote).
- CI builds against the sibling commits `siblings.lock` pins. Pre-commit pins each sibling whose HEAD moved forward, and stops while a sibling has uncommitted work or a HEAD no remote branch holds, so a sibling's change is pushed before the commit that needs it; `CONTRIBUTING.md` says the rest, and `sh .agents/siblings status` shows the pins.
- A release of this repository runs with the rest of the workspace's, from ../platform (`mise run release`), and is a person's. `mise run version <X.Y.Z>` writes it into the files, and an agent may run it; `mise run ci:local` is the part of the gate CI cannot run, which the release runs on the commit it tags; `mise run release <X.Y.Z>` tags the pushed commit CI passed, publishes what a registry lacks and waits for the mirror, and run again it resumes where it stopped.
- Every push of `main` and of a release tag (`v*`) also reaches the read-only public mirror, https://github.com/mountaya/sdk-dart, which Depot CI pushes (`.depot/workflows/mirror.yml`); where it cannot, a person runs `bash .agents/mirror` from a clone, and nothing else writes it. Published metadata and links for readers name the mirror; contributors clone, push and review here.
- Review happens on Entire trails. Read one with `entire trail show <number>` and answer its findings with `entire trail finding` (the `address-findings` skill). Creating, approving and merging a trail is the person's.
- Entire's repository, trail, login and setup commands are the person's too: suggest them, never run them.

Claude Code runs `claude-opus-5-5` at effort `xhigh` with the plugins `mountaya-core@mountaya`, `entire@entire-skills`, `mountaya-dart@mountaya`, all set in `.claude/settings.json`. Entire's own skills (search, recall, explain, review, address-findings) come with `entire@entire-skills` there, and `.agents/setup` installs them for Codex and Cursor.

<!-- mountaya-ai:tooling:end -->
