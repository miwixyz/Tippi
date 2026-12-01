#!/usr/bin/env bash
#
# docs-drift-check.sh — verifies documentation claims against the CODE as the only truth.
#
# Why this exists: the documentation rule has been in .claude/rules/coding since v1.20.3.
# It was still broken four times on 2026-09-10 — docs/pitch.html carried wrong provider and
# prompt counts for five releases, docs/HANDOVER.md's header said v1.6.0 while the app was
# at v2.1.0. A checklist is a request; a gate is a mechanism.
#
# Principle: neighbouring documents are NOT truth. Everything is compared against the code.
#
# NOTE ON LANGUAGE: comments and output are English, but the SEARCH PATTERNS deliberately
# contain German words ("Anbieter", "Stand", "seit"). ARCHITECTURE.md and docs/HANDOVER.md
# are written in German — dropping those words would silently stop matching half the docs.
# Do not "clean this up".
#
# Exit codes: 0 = no drift · 1 = drift found · 2 = the parser itself broke (script bug, not a docs bug)

set -euo pipefail

REPO="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$REPO"

FAILURES=0
ok()  { printf '  ✓ %s\n' "$*"; }
bad() { printf '  ❌ %s\n' "$*"; FAILURES=$((FAILURES + 1)); }
die() { printf '\n🛑 %s\n' "$*" >&2; exit 2; }

# CHANGELOG.md and PRD.md are absent on purpose: both are historical documents whose old
# numbers are correct. PRD.md is explicitly marked as the May scope and is not updated.
#
# TIPPI_INDEX_HTML points every check at a copy of the website instead of docs/index.html.
# Exists only for negative tests ("remove a tile — does the gate go red?") without touching
# the tracked file. Unset in normal runs and in release.sh.
INDEX_HTML="${TIPPI_INDEX_HTML:-docs/index.html}"
DOCS=(README.md ARCHITECTURE.md CLAUDE.md docs/HANDOVER.md docs/ONE-PAGER.md "$INDEX_HTML")
# A renamed or deleted doc used to drop out of every check silently
# (`grep … 2>/dev/null || true`) — the check shrank without saying so (audit 2026-09-27).
for d in "${DOCS[@]}"; do
  [ -f "$d" ] || die "Doc file missing: $d — renamed or deleted? Update DOCS in this script."
done

# ── 1. Read the truth from the code ───────────────────────────────────────────

