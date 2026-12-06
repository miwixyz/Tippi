#!/usr/bin/env python3
"""Satzzeichen-Prüfstand: Wo gehen „?“ und „:“ im Diktat verloren? (2026-12-06)

Anlass: Michael, 2026-12-06 — „Fragezeichen wird so gut wie nie gemacht, obwohl es eindeutig
eine Frage ist.“ Tippi: Parakeet (v3/Ultra) → bei ≥ 50 Zeichen LLM-Glättung über MLX.
Unter 50 Zeichen bleibt der Parakeet-Rohtext stehen (`postProcessMinChars`).

Der Prüfstand trennt die Stufen:
  1. Rohtext je Spracherkennung: Parakeet v3, Parakeet Ultra, Apple DictationTranscriber
     (`scripts/parakeet-vergleich` → Programm `satzzeichen-roh`)
  2. Jeder Rohtext durch jedes Glättungsmodell (MLX-Server von Tippi, Port aus den
     Tippi-Einstellungen), mit Michaels echtem Glättungs-Prompt und so gefragt wie
     `MLXProvider` (System-Prompt + Text, temperature 0.1, enable_thinking false)
  3. Spalte „wie heute“: Glättung nur ab 50 Zeichen, wie Tippi es heute macht
Gezählt wird je Diktat, ob Anzahl „?“ und Anzahl „:“ zur Referenz passen (Uhrzeiten
wie 18:00 zählen nicht als Doppelpunkt).

Aufruf:
  python3 scripts/satzzeichen-pruefstand.py --audio <ordner>      # synthetische Aufnahmen erzeugen (Anna)
  python3 scripts/satzzeichen-pruefstand.py --zerlege <aufnahme> <ordner>
      # EINE eigene Aufnahme (Sprachmemo, m4a/wav): alle Sätze aus saetze.txt der Reihe nach
      # vorgelesen, dazwischen ~2 s Pause. Wird an den Pausen in s01.wav … zerlegt, mit .txt dazu.
  python3 scripts/satzzeichen-pruefstand.py <ordner> [--modelle a,b] [--engines v3,ultra,apple] [--texte]
<ordner> enthält Paare name.wav + name.txt. Eigene Aufnahmen gehen genauso
(afconvert -f WAVE -d LEI16@16000 -c 1 aufnahme.m4a s01.wav, Text als s01.txt).

Computerstimmen sprechen Fragen mit sauberer Satzmelodie und ohne Zögern — ein Ergebnis
mit ihnen ist ein Hinweis, keine Entscheidung. Entscheiden an eigenen Aufnahmen.
Exit: 0 = gelaufen · 2 = Aufbaufehler
"""
import json
import os
import re
import subprocess
import sys
import urllib.request

HIER = os.path.dirname(os.path.abspath(__file__))
SAETZE = os.path.join(HIER, "satzzeichen-pruefstand", "saetze.txt")
PAKET = os.path.join(HIER, "parakeet-vergleich")
# Nur Anna: „Flo“ war am 2026-12-06 für Parakeet und Apple unverständlich (Kauderwelsch,
# Parakeet kippte ins Englische) und verfälschte jede Spalte gleich.
STIMMEN = ["Anna"]
MODELLE_STANDARD = ["mlx-community/gemma-4-e2b-it-4bit", "mlx-community/Qwen3.5-4B-MLX-4bit"]
MIN_ZEICHEN = 50  # DictationSettings.postProcessMinChars


def saetze():
    with open(SAETZE, encoding="utf-8") as f:
        return [z.strip() for z in f if z.strip() and not z.startswith("#")]


def audio_erzeugen(ziel):
    os.makedirs(ziel, exist_ok=True)
    for i, satz in enumerate(saetze(), 1):
        for stimme in STIMMEN:
            name = os.path.join(ziel, f"s{i:02d}-{stimme.lower()}")
            with open(name + ".txt", "w", encoding="utf-8") as f:
                f.write(satz + "\n")
            subprocess.run(["say", "-v", stimme, "-o", name + ".aiff", satz], check=True)
            subprocess.run(["afconvert", "-f", "WAVE", "-d", "LEI16@16000", "-c", "1",
                            name + ".aiff", name + ".wav"], check=True)
            os.remove(name + ".aiff")
    print(f"✓ {len(saetze()) * len(STIMMEN)} synthetische Aufnahmen in {ziel}")


