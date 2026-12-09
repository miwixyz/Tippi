# Contributing to Tippi

## Bug reports & feature requests

Open a [GitHub issue](https://github.com/miwixyz/Tippi/issues). For bugs, include:

- macOS version
- Tippi version (menu bar icon → Settings → About)
- Steps to reproduce
- What you expected vs. what happened

## Pull requests

- Keep changes focused — one fix or feature per PR
- Match the existing Swift style (SwiftUI-first, no third-party UI dependencies)
- Test with a signed build if your change touches text capture, hotkeys, or permissions
- Run `make test` before opening a PR. It does three things in order: a concurrency
  lint, the test suite, and a cleanup of the preference domains the tests leave behind
  (verified to reach zero, not assumed)
- Run `make lint` (SwiftLint, strict — needs `brew install swiftlint`). `make release`
  refuses to start on a violation; rules and the reason for every deviation from the
  defaults are in `.swiftlint.yml`

## Running the tests

```bash
make test
```

**Not** `xcodebuild test` directly — that skips both the lint before it and the
cleanup after it.

- **`scripts/concurrency-lint.sh`** flags `MainActor.assumeIsolated` that has no
  evidence of running on the main queue. Accepted evidence is a `queue: .main`
  registration in the ten lines above, or an explicit
  `// concurrency-lint: on-main <reason>` waiver. It exists because 2.11.5 shipped
  exactly that mistake and crashed on launch: `assumeIsolated` does not
  check-and-adapt, it *asserts*, so a wrong assumption is a hard trap. The crash
  path only ran when the app already had a problem to report, so neither the suite
  nor the release pipeline's launch check ever reached it.
- **The cleanup afterwards** removes the `TippiTests.*` preference domains a run
  leaves behind. In-process teardown cannot win here: `cfprefsd` writes the domains
  back from its cache after the test process exits, so the step belongs behind the
  run. Without it they accumulate — 671 had piled up before this was noticed, which
  makes `defaults domains` useless on the machine where you go looking when a
  preference bug is being chased.

### Autocomplete quality bench

Before changing how autocomplete talks to the model (prompt, context length,
temperature, model), run the blind comparison bench against the local MLX server:

```bash
python3 scripts/autocomplete-pruefstand.py --out ~/Desktop/pruefstand.md
```

It sends 20 German sentence starts through today's request and a candidate variant
and writes a shuffled side-by-side sheet plus a `-zuordnung.json` key to unblind it.
Decide by the sheet, not by a single example. Variants that were measured and ruled
out are listed in the script header (raw completion with the chat model; Gemma base
models that don't load in mlx-lm) — don't retry them without a new reason.

**Changing the dictation punctuation rule (`DictationPunctuation.swift`):** read the sentences in `scripts/satzzeichen-pruefstand/saetze.txt` aloud in one recording (2 s pause between sentences), split it with `python3 scripts/satzzeichen-pruefstand.py --zerlege <recording> <folder>` (matches pieces by content, not by count), run the bench `python3 scripts/satzzeichen-pruefstand.py <folder>` (Parakeet v3/Ultra, Apple, then cleanup with the real prompt; helper `satzzeichen-roh` in `scripts/parakeet-vergleich`), and measure the rule alone with `python3 scripts/satzzeichen-regel.py <folder>` (removes every “?” and “:” first). Baseline 2026-12-06: questions 19/19, colons 4/5, no false question marks. Unit tests: `DictationPunctuationTests`.

**Speech recognition, v3 against Ultra:** `bash scripts/parakeet-vergleich.sh <folder> --modelle v3,ultra --sprache de --texte` transcribes pairs `name.wav` + `name.txt` (16 kHz mono, reference text) with both Parakeet models and prints word error rate and time per file. Missing models are only downloaded with `--laden`. `--eichsatz <folder>` creates synthetic sentences with the system voice to check the tool itself — never decide on those. Measured 2026-10-27 on eight own German sentences: v3 11.5 %, Ultra 13.7 %. `--vokabular <file>` (2026-11-21) also measures FluidAudio’s CTC vocabulary boosting on the same v3 run, once with FluidAudio defaults and once with dictation thresholds, and reports the name hit rate and wrongly inserted names (`vokabular-beispiel.txt` shows the format). Own recordings (2026-12-07): read the sentences in `scripts/parakeet-vergleich/diktat-saetze.txt` aloud, one voice memo per sentence, drop the memos into a folder and run `bash scripts/parakeet-vergleich.sh --aufnahmen <folder>`; it sorts them by creation time and writes `satz-NN.wav` (16 kHz mono) + `satz-NN.txt`, and stops if the count doesn't match. `--whisper small,turbo` also measures Whisper through the `whisper-cli` of the installed Tippi app.

**Changing the reply-by-voice prompt or its local model:** run `python3 scripts/antwort-pruefstand.py --mlx <model-id>` (prompt read live from `ReplyByVoice.swift`; `--nur-steuer` while tuning, held-back cases in `scripts/antwort-pruefstand-abnahme.json`, `--gegenprobe` must catch all 14 known-bad answers). Baseline 2026-11-19: `gemma-4-e2b-it-4bit` 8/9 + 3/5 in 0.4 s. To see where an app keeps its text for the context reader: `defaults write com.tippi.app dictation.reply.measure -bool true`, trigger once, read `log show --predicate 'subsystem == "com.tippi.app" AND category == "reply-context"'` (names and counts only), then `defaults delete com.tippi.app dictation.reply.measure`.

**Changing the Anthropic default model or the dictation cleanup prompt:** run both benches. `python3 scripts/modell-pruefstand.py <model-id>` checks the built-in prompts, `python3 scripts/diktat-pruefstand.py <model-id>` checks the dictation cleanup (`defaultPostProcessPrompt`, read live from the code): 12 tuning cases plus 6 held-back cases in `scripts/diktat-pruefstand-abnahme.json` — don't tune the prompt against those (`--nur-steuer` while tuning). The first bench alone is not enough: on 2026-10-28 both Haiku models scored 20/20 there, while Haiku 5.5 still kept German filler "also"/"genau" in dictations. Result after the prompt fix: Haiku 5.5 18/18 (0.85 s), Haiku 4.5 17/18 (0.67 s). Both benches take request extras as a second argument for a candidate that needs a different request shape, e.g. `python3 scripts/diktat-pruefstand.py claude-sonnet-5-5 '{"thinking":{"type":"between_tools"}}'` (Sonnet 5.5 rejects `disabled`; measured 2026-12-07: 34/36 vs Sonnet 5 36/36, so Sonnet 5 stays). Both benches only talk to Anthropic.

**Apple Intelligence with Tippi's prompts:** `scripts/apple-intelligence-messung/main.swift` reads the dictation cleanup prompt and the built-in prompts live from the code and sends them to the on-device model (time, result, refused yes/no). Run it on a Mac with Apple Intelligence switched on.

**Dictation modes and insertion, what really happened:** `log stream --predicate 'subsystem == "com.tippi.app" AND (category == "modes" OR category == "insert-fit")' --info` shows the modifier bits Tippi saw, the slot it picked, and whether the field at the cursor was readable. No text is logged.

**Careful:** `make build` stops a running Tippi (`pkill -x Tippi`), including the installed release. Restart it afterwards with `open -a /Applications/Tippi.app`.

For a number instead of a judgement, `scripts/autocomplete-messung/` cuts real text
at random points (half of them mid-word) and counts how often the suggestion hits the
actual next word:

```bash
cd scripts/autocomplete-messung
python3 -I korpus.py <folder with markdown notes> korpus.json   # German prose paragraphs
mlx_lm.server --model mlx-community/gemma-4-e2b-it-4bit --port 8094   # own server, never the one Tippi uses
~/.local/share/uv/tools/mlx-lm/bin/python -I messung.py korpus.json --n 80 --varianten A,DZ2
~/.local/share/uv/tools/mlx-lm/bin/python -I satzanfang.py      # lines that are a single sentence
osascript tippen.applescript "Vielen Dank für deine schnelle Antw"   # end-to-end in TextEdit (Developer-ID build)
```

The mlx-lm venv is needed for the tokenizer (variants D*). Never point these at the
server Tippi started: the plain step-by-step variant `D` hangs mlx-lm 0.31.3/0.32.0
(request = previous request + generated token), `DZ2` is the one Tippi ships.
`korpus.json` holds your own text — it stays out of the repo.

Head-to-head against another autocomplete app (e.g. Cotypist) in TextEdit, one ⇥ per cut point:

```bash
defaults write -g NSDocumentSaveNewDocumentsToCloud -bool false     # REQUIRED, see below
defaults write -g NSAutomaticSpellingCorrectionEnabled -bool false  # the correction bubble blocks AppleScript
python3 -I vergleich.py <Name> 40      # only one autocomplete app running at a time
defaults delete -g NSDocumentSaveNewDocumentsToCloud; defaults delete -g NSAutomaticSpellingCorrectionEnabled
```

With iCloud enabled, TextEdit saves every new document to iCloud Drive even with
`close … saving no` (measured 2026-10-13: 85 test documents); `vergleich.py` refuses to start
unless the first setting is off. TextEdit is sandboxed — it can't open test files from `/tmp`.
Results (`ergebnis-*.json`) contain words from your own text and stay out of the repo.

## Development setup

**Metal Toolchain required (since 2.27.0).** The in-process autocomplete engine pulls in
`mlx-swift`, whose Metal shaders Xcode compiles during the build. On a fresh Mac:

```bash
xcodebuild -downloadComponent MetalToolchain   # ~840 MB, once per Mac
```

Without it the build stops with “cannot execute tool 'metal' due to missing Metal Toolchain”.
`swift build` on the command line cannot compile the shaders — always build with Xcode/`xcodebuild`.
`make build` quits a running Tippi first; to build without that, run `xcodegen generate` and
`xcodebuild -project Tippi.xcodeproj -scheme Tippi -configuration Release -derivedDataPath ./build build`.

```bash
git clone https://github.com/miwixyz/Tippi.git
cd Tippi
brew install xcodegen
make open          # generates Tippi.xcodeproj and opens Xcode
```

Build and run with **⌘R** in Xcode. Unsigned Debug builds work for development but have TCC quirks (Accessibility permission may reset between builds). A signed release build is needed for stable permission testing.

**Stream Deck plugin** (`TippiDeck/`, docs/SECURE-DESIGN-stream-deck.md): Tippi accepts the plugin only when both sides are Developer-ID signed, so test it with `scripts/devid-testbuild.sh` (which signs `tippideck` with its own identifier), turn on Settings → General → Stream Deck and use “Install Plugin …”. Stream Deck only takes a package with a **higher** manifest version than the installed one (same version → `AlreadyInstalled`, nothing changes); `scripts/bump-version.sh` keeps the manifest in step with `MARKETING_VERSION` (with `--commit` the manifest goes into the bump commit too; before 2.41.5 it was left unstaged), and `release.sh` checks it. Profiles are generated and committed: `python3 -I tools/deck-profiles.py TippiDeck/dev.mwlr.tippi.deck.sdPlugin/profiles`. The icons in `imgs/` (design language “Glas”) come from the maintainer's Stream Deck design generator outside this repo and are committed as PNGs – please don't redraw or regenerate them here; open an issue if an icon is missing or a new action needs one (image names and states must match `manifest.json`, `StreamDeckTests` checks that). Stream Deck rejects layouts with overlapping fields without any visible error (only in `~/Library/Logs/ElgatoStreamDeck/StreamDeck.log`); `StreamDeckTests` guards that.

**Testing anything that needs Accessibility** (selection bar, snippets, text replacement) next to an installed Tippi release: run `scripts/devid-testbuild.sh`, then `open /tmp/tippi-devid/export/Tippi.app`. If that folder still holds an older test build, the script stops instead of overwriting it: run it again with `OUT=<new path> scripts/devid-testbuild.sh` and open `<new path>/export/Tippi.app`. macOS keeps a single Accessibility entry per bundle ID and checks it against the signing certificate. `make build` signs with Apple Development and therefore does **not** satisfy the grant the installed Developer-ID release holds — it runs without the permission. The script produces a Developer-ID build (archive + export + re-sign, no notarization, nothing published) that uses the existing grant as is.

**Screenshots of settings tabs for the docs** (without touching the installed Tippi): `sh scripts/bild-test.sh` builds a Debug copy with its own bundle ID `dev.mwlr.tippi.bild` into `~/Applications` — no hotkeys, event taps, dictation, Sparkle or iCloud, but a command socket (`debug.sock`, Debug builds only) that only the Developer-ID-signed `build-dev/tippictl` may use: `tippictl status`, `tippictl snapshot einstellungen|hilfe|ueber|schnellnotizen|dateiaufgaben`, `tippictl appearance light|dark|system`. Design and threat model: `docs/SECURE-DESIGN-befehlskanal.md`. Release binaries must contain none of it (`strings …/MacOS/Tippi | grep -c debug.sock` = 0).

**Is a clipboard paste arriving?** Where an app ignores the Accessibility write (Apple Mail), Tippi pastes via ⌘V and logs one line per paste: `/usr/bin/log show --last 1h --predicate 'subsystem == "com.tippi.app" AND category == "insert"' | grep "paste check"` — wait time for the text field, its role, whether its value was readable, and `landed` / `notLanded` / `unknown`. Use `/usr/bin/log`: in zsh, plain `log` is a shell builtin and prints nothing useful (measured 2026-10-30).

**Release notes in the update window:** `make release` runs `scripts/release-notes.py`, which turns this version's CHANGELOG section (without "Intern") into an HTML file next to the archive; `generate_appcast --embed-release-notes` puts it into the appcast and Sparkle shows it in the update window. Without a CHANGELOG section for the version the release stops — on purpose.

**Which background watchers are active** (e.g. does Pause really stop snippets?): `swiftc -O scripts/eventtaps.swift -o /tmp/eventtaps && /tmp/eventtaps $(pgrep -x Tippi)` lists Tippi's event taps with their event mask. Snippets = keys + mouse clicks (`0x200040a`), a dictation hotkey with a tap trigger = keys + modifiers (`0x1400`). Measured 2026-10-19: paused → only the dictation tap remains.

For voice features, build `whisper-cli` once:

```bash
brew install cmake
make prepare-binary   # builds whisper-cli statically and places it in Tippi/Helpers/
```

## Tests never touch the real preferences

The test host **is** the installed app — same bundle ID, same preferences file. A test that
writes `UserDefaults.standard` overwrites the user's real settings. Until 2026-09-25 one test
deleted the dictation mode on every `make test`, so after every update "single key" was gone.

- Settings types expose a swappable `store` (`DictationSettings.store`, `ScreenOCRSettings.store`);
  tests set it to a `ThrowawayDefaults` suite in `setUp` and back to `.standard` in `tearDown`.
- `make test` guards this: `scripts/real-defaults-guard.sh` snapshots Tippi's feature settings
  before the run and fails if any changed afterwards.

## Documentation is part of the release

`make release` runs `scripts/docs-release-gate.sh` and **stops** if the docs did
not move with the code. Compared against the previous tag:

| If this changed | then this must have changed |
|---|---|
| a new `.swift` file was added | `ARCHITECTURE.md` lists it |
| `Tippi/UI`, `Tippi/Core`, `Tippi/LLM` | some `settings.help.*Body` other than What's New, in **both** languages (compared as parsed values, so a change in a multi-line Help text counts) |
| `Makefile` or `scripts/` | `CONTRIBUTING.md` |
| `Tippi/UI` or `Tippi/Core` | `README.md` **and** `docs/index.html` |

The gate cannot judge whether the prose is any good — no script can. It checks
the one thing that is checkable: whether the documentation moved at all.

Skipping is allowed, but only out loud:

```bash
RELEASE_DOC_WAIVER="refactor only, no user-visible change" make release
```

The reason is printed into the release output, so a skipped gate leaves a trace
instead of a silence.

**Why it is a gate and not a reminder:** release.sh used to print a polite
"confirm by hand" line on every run. On 2026-09-20 six releases shipped, the
line printed six times, and nothing was confirmed — the in-app Help fell five
versions behind. Run against those releases afterwards, this gate blocks all
three of the ones that needed it and names each gap.

`scripts/docs-drift-check.sh` (also part of `make release`) compares hard numbers
in the docs with the code. Since 2.20.1 it checks the website too: the provider
and built-in prompt tiles in `docs/index.html` against `LLMRouter.allProviders`
and the built-in prompts, every visible version number against
`MARKETING_VERSION`, EN/DE `data-lang` parity, and that no page in `docs/` loads
external scripts or fonts (the privacy policy promises that). Every global hotkey
must have a row in the comparison tables of `README.md` and `docs/ONE-PAGER.md`; a new
`HotkeyManager` needs its table word mapped in the script (2.39 added `voiceNote` →
"Voice note", 2.45 added `lastDictation` → "Last dictation", 2.50 added
`snippetSearch` → "Snippet Search"; its manager stays declared in `AppDelegate.swift`,
which the script parses, even though the wiring lives in `AppDelegate+SnippetSearch.swift`). The website once
showed 10 of 11 providers and 22 of 24 prompts while this script reported no
drift, because it only read prose. `TIPPI_INDEX_HTML=<file>` checks a copy, for
negative tests. Every `HotkeyManager` in `AppDelegate` must map to a word in the
comparison tables of README and ONE-PAGER; the mail dictation hot key (2.21) maps
to "email" in the dictation row.

## Recording a demo

`scripts/record-demo.sh` records a real demo of the installed app: it opens
TextEdit with sample text, triggers the prompt popup, runs "Improve", inserts an
emoji and screen-records the whole thing to `~/Downloads/tippi-demo-<time>.mov`
(plus a `.json` with the window position for cropping). It reads your actual
hotkeys and UI language from Tippi's preferences, so a customized hotkey works.
Terminal needs Screen Recording and Accessibility permission; the script opens
the right System Settings pane if one is missing. Do not touch mouse or keyboard
while it runs (~30 s).

## Building a signed release

A Developer ID–signed and Apple-notarized DMG is required for stable distribution.

### One-time setup

1. **Apple Developer Program** membership ($99/year)

2. **Developer ID Application certificate** — create at [developer.apple.com](https://developer.apple.com) and install in Keychain

3. **App-specific password** — create at [appleid.apple.com](https://appleid.apple.com) → Sign-In and Security → App-Specific Passwords

4. **notarytool credentials profile:**

   ```bash
   xcrun notarytool store-credentials tippi-notary \
       --apple-id you@example.com \
       --team-id YOUR_TEAM_ID \
       --password "xxxx-xxxx-xxxx-xxxx"
   ```

5. **Sparkle CLI tools** — download `Sparkle-X.Y.Z.tar.xz` from [sparkle-project/Sparkle releases](https://github.com/sparkle-project/Sparkle/releases), extract, copy `bin/generate_appcast` to `~/Developer/sparkle-tools/bin/`

6. **`release.env`** — copy from `release.env.example` and fill in your values:

   ```bash
   DEVELOPER_ID="Developer ID Application: Your Name (YOUR_TEAM_ID)"
   NOTARY_PROFILE="tippi-notary"
   VERSION="1.0.0"
   ```

7. **If you forked the repo**, update the Gist ID and GitHub repo slug in `scripts/release.sh` (lines near the `gh gist edit` and `gh release create` calls).

### Running the pipeline

```bash
make release
```

`scripts/release.sh` runs the full pipeline:

Two pre-flight rules since v2.16 (code audit 2026-09-27): the Sparkle
`generate_appcast` tool must exist **before** anything is built or published
(checked only when publishing; `--no-publish` skips it), and the launch check
passes only a clean exit — any crash code (133 trap, 134 abort, 137 SIGKILL)
stops the release instead of printing ✓.

Since v2.16.1: `make test` runs the real-settings guard and the test-domain
cleanup **even when a test fails** (exit code of the test run is kept);
`release.sh` tags the built commit (`--target`), stops on a failed `git fetch`
or an invalid signature; `prepare-binary.sh` refuses a whisper.cpp checkout that
is not the pinned, clean version and fails on non-system dylibs;
`prune-releases.sh` and `docs-drift-check.sh` fail instead of reporting success
when `gh` or a doc file is missing.

Since v2.41.7 (code audit 2026-11-18): `release.sh` stops before the build when
tracked files are modified or new files sit in `Tippi/`, `TippiDeck/`,
`TippiTests/` or `project.yml` — the app is built from the working tree but the
tag points at the pushed commit. A stray file at the repo root (e.g. `AGENTS.md`)
does not stop it. `generate_appcast` errors are no longer hidden, and the
release fails if the version's appcast entry has no `sparkle:edSignature`.

Since v2.39.2: every build (`make test`, `make build`, `make release`,
`scripts/devid-testbuild.sh`) registers its copy with LaunchServices as an owner
of `tippi:` and `com.tippi.app`, so `tippi://schnellnotiz` could open a build
copy instead of the installed app. `scripts/unregister-build-copies.sh` removes
every copy outside `/Applications`, then checks that only the installed app is
left (exit 1 otherwise). `release.sh` runs it at the end; after test builds run
`make unregister-builds`.

Since v2.23.0: the emoji-database check (`generate-emoji-data.py --check`) only
downloads the pinned Unicode sources from `raw.githubusercontent.com` when
`Tippi/Resources/emoji-data.json` or the generator changed since the last release
tag — that tag already passed the same check, and the skip is printed, not silent.
`EMOJI_CHECK_FORCE=1 make release` always runs the full check. Reason: on
2026-10-05 a network filter blocked only that host and stopped a release whose
emoji files were byte-identical to the previous one.

For visual checks before a release, `./scripts/sichttest.sh <name>` builds an
isolated copy "Tippi Test" (own bundle ID `com.tippi.app.sichtpruefung`, App Sandbox,
no iCloud) and measures that it touches neither the iCloud notes nor
`~/Library/Application Support/Tippi/Notes` — the folder the real Tippi migrates into
iCloud. Quit the real Tippi first; reopening the copy shows the notes window.

**Debug repro harnesses** (Debug builds only, `#if DEBUG` in `AppDelegate`, inert
without the environment variable — verified absent from release binaries). Launch the
sichttest copy with the variable and bring it to the front from the shell; no click needed:

```bash
APP="build/testbuild-<date>-<name>/Tippi Test.app"
open --env TIPPI_REPRO_NOTES_DICTATION=1 --stdout /tmp/repro.log --stderr /tmp/repro.log "$APP"
osascript -e 'tell application "Tippi Test" to activate'   # the hook waits until Tippi is active
grep REPRO /tmp/repro.log
```

| Variable | Replays | Pass |
|---|---|---|
| `TIPPI_REPRO_NOTES_DICTATION` | 5× end of a dictation into a note: indicator recording → transcribing → provider, insert, hide, toast | `REPRO: fertig ohne Absturz` |
| `TIPPI_REPRO_IDLE_CPU` | `toast` and/or `indicator`: show the confirmation toast / recording indicator once and hide it, then measure idle CPU (`top -pid`) | log `REPRO_IDLE_CPU gezeigt`; CPU back to ~0 % |
| `TIPPI_REPRO_NOTES_SELECTION` | double-click on a word in a note via `NSApp.postEvent` (runs through the text view's real mouse tracking) | `leisteErschienen=true` |

Pitfalls: the test copy has no Accessibility grant (the selection harness bypasses
that check); the action bar closes after ~0.5 s with "pointer left" because the real
pointer is elsewhere — so the harness measures *appeared*, not *still visible*. Quit
with `osascript -e 'quit app "Tippi Test"'`.

| Step | What happens |
|------|-------------|
| 1 | `make prepare-binary` — builds static `whisper-cli` |
| 2 | `xcodegen generate` — creates `Tippi.xcodeproj` |
| 3 | `xcodebuild` Release — hardened runtime, Developer ID, build number from `git rev-list --count HEAD` |
| 4 | `whisper-cli` injected into `Contents/MacOS/` |
| 5 | Sparkle nested signing (XPC binaries → bundles → framework → app, inside-out) |
| 6 | DMG created via `hdiutil` |
| 7 | DMG signed |
| 8 | Apple notarization via `xcrun notarytool submit --wait` (~3–10 min) |
| 9 | Notarization ticket stapled |
| 10 | GitHub Release created, DMG uploaded |
| 11 | `generate_appcast` updates `appcast.xml`, Gist updated **and verified against the Gist API** |

### The appcast step needs the `gist` scope — and it is easy to lose

The appcast lives in a GitHub Gist. Updating it requires a token with the
**`gist`** scope, which `gh`'s own keychain login normally has.

**The trap:** an exported `GITHUB_TOKEN` *overrides* that login. If the exported
token only carries `repo, workflow`, the update fails — and GitHub answers with
**404, not 403**, so the message reads like a deleted Gist rather than a missing
permission.

That happened on 2026-09-21 during the 2.12.0 release. The release itself was
complete — signed, notarised, published — while the appcast stayed on 2.11.9.
**Sparkle would have offered the new version to nobody**, and nothing turned red
beyond one line that looked like an infrastructure hiccup.

`release.sh` now checks the scope, falls back to `gh`'s keychain login, and then
reads the Gist back through the **API** to confirm the version actually landed.
The API, not the raw URL: `gist.githubusercontent.com` sits behind a CDN and
serves the previous content for minutes afterwards. The first version of this
check queried the raw URL after two seconds and failed a release that was
perfectly fine — a false alarm is more expensive than no check, because the next
person routes around it.

If you release from a shell that exports `GITHUB_TOKEN`, either give that token
the `gist` scope or unset it for the release:

```bash
env -u GITHUB_TOKEN make release
```

After the script completes:

```bash
git add appcast.xml && git commit -m "release: vX.Y.Z" && git push
```

Output: `dist/Tippi-<version>.dmg` — signed, notarized, stapled, ready to ship.

### Version bumping

1. Set `VERSION="x.y.z"` in `release.env`
2. Add a `## [x.y.z]` entry to `CHANGELOG.md`
3. Run `make release`

The build number (`CFBundleVersion`) is derived automatically from `git rev-list --count HEAD` — no manual tracking needed. Sparkle compares build numbers (not marketing versions) to decide whether to offer an update.