PROVIDERS=$(awk '
  /static let allProviders: \[LLMProvider\] = \[/ { inblock = 1; next }
  inblock && /^[[:space:]]*\]/                    { exit }
  inblock && /Provider\(\)/                       { n++ }
  END { print n + 0 }
' Tippi/LLM/LLMRouter.swift)

# NOT DemoPrompt.all — that is builtIn PLUS the user's own prompts, so it differs per
# install. The documented number refers to builtIn, minus multi-step chains.
BUILTIN_BLOCK=$(awk '
  /^[[:space:]]*static var builtIn: \[DemoPrompt\]/          { inblock = 1; next }
  inblock && /^[[:space:]]*(private )?static (func|var|let)/ { exit }
  inblock
' Tippi/UI/PromptPopup/DemoPrompt.swift)

BUILTIN=$(printf '%s\n' "$BUILTIN_BLOCK" | grep -c 'id: "' || true)
CHAINS=$(printf '%s\n' "$BUILTIN_BLOCK"  | grep -c 'pipeline:' || true)
PROMPTS=$((BUILTIN - CHAINS))

VERSION=$(grep -E 'MARKETING_VERSION:' project.yml | head -1 | sed -E 's/.*"([^"]+)".*/\1/')

# Sanity gates. A parser that finds nothing must NOT pass as "no drift" — that would be
# exactly the silent failure this script is meant to prevent.
[ "${PROVIDERS:-0}" -ge 2 ] || die "Parser broken: found $PROVIDERS providers in LLMRouter.swift. Did the structure change?"
[ "${BUILTIN:-0}"   -ge 2 ] || die "Parser broken: found $BUILTIN builtIn prompts in DemoPrompt.swift. Did the structure change?"
[ -n "${VERSION:-}" ]       || die "Parser broken: cannot read MARKETING_VERSION from project.yml."

printf '\n▶ Truth from the code\n'
ok "$PROVIDERS providers · $PROMPTS prompts ($BUILTIN builtIn − $CHAINS chain(s)) · version $VERSION"

MINOR="${VERSION%.*}"   # 2.2.0 -> 2.2, the granularity feature markers use

# ── 2. Recognise historical lines ─────────────────────────────────────────────
# Roadmap and changelog-style lines quote old numbers on purpose ("v1.14.x — now 10
# providers"). Those are correct. Reporting them would make someone "fix" accurate history —
# the case described in CLAUDE.md: a checker warning is not the same as a data error.
is_historical() {
  printf '%s' "$1" | grep -qE 'v[0-9]+\.[0-9]+|drift-ok|seit |Stand [0-9]{4}-'
}

# ── 3. Verify numeric claims ──────────────────────────────────────────────────
check_claims() {
  local label="$1" expected="$2" pattern="$3"
  local found=0 skipped=0
  printf '\n▶ %s (expected: %s)\n' "$label" "$expected"

  while IFS= read -r hit; do
    local file="${hit%%:*}" rest="${hit#*:}"
    local lineno="${rest%%:*}" text="${rest#*:}"

    if is_historical "$text"; then
      skipped=$((skipped + 1))
      continue
    fi

    local claimed
    claimed=$(printf '%s' "$text" | grep -oiE "$pattern" | grep -oE '[0-9]+' | head -1)
    [ -n "$claimed" ] || continue
    found=$((found + 1))

    if [ "$claimed" != "$expected" ]; then
      bad "$file:$lineno claims $claimed, code says $expected"
      printf '       %s\n' "$(printf '%s' "$text" | sed 's/^[[:space:]]*//' | cut -c1-110)"
    fi
  done < <(grep -rniE "$pattern" "${DOCS[@]}" 2>/dev/null || true)

  [ "$found" -gt 0 ] || die "Parser broken: not a single '$label' mention found in the docs. Did the wording change?"
  ok "$found mention(s) checked, $skipped historical skipped"
}

# Patterns are deliberately narrow:
#   (^|[^0-9.])   -> "6.1 Provider" is a section number, not a count
#   ([^-A-Za-z]|$) -> "Provider-Protocol" is a compound word, not a count
check_claims "Provider count" "$PROVIDERS" '(^|[^0-9.])[0-9]+ (KI-)?(Anbieter|[Pp]roviders?)([^-A-Za-z]|$)'
check_claims "Prompt count"   "$PROMPTS"   '(^|[^0-9.])[0-9]+ (built-in |Built-|Demo-?)?[Pp]rompts?([^-A-Za-z]|$)'

# ── 4. Version in document headers ────────────────────────────────────────────
printf '\n▶ Version in document headers (expected: %s)\n' "$VERSION"
version_hits=0
while IFS= read -r hit; do
  file="${hit%%:*}"; rest="${hit#*:}"; lineno="${rest%%:*}"; text="${rest#*:}"
  claimed=$(printf '%s' "$text" | grep -oE '[0-9]+\.[0-9]+\.[0-9]+' | head -1)
  [ -n "$claimed" ] || continue
  version_hits=$((version_hits + 1))
  if [ "$claimed" != "$VERSION" ]; then
    bad "$file:$lineno header says $claimed, project.yml says $VERSION"
  fi
done < <(grep -rniE '^(Stand|Version|# .*v?[0-9]+\.[0-9]+\.[0-9]+).*[0-9]+\.[0-9]+\.[0-9]+' "${DOCS[@]}" 2>/dev/null || true)
[ "$version_hits" -gt 0 ] && ok "$version_hits version header(s) checked" || ok "no version headers found"

# ── 5. Paths in the ARCHITECTURE tree ─────────────────────────────────────────
# Conservative by design: checks whether a file/folder of that NAME exists at all.
# Catches invented entries (the real case: a "Prompts/" folder that never existed), not
# misplaced ones. Deliberate trade-off — no tree path reconstruction, but no false positives.
printf '\n▶ Paths in the ARCHITECTURE tree\n'
path_checked=0
while IFS= read -r name; do
  path_checked=$((path_checked + 1))
  if ! find Tippi -name "$name" -print -quit 2>/dev/null | grep -q .; then
    bad "ARCHITECTURE.md mentions '$name' — exists nowhere under Tippi/"
  fi
# `+` gehört zum Namen (Swift-Erweiterungsdateien wie `AutocompleteController+AX.swift`);
# ohne ihn las die Prüfung 2026-10-13 „AX.swift" und meldete eine existierende Datei als fehlend.
done < <(grep -v '{' ARCHITECTURE.md | grep -oE '[A-Za-z][A-Za-z0-9_+]*\.swift' | sort -u)

while IFS= read -r dir; do
  path_checked=$((path_checked + 1))
  if ! find Tippi -type d -name "$dir" -print -quit 2>/dev/null | grep -q .; then
    bad "ARCHITECTURE.md mentions folder '$dir/' — exists nowhere under Tippi/"
  fi
done < <(grep -oE '[├└│]──[[:space:]]+[A-Z][A-Za-z0-9_]*/' ARCHITECTURE.md | grep -oE '[A-Z][A-Za-z0-9_]*' | sort -u)

ok "$path_checked path name(s) checked"

# ── 5. Permission coverage (the code asks → the docs must say so) ─────────────
# The real failure this catches (2026-09-11): v2.2.0 added a single-key dictation hot key
# that needs Input Monitoring. README.md said so; docs/index.html and docs/ONE-PAGER.md did
# not. Anyone following the website granted Accessibility, pressed the key, and nothing
# happened — with no error to explain why. Provider counts, prompt counts and version
# headers were all correct, so every dimension above stayed green through it.
#
# Rule: a document that discusses ANY permission must discuss ALL of them. That
# self-calibrates — documents with no setup section (pitch.html, ARCHITECTURE.md) drop out
# on their own, so nobody has to maintain a list of "setup documents" that would itself drift.
printf '\n▶ Permission coverage (code asks → docs must say)\n'

# api-regex :: human label :: doc-regex (German AND English — see the LANGUAGE note at top)
PERMS=(
  'IOHIDCheckAccess|IOHIDRequestAccess|CGPreflightListenEventAccess::Input Monitoring::input monitoring|eingabeüberwachung'
  'AXIsProcessTrusted::Accessibility::accessibility|bedienungshilfen'
  'AVCaptureDevice::Microphone::mikrofon|microphone'
)
ANY_PERM='accessibility|bedienungshilfen|input monitoring|eingabeüberwachung|mikrofon|microphone'

# Only the surfaces a USER is set up by. ARCHITECTURE.md and CLAUDE.md discuss permissions
# too, but for developers — an omission there costs nobody a working hot key. The first cut
# of this check used "any document that mentions a permission" to avoid maintaining a list;
# it promptly flagged both of them. A named list of three is honest; a heuristic that
# misclassifies is the checker-is-broken case CLAUDE.md warns about.
USER_DOCS=(README.md docs/ONE-PAGER.md "$INDEX_HTML")

PERM_DOCS=()
for d in "${USER_DOCS[@]}"; do
  [ -f "$d" ] || continue
  if grep -qiE "$ANY_PERM" "$d" 2>/dev/null; then PERM_DOCS+=("$d"); fi
done

perm_checked=0
if [ "${#PERM_DOCS[@]}" -eq 0 ]; then
  ok "no document discusses permissions — nothing to cross-check"
else
  for entry in "${PERMS[@]}"; do
    api="${entry%%::*}"; rest="${entry#*::}"
    label="${rest%%::*}"; docre="${rest#*::}"
    # Only demand documentation for permissions the code actually requests.
    grep -rqE "$api" Tippi/ 2>/dev/null || continue
    for d in "${PERM_DOCS[@]}"; do
      perm_checked=$((perm_checked + 1))
      grep -qiE "$docre" "$d" 2>/dev/null \
        || bad "$d discusses permissions but never mentions '$label' — the code requests it ($api)"
    done
  done
  ok "$perm_checked permission/document pair(s) checked across ${#PERM_DOCS[@]} document(s)"
fi

# ── 6. Marketing surfaces name the current feature version ────────────────────
# Dimension 4 only sees lines that START with "Stand"/"Version"/"# … v1.2.3". The
# user-facing surfaces have no such header, so on 2026-09-11 both sat on the v2.1.0 feature
# set while project.yml said 2.2.0 — and this script reported no drift at all.
#
# Honest limit: a marker can be bumped without touching a single feature sentence. It cannot
# prove the text is current; it only makes "ship a release without looking at the page" an
# explicit act rather than an oversight. That is the whole claim.
# ── Comparison table covers every hotkey feature ──────────────────────────
#
# Why this exists (2026-09-22): The "what it replaces" table in README and
# ONE-PAGER grew with every feature — except v2.12. Screen OCR shipped with a
# hotkey, a website section and a Help chapter, and had **no row** in either
# table. Nobody noticed for two days, and no gate looked.
#
# The list of features comes from the code (the named HotkeyManager instances
# in AppDelegate), not from a list someone maintains. A NEW hotkey that this
# check does not know about is itself a finding — that is the point. It cannot
# guess marketing wording, so adding a feature means adding a row AND a line in
# the map below. Loud beats silent.
printf '\n▶ Comparison table covers every hotkey feature\n'
# Aufzaehlung mit python3, nicht mit grep+sed: Das erste Muster
# ([a-zA-Z]+HotkeyManager) uebersah den WICHTIGSTEN Hotkey — das
# KI-Umschreiben heisst im Code schlicht `hotkeyManager`, ohne Praefix. Die
# tragende Zeile der Tabelle war damit ungeprueft. Gefunden am 2026-09-22,
# nachdem Michael den ChatGPT-Desktop-Ueberhang in genau dieser Zeile gemeldet
# hatte.
hotkeys=$(python3 - <<'PY'
import re
src = open("Tippi/App/AppDelegate.swift", encoding="utf-8").read()
names = set()
for m in re.finditer(r"let ([a-zA-Z]+) = HotkeyManager\(", src):
    name = m.group(1)
    if not name.lower().endswith("hotkeymanager"):
        continue
    prefix = name[: -len("HotkeyManager")] if name.endswith("HotkeyManager") else ""
    names.add(prefix if prefix else "main")
print(" ".join(sorted(names)))
PY
)
[ -n "$hotkeys" ] || die "Parser broken: no hotkey feature found in AppDelegate.swift — did the HotkeyManager declarations change?"
table_checked=0
for feature in $hotkeys; do
  # Map: code name → the word the tables must contain.
  case "$feature" in
    dictation) needle="Dictation" ;;
    mailDictation) needle="email" ;;    # zweiter Diktat-Hotkey (2.21), steht in der Diktat-Zeile
    translate) needle="translat" ;;     # deckt "translation" und "Translate"
    emoji)     needle="emoji" ;;
    notes)     needle="Notes" ;;
    voiceNote) needle="Voice note" ;;  # ⌃⌥⌘N (2.39), Sprachnotiz an „Eingang“
    lastDictation) needle="Last dictation" ;;  # ⌃⌥⌘V (2.45), Diktat erneut einfügen
    snippetSearch) needle="Snippet Search" ;;  # ⌥⌘B, Bausteinsuche mit förmlicher/lockerer
    reply)     needle="Reply by voice" ;;  # ⌃⌥⌘A (Labs), Antwort per Sprache
    screenOCR) needle="OCR" ;;
    main)      needle="rewriting" ;;   # das KI-Umschreiben, Tippis Kernfeature
    pause)     needle="Pause" ;;       # ⌃⌥⌘P (2.29), Zeile „Silence the helpers“
    *)
      bad "unknown hotkey feature '$feature' — add a comparison row to README.md AND docs/ONE-PAGER.md, then map it in $(basename "$0")"
      continue
      ;;
  esac
  for doc in README.md docs/ONE-PAGER.md; do
    [ -f "$doc" ] || die "Doc file missing: $doc"
    table_checked=$((table_checked + 1))
    # NUR die Vergleichstabelle, erkannt an ihrer Kopfzeile ("In Tippi"), bis
    # zur ersten Leerzeile danach.
    #
    # Die erste Fassung suchte in JEDER Tabellenzeile des Dokuments — und blieb
    # deshalb gruen, als die OCR-Zeile testweise entfernt wurde: Die
    # Roadmap-Tabelle nennt OCR ebenfalls. Gruen aus dem falschen Grund,
    # gefunden durch die Negativprobe. Gescannt wird mit python3, weil `grep`
    # und `awk` in dieser Umgebung ueberschattet sein koennen.
    if ! python3 - "$doc" "$needle" <<'PY'