def zerlegen(aufnahme, ziel):
    """Zerlegt EINE Aufnahme in einen Satz je Datei — über den Inhalt, nicht über die Stückzahl.

    Erste Fassung zählte Pausen und ordnete der Reihe nach zu. Bei Michaels erster Aufnahme
    (2026-12-06) stimmte die Zahl zufällig (30), ab Satz 5 war aber alles verschoben: kurze
    Pausen verschmolzen zwei Sätze, ein anderer zerfiel. Jetzt: fein schneiden, jedes Stück mit
    Parakeet v3 grob erkennen, Stücke per dynamischer Programmierung zusammenhängend den Sätzen
    zuordnen (Textähnlichkeit). Sätze unter 0,6 Ähnlichkeit werden NICHT geschrieben und genannt —
    lieber eine Lücke als eine stille Falschmessung."""
    import difflib
    import shutil
    import tempfile
    os.makedirs(ziel, exist_ok=True)
    alle = saetze()
    grenzen = _stuecke(aufnahme, -25, 0.45)
    if len(grenzen) < len(alle):
        grenzen = _stuecke(aufnahme, -22, 0.35)
    tmp = tempfile.mkdtemp(prefix="satz-stuecke-")
    for k, (a, b) in enumerate(grenzen):
        _schneide(aufnahme, a, b, os.path.join(tmp, f"p{k:03d}.wav"))
    subprocess.run(["swift", "run", "--quiet", "-c", "release", "--package-path", PAKET, "satzzeichen-roh",
                    tmp, os.path.join(tmp, "roh.json"), "--engines", "v3"], check=True, capture_output=True)
    with open(os.path.join(tmp, "roh.json"), encoding="utf-8") as f:
        stueck_roh = json.load(f)
    texte = [stueck_roh.get(f"p{k:03d}", {}).get("v3", "") for k in range(len(grenzen))]
    shutil.rmtree(tmp, ignore_errors=True)

    norm = lambda t: re.sub(r"[^a-zäöüß0-9 ]", "", t.lower())  # noqa: E731
    def aehnlich(i, j0, j1):
        return difflib.SequenceMatcher(None, norm(alle[i]), norm(" ".join(texte[j0:j1]))).ratio()

    # best[i][j] = bester Wert für Sätze 0..i-1 auf Stücke 0..j-1; jeder Satz bekommt 1–6
    # zusammenhängende Stücke, Stücke vor dem ersten und nach dem letzten Satz bleiben übrig.
    n, m, neg = len(alle), len(grenzen), float("-inf")
    best = [[neg] * (m + 1) for _ in range(n + 1)]
    weg = [[None] * (m + 1) for _ in range(n + 1)]
    best[0] = [0.0] * (m + 1)
    for i in range(1, n + 1):
        for j in range(1, m + 1):
            # Überspringen nur nach dem letzten Satz (Rest der Aufnahme); vor dem ersten erledigt
            # best[0]. Mitten drin würde ein kurzes Wort („Wichtig“) sonst keinem Satz gehören.
            if i == n and best[i][j - 1] > best[i][j]:
                best[i][j], weg[i][j] = best[i][j - 1], ("skip",)
            for laenge in range(1, 7):
                j0 = j - laenge
                if j0 < 0 or best[i - 1][j0] == neg:
                    continue
                wert = best[i - 1][j0] + aehnlich(i - 1, j0, j)
                if wert > best[i][j]:
                    best[i][j], weg[i][j] = wert, ("satz", j0)
    zuordnung, i, j = {}, n, m
    while i > 0 and j > 0:
        schritt = weg[i][j]
        if schritt is None:
            break
        if schritt[0] == "skip":
            j -= 1
        else:
            zuordnung[i - 1] = (schritt[1], j)
            i, j = i - 1, schritt[1]

    # Ende jedes Satzes = kurz vor dem Anfang des nächsten zugeordneten Satzes, nicht das Ende
    # des letzten Stücks: leise Wortenden („…bekommen?“) lagen unter der Pausenschwelle und
    # wurden sonst abgeschnitten — genau dort, wo das Fragezeichen entschieden wird.
    gueltig = [i for i in range(n) if i in zuordnung and aehnlich(i, *zuordnung[i]) >= 0.6]
    geschrieben, luecken = 0, [f"{i + 1:02d} „{alle[i]}“" for i in range(n) if i not in gueltig]
    for pos, i in enumerate(gueltig):
        satz = alle[i]
        j0, j1 = zuordnung[i]
        if pos + 1 < len(gueltig):
            ende = max(grenzen[j1 - 1][1], grenzen[zuordnung[gueltig[pos + 1]][0]][0])
        else:
            ende = grenzen[-1][1]
        name = os.path.join(ziel, f"s{i + 1:02d}")
        _schneide(aufnahme, grenzen[j0][0], ende, name + ".wav")
        with open(name + ".txt", "w", encoding="utf-8") as f:
            f.write(satz + "\n")
        geschrieben += 1
    print(f"✓ {geschrieben}/{n} Sätze zugeordnet ({m} Stücke) in {ziel}")
    for l in luecken:
        print(f"  ⚠︎ nicht sicher zuzuordnen, ausgelassen: {l}")
    return 0 if geschrieben else 1


