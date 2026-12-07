#!/bin/bash
# Parakeet v3 gegen Parakeet Ultra: Wortfehlerrate und Rechenzeit an eigenen Aufnahmen.
#
#   bash scripts/parakeet-vergleich.sh <ordner> [--modelle v3,ultra] [--sprache de|auto] [--laden] [--texte]
#   bash scripts/parakeet-vergleich.sh --eichsatz <ordner>
#   bash scripts/parakeet-vergleich.sh --aufnahmen <ordner>      # Sprachmemos → satz-NN.wav + .txt
#   bash scripts/parakeet-vergleich.sh <ordner> --vokabular … --whisper small,turbo --texte
#   bash scripts/parakeet-vergleich.sh <ordner> --modelle v3 --vokabular scripts/parakeet-vergleich/vokabular-beispiel.txt --texte
#
# --vokabular (2026-11-21, Anlass Hex): misst zusaetzlich FluidAudios CTC-Vokabular-Boosting
# (VocabularyBoostingSession, CTC 110M ≈ 98 MB) in zwei Stufen — „Std“ (FluidAudio-Standard)
# und „Dikt“ (cbw 0, Aehnlichkeit 0,7) — auf derselben Erkennung, plus Namens-Trefferquote
# und „falsch eingesetzt“ (ein richtig gehoertes Wort wurde zum Namen gemacht).
# Basiswerte 2026-11-21, MacBook Air M5, 10 synthetische Saetze (Anna, NUR Eichung), v3:
#   ohne Boosting  WER 11,4 % · Namen 3/12 · falsch 0 · 0,17 s je Satz
#   Std            WER  3,8 % · Namen 10/12 · falsch 1 („Tipps“ → „Tippi“) · +0,06 s
#   Dikt           WER  8,6 % · Namen 5/12 · falsch 0 · +0,06 s
#
# <ordner> enthaelt Paare name.wav + name.txt (Referenztext). Fehlende Modelle werden nur
# mit --laden heruntergeladen (v3 ≈ 470 MB, Ultra ≈ 630 MB; Ablage wie bei Tippi unter
# ~/Library/Application Support/FluidAudio/Models).
#
# --eichsatz erzeugt synthetische deutsche Testsaetze mit der Systemstimme „Anna“ (say +
# afconvert, 16 kHz mono WAV). NUR zum Eichen des Werkzeugs: Eine Computerstimme spricht
# sauber, ohne Raumhall, Dialekt oder Zoegern — das Ergebnis sagt nichts darueber, welches
# Modell bei echten Diktaten besser ist. Entscheiden nur an eigenen Aufnahmen.
#
# Eigene Aufnahmen: in Tippi liegt die Aufnahme nach dem Diktat nicht mehr vor (wird
# geloescht). Also z. B. mit QuickTime/Sprachmemos aufnehmen, dann:
#   afconvert -f WAVE -d LEI16@16000 -c 1 aufnahme.m4a name.wav
# und den gesprochenen Text als name.txt danebenlegen (so geschrieben, wie er dastehen soll).
#
# --aufnahmen (2026-12-07) nimmt das ab: Michael liest die Saetze aus
# parakeet-vergleich/diktat-saetze.txt der Reihe nach vor (je Satz ein Sprachmemo) und
# zieht die Memos in <ordner>. Die Audiodateien werden nach Entstehungszeit sortiert,
# zu satz-NN.wav (16 kHz mono) umgewandelt und bekommen den NN-ten Satz als satz-NN.txt.
# Stimmt die Anzahl nicht, bricht es ab (ein wiederholter Satz verschiebt sonst alles).
# --whisper small,turbo misst Whisper ueber das whisper-cli der installierten Tippi-App mit.
set -euo pipefail
HIER="$(cd "$(dirname "$0")" && pwd)"
PAKET="$HIER/parakeet-vergleich"