import sys
doc, needle = sys.argv[1], sys.argv[2].lower()
rows, inside = [], False
for line in open(doc, encoding="utf-8"):
    if not inside:
        if line.startswith("|") and "in tippi" in line.lower():
            inside = True
        continue
    if not line.startswith("|"):
        break
    rows.append(line.lower())
sys.exit(0 if any(needle in r for r in rows) else 1)
PY
    then
      bad "$doc: Vergleichstabelle nennt '${needle}' nicht — Feature '${feature}' hat einen Hotkey, aber keine Zeile in der 'what it replaces'-Tabelle"
    fi
  done
done
ok "$table_checked table row check(s) across $(printf '%s' "$hotkeys" | wc -w | tr -d ' ') hotkey feature(s)"

printf '\n▶ Marketing surfaces mention v%s\n' "$MINOR"
marker_checked=0
if [ -f docs/ONE-PAGER.md ]; then
  marker_checked=$((marker_checked + 1))
  grep -qF "(v$MINOR)" docs/ONE-PAGER.md \
    || bad "docs/ONE-PAGER.md has no '(v$MINOR)' feature marker — page still describes an older release"
fi
if [ -f "$INDEX_HTML" ]; then
  marker_checked=$((marker_checked + 1))
  claimed_html=$(grep -oE 'name="tippi:documented-version" content="[0-9]+\.[0-9]+\.[0-9]+"' "$INDEX_HTML" \
                 | grep -oE '[0-9]+\.[0-9]+\.[0-9]+' | head -1 || true)
  if [ -z "$claimed_html" ]; then
    bad "$INDEX_HTML is missing its <meta name=\"tippi:documented-version\"> marker"
  elif [ "$claimed_html" != "$VERSION" ]; then
    bad "$INDEX_HTML documents $claimed_html, project.yml says $VERSION — review the page, then bump the marker"
  fi