def _schneide(aufnahme, a, b, ziel):
    subprocess.run(["ffmpeg", "-loglevel", "error", "-y", "-i", aufnahme, "-ss", f"{a:.2f}", "-to", f"{b:.2f}",
                    "-ac", "1", "-ar", "16000", "-c:a", "pcm_s16le", ziel], check=True)


def _stuecke(aufnahme, schwelle, pause):
    log = subprocess.run(["ffmpeg", "-hide_banner", "-i", aufnahme, "-af", f"silencedetect=n={schwelle}dB:d={pause}",
                          "-f", "null", "-"], capture_output=True, text=True).stderr
    starts = [float(x) for x in re.findall(r"silence_start: ([\d.]+)", log)]
    ends = [float(x) for x in re.findall(r"silence_end: ([\d.]+)", log)]
    dauer = float(re.search(r"Duration: (\d+):(\d+):([\d.]+)", log).group(3)) + \
        60 * float(re.search(r"Duration: (\d+):(\d+)", log).group(2))
    # Sprechstücke = Lücken zwischen den Pausen
    grenzen, anfang = [], 0.0
    for s_, e_ in zip(starts, ends + [dauer]):
        if s_ - anfang > 0.4:
            grenzen.append((max(0.0, anfang - 0.2), s_ + 0.2))
        anfang = e_
    if dauer - anfang > 0.4:
        grenzen.append((max(0.0, anfang - 0.2), dauer))
    return grenzen


def tippi_default(schluessel, ersatz=None):
    r = subprocess.run(["defaults", "read", "com.tippi.app", schluessel], capture_output=True, text=True)
    return r.stdout.rstrip("\n") if r.returncode == 0 else ersatz


def glaetten(text, modell, prompt, port):
    body = {
        "model": modell,
        "messages": [{"role": "system", "content": prompt}, {"role": "user", "content": text}],
        "temperature": 0.1,
        "max_tokens": 1024,
        "chat_template_kwargs": {"enable_thinking": False},
    }
    req = urllib.request.Request(f"http://127.0.0.1:{port}/v1/chat/completions",
                                 data=json.dumps(body).encode(), headers={"Content-Type": "application/json"})
    with urllib.request.urlopen(req, timeout=600) as r:
        return json.load(r)["choices"][0]["message"]["content"].strip()


def doppelpunkte(t):
    return len(re.findall(r"(?<!\d):(?!\d)", t))


def passt(ref, out):
    return out.count("?") == ref.count("?"), doppelpunkte(out) == doppelpunkte(ref)