eichsatz() {
    local ziel="$1"
    command -v say >/dev/null && command -v afconvert >/dev/null || { echo "✗ say/afconvert fehlen (macOS-Bordmittel)"; exit 1; }
    say -v '?' | /usr/bin/grep -q '^Anna ' || { echo "✗ Stimme „Anna“ nicht installiert (Systemeinstellungen → Bedienungshilfen → Gesprochene Inhalte)"; exit 1; }
    mkdir -p "$ziel"
    local i=0
    while IFS= read -r satz; do
        [ -n "$satz" ] || continue
        i=$((i + 1))
        local name; name=$(printf 'eich-%02d' "$i")
        printf '%s\n' "$satz" > "$ziel/$name.txt"
        say -v Anna -o "$ziel/$name.aiff" "$satz"
        afconvert -f WAVE -d LEI16@16000 -c 1 "$ziel/$name.aiff" "$ziel/$name.wav"
        rm -f "$ziel/$name.aiff"
    done <<'SAETZE'
Hallo Patrik, kurz zum Stand beim neuen Kinoprogramm für nächste Woche.
Bitte schick mir die Liste mit den Vorstellungen bis morgen Mittag.
Ich habe die Datei gestern Abend noch einmal überarbeitet und hochgeladen.
Der Termin mit dem Kinobetreiber verschiebt sich leider auf Donnerstag.
Können wir die Trailer für den Familienfilm schon am Wochenende zeigen?
Die Spracherkennung läuft komplett auf dem Mac, ohne Verbindung ins Internet.
Danach öffnest du die Einstellungen und schaltest die Vorschau ein.
Vielen Dank für die schnelle Rückmeldung, das hilft mir sehr weiter.
Wir brauchen noch ein Plakat, ein paar Bilder für Instagram und einen kurzen Text.
Liebe Grüße aus München und bis bald.
SAETZE
    echo "✓ $i synthetische Paare in $ziel — nur zum Eichen, keine Entscheidungsgrundlage"
}

aufnahmen() {
    local ordner="$1" liste="$PAKET/diktat-saetze.txt"
    local saetze=() dateien=() zeile
    while IFS= read -r zeile; do
        case "$zeile" in ''|'#'*) continue ;; esac
        saetze+=("$zeile")
    done < "$liste"
    # Audiodateien nach Entstehungszeit (Sprachmemos: .m4a / .qta), schon erzeugte satz-NN.wav nicht
    while IFS= read -r zeile; do dateien+=("$zeile"); done < <(
        find "$ordner" -maxdepth 1 -type f \( -iname '*.m4a' -o -iname '*.qta' -o -iname '*.mp4' -o -iname '*.aiff' -o -iname '*.wav' \) \
            ! -name 'satz-*.wav' -exec stat -f '%B %N' {} + | sort -n | cut -d' ' -f2-)
    if [ "${#dateien[@]}" -ne "${#saetze[@]}" ]; then
        echo "✗ ${#dateien[@]} Aufnahmen, aber ${#saetze[@]} Saetze in $liste"
        echo "  → ZU TUN: je Satz genau eine Aufnahme (wiederholte Versuche vorher loeschen)"
        exit 1
    fi
    local i name
    for i in "${!saetze[@]}"; do
        name=$(printf 'satz-%02d' $((i + 1)))
        afconvert -f WAVE -d LEI16@16000 -c 1 "${dateien[$i]}" "$ordner/$name.wav"
        printf '%s\n' "${saetze[$i]}" > "$ordner/$name.txt"
        echo "$name ← $(basename "${dateien[$i]}")"
    done
    echo "✓ ${#saetze[@]} Paare in $ordner"
}

if [ "${1:-}" = "--aufnahmen" ]; then
    [ -n "${2:-}" ] || { echo "Aufruf: $0 --aufnahmen <ordner>"; exit 2; }
    aufnahmen "$2"
    exit 0
fi

if [ "${1:-}" = "--eichsatz" ]; then
    [ -n "${2:-}" ] || { echo "Aufruf: $0 --eichsatz <ordner>"; exit 2; }
    eichsatz "$2"
    exit 0
fi

# Release-Build: Debug rechnet auf der CPU-Seite (Vorverarbeitung, Decoder-Schleife)
# deutlich langsamer und verfaelscht die Zeitspalte.
exec swift run --quiet -c release --package-path "$PAKET" parakeet-vergleich "$@"