fi
ok "$marker_checked marketing surface(s) checked"

# ── MLX model names in user-facing strings ────────────────────────────────────
# Twice on 2026-09-15 the MLX preset list was replaced and the surrounding prose
# was not: the provider hint still named "Llama 3.2 3B" as the default and
# recommended "8B/14B presets" that had been removed hours earlier. Every other
# check here passed — the version and all counts were correct, only the
# sentences were false.
#
# Scope is deliberately narrow: only strings that describe MLX itself. Cloud
# provider hints may legitimately name hosted models (e.g. via OpenRouter), and the
# general "which model" help discusses models Tippi does not bundle. A first
# draft of this check flagged all six of those and would have had someone
# "correct" accurate text — the failure mode CLAUDE.md warns about.
printf '\n▶ MLX model names in user-facing strings\n'
preset_repos=$(grep -oE 'mlx-community/[A-Za-z0-9._-]+' Tippi/UI/SettingsView.swift | sort -u || true)
if [ -z "$preset_repos" ]; then
  bad "found no mlx-community preset IDs in SettingsView.swift — has the preset list moved?"
else
  preset_lc=$(printf '%s' "$preset_repos" | tr '[:upper:]' '[:lower:]')
  mlx_checked=0
  for strings_file in Tippi/Resources/*.lproj/Localizable.strings; do
    lang=$(basename "$(dirname "$strings_file")")
    mlx_lines=$(grep -E '^"(settings\.providers\.(mlx\.|hint\.mlx)|settings\.help\.(mlx|localModels))' "$strings_file" || true)
    [ -z "$mlx_lines" ] && continue
    while IFS= read -r mention; do
      [ -z "$mention" ] && continue
      mlx_checked=$((mlx_checked + 1))
      squashed=$(printf '%s' "$mention" | tr '[:upper:]' '[:lower:]' | tr -d ' ')
      dashed=$(printf '%s' "$mention" | tr '[:upper:]' '[:lower:]' | tr ' ' '-')
      if ! printf '%s' "$preset_lc" | grep -qE "${squashed}|${dashed}"; then
        bad "$lang describes MLX with \"$mention\", which is not in the SettingsView preset list"
      fi
    done <<EOF
$(printf '%s' "$mlx_lines" | grep -ohE '(Llama|Qwen|Gemma|Phi|Ministral|Mistral)[ -][0-9]+(\.[0-9]+)?' | sort -u || true)
EOF
  done
  ok "$mlx_checked MLX model mention(s) checked against the preset list"
fi

# ── Website: tiles, visible versions, EN/DE parity, no third-party loads ──────
# Why this exists (2026-09-30): the website showed 10 of 11 provider tiles, 22 of 24
# built-in prompt tiles and a hero line saying "v2.18.0" — and this script said
# "No documentation drift". Dimension 3 only reads number WORDS ("11 providers"); a page
# that says the right number and then lists fewer tiles passed. Now the tiles themselves
# are counted, against the same code values as above (PROVIDERS, PROMPTS), never against
# another document.
printf '\n▶ Website tiles in %s\n' "$INDEX_HTML"
provider_tiles=$( { grep -oE 'class="provider( local)?"' "$INDEX_HTML" || true; } | wc -l | tr -d ' ')
builtin_tiles=$( { grep -oE 'class="builtin"' "$INDEX_HTML" || true; } | wc -l | tr -d ' ')
[ "$provider_tiles" = "$PROVIDERS" ] \
  || bad "$INDEX_HTML: $provider_tiles provider tile(s) (class=\"provider\" + class=\"provider local\"), LLMRouter.allProviders has $PROVIDERS"
[ "$builtin_tiles" = "$PROMPTS" ] \
  || bad "$INDEX_HTML: $builtin_tiles built-in prompt tile(s) (class=\"builtin\"), DemoPrompt.builtIn has $PROMPTS without chains"
ok "$provider_tiles provider tile(s), $builtin_tiles built-in tile(s) counted"

# Visible text only. A plain grep for "v3.5" hits SVG path data (`…10.4v3.5…`) — that is
# an attribute, not a version. python3 parses the HTML and skips attributes, <script>,
# <style> and <svg>. Rule: "vX.Y.Z" must equal MARKETING_VERSION exactly; "vX.Y" and
# "Neu in / New in X.Y" must match its major.minor. The page has no roadmap/history section;
# if one appears, old versions there will be flagged — decide then, not now.
printf '\n▶ Versions in visible website text (expected: %s)\n' "$VERSION"
version_mentions=$(python3 - "$INDEX_HTML" <<'PY'
import bisect, re, sys
from html.parser import HTMLParser

class Text(HTMLParser):
    SKIP = {"script", "style", "svg"}
    def __init__(self):
        super().__init__(convert_charrefs=True)
        self.skip, self.buf, self.starts, self.lines, self.pos = 0, [], [], [], 0
    def handle_starttag(self, tag, attrs):
        if tag in self.SKIP: self.skip += 1
    def handle_endtag(self, tag):
        if tag in self.SKIP and self.skip: self.skip -= 1
    def handle_data(self, data):
        if self.skip: return
        self.starts.append(self.pos); self.lines.append(self.getpos()[0])
        self.buf.append(data); self.pos += len(data) + 1   # +1: the " " joiner below

p = Text()
p.feed(open(sys.argv[1], encoding="utf-8").read())
# Joined with a space so text from neighbouring elements cannot fuse into a fake token.
# The lookbehind guards only the bare "v": "…dark.</span><span>Neu in 2.20" must match.
text = " ".join(p.buf)
pattern = re.compile(r"(?:(?<![\w.])v|\b(?:Neu|New) in\s+)(\d+\.\d+(?:\.\d+)?)(?![\w.]*\d)")
for m in pattern.finditer(text):
    line = p.lines[bisect.bisect_right(p.starts, m.start()) - 1]
    print(f"{line}\t{m.group(1)}\t{' '.join(m.group(0).split())}")
PY
) || die "Parser broken: python3 could not read the visible text of $INDEX_HTML."
visible_checked=0
while IFS=$'\t' read -r lineno claimed shown; do
  [ -n "$lineno" ] || continue
  visible_checked=$((visible_checked + 1))
  if [[ "$claimed" == *.*.* ]]; then
    [ "$claimed" = "$VERSION" ] \
      || bad "$INDEX_HTML:$lineno shows \"$shown\", project.yml MARKETING_VERSION is $VERSION"
  else
    [ "$claimed" = "$MINOR" ] \
      || bad "$INDEX_HTML:$lineno shows \"$shown\", expected major.minor $MINOR (MARKETING_VERSION $VERSION)"
  fi
done <<< "$version_mentions"
ok "$visible_checked visible version mention(s) checked (plus the documented-version meta above)"

# Every visible sentence exists twice, once per language. A missing twin shows an empty
# spot to one half of the readers — nothing else here would notice.
printf '\n▶ EN/DE parity in %s\n' "$INDEX_HTML"
lang_en=$( { grep -oE 'data-lang="en"' "$INDEX_HTML" || true; } | wc -l | tr -d ' ')
lang_de=$( { grep -oE 'data-lang="de"' "$INDEX_HTML" || true; } | wc -l | tr -d ' ')
[ "$lang_en" -gt 0 ] || bad "$INDEX_HTML: no data-lang=\"en\" element at all — has the language switch changed?"
[ "$lang_en" = "$lang_de" ] \
  || bad "$INDEX_HTML: $lang_en data-lang=\"en\" element(s) vs. $lang_de data-lang=\"de\" — every text needs its twin"
ok "$lang_en EN / $lang_de DE element(s)"

# docs/datenschutz.html promises that the site loads nothing from third parties. One CDN
# script or Google Fonts link breaks that promise without any visible change.
printf '\n▶ No third-party scripts or fonts in docs/*.html\n'
HTML_FILES=()
for f in docs/*.html; do
  [ "$f" = docs/index.html ] && f="$INDEX_HTML"
  HTML_FILES+=("$f")
done
ext_checked=0
for f in "${HTML_FILES[@]}"; do
  ext_checked=$((ext_checked + 1))
  while IFS= read -r hit; do
    [ -n "$hit" ] || continue
    bad "$f:${hit%%:*} loads from a third party — the privacy policy promises it does not"
    printf '       %s\n' "$(printf '%s' "${hit#*:}" | sed 's/^[[:space:]]*//' | cut -c1-110)"
  done < <(grep -niE '<script[^>]*src=["'\'']?(https?:)?//|<link[^>]*href=["'\'']?(https?:)?//[^"'\'' >]*\.(css|woff2?|ttf|otf)|fonts\.googleapis|fonts\.gstatic|cdnjs|@import[[:space:]]+url\(["'\'']?(https?:)?//' "$f" || true)
done
ok "$ext_checked HTML file(s) checked"

# ── Result ────────────────────────────────────────────────────────────────────
printf '\n'
if [ "$FAILURES" -eq 0 ]; then
  printf '✅ No documentation drift.\n'
  exit 0
fi
printf '🛑 %s documentation drift finding(s). The code is the truth — update the docs, not the code.\n' "$FAILURES"
exit 1