def main():
    args = sys.argv[1:]
    if args[:1] == ["--audio"] and len(args) == 2:
        audio_erzeugen(args[1])
        return 0
    if args[:1] == ["--zerlege"] and len(args) == 3:
        return zerlegen(args[1], args[2])
    if not args or args[0].startswith("--"):
        print(__doc__)
        return 2
    ordner = os.path.abspath(args[0])
    opt = lambda n, d: args[args.index(n) + 1] if n in args else d  # noqa: E731
    modelle = opt("--modelle", ",".join(MODELLE_STANDARD)).split(",")
    engines = opt("--engines", "v3,ultra,apple")
    texte = "--texte" in args

    prompt = tippi_default("dictation.postProcess.prompt")
    if not prompt:
        print("✗ Glättungs-Prompt nicht in den Tippi-Einstellungen gefunden")
        return 2
    port = tippi_default("mlx.port", "8080")

    roh_datei = os.path.join(ordner, "_roh.json")
    subprocess.run(["swift", "run", "--quiet", "-c", "release", "--package-path", PAKET,
                    "satzzeichen-roh", ordner, roh_datei, "--engines", engines], check=True)
    with open(roh_datei, encoding="utf-8") as f:
        roh = json.load(f)

    refs = {}
    for name in roh:
        with open(os.path.join(ordner, name + ".txt"), encoding="utf-8") as f:
            refs[name] = f.read().strip()

    # Spalten: Rohtext je Engine, dann Engine × Modell (immer geglättet), dann „wie heute“.
    spalten = {}
    namen = sorted(roh)
    for engine in engines.split(","):
        if not any(engine in roh[n] for n in namen):
            continue
        spalten[f"{engine} roh"] = {n: roh[n].get(engine, "") for n in namen}
        for modell in modelle:
            kurz = modell.split("/")[-1]
            print(f"… glätte {engine} mit {kurz}", flush=True)
            geglaettet = {n: glaetten(roh[n][engine], modell, prompt, port) for n in namen}
            spalten[f"{engine} + {kurz}"] = geglaettet
            spalten[f"{engine} + {kurz} (wie heute)"] = {
                n: geglaettet[n] if len(roh[n][engine]) >= MIN_ZEICHEN else roh[n][engine] for n in namen}

    gruppen = {
        "Fragen kurz": [n for n in namen if refs[n].endswith("?") and len(refs[n]) < MIN_ZEICHEN and ":" not in refs[n]],
        "Fragen lang": [n for n in namen if "?" in refs[n] and len(refs[n]) >= MIN_ZEICHEN and doppelpunkte(refs[n]) == 0],
        "Doppelpunkt": [n for n in namen if doppelpunkte(refs[n]) > 0],
        "keine Frage": [n for n in namen if "?" not in refs[n] and doppelpunkte(refs[n]) == 0],
    }
    breite = max(len(s) for s in spalten) + 2
    print("\n" + "Variante".ljust(breite) + "".join(g.rjust(14) for g in gruppen) + "   gesamt")
    for titel, out in spalten.items():
        zeile, ok_ges = titel.ljust(breite), 0
        for g, mitglieder in gruppen.items():
            ok = sum(all(passt(refs[n], out[n])) for n in mitglieder)
            ok_ges += ok
            zeile += f"{ok:>7}/{len(mitglieder):<6}"
        print(zeile + f"  {ok_ges}/{len(namen)}")

    ausgabe = os.path.join(ordner, "_ergebnis.json")
    with open(ausgabe, "w", encoding="utf-8") as f:
        json.dump({"referenz": refs, "spalten": spalten}, f, ensure_ascii=False, indent=1)
    print(f"\nTexte je Diktat: {ausgabe}")
    if texte:
        for n in namen:
            print(f"\n{n}  REF  {refs[n]}")
            for titel, out in spalten.items():
                q, c = passt(refs[n], out[n])
                print(f"   {'✓' if q and c else '✗'} {titel}: {out[n]}")
    return 0


if __name__ == "__main__":
    sys.exit(main())
