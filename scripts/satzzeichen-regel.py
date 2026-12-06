#!/usr/bin/env python3
"""Misst die Fragezeichen-/Doppelpunkt-Regel (Tippi/Core/DictationPunctuation.swift) an
Rohtexten des Satzzeichen-Prüfstands (`_roh.json` aus satzzeichen-pruefstand.py).

    python3 scripts/satzzeichen-regel.py <ordner-mit-_roh.json> [...]

Spalten: roh = wie erkannt · Regel = mit Regel · flach+Regel = vorher alle „?“ zu „.“ und
„:“ zu „,“ gemacht (flaches Sprechen), dann Regel.
"""
import json, os, re, subprocess, sys, tempfile
REPO=os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
BIN=os.path.join(tempfile.gettempdir(),'tippi-satzzeichen-regel')
subprocess.run(['swiftc','-O','-o',BIN,os.path.join(REPO,'Tippi/Core/DictationPunctuation.swift'),
                os.path.join(REPO,'scripts/satzzeichen-pruefstand/regel/main.swift')],check=True)
ref=[l.strip() for l in open(os.path.join(REPO,'scripts/satzzeichen-pruefstand/saetze.txt')) if l.strip() and not l.startswith('#')]
groups=[('Fragen kurz',0,10),('Fragen lang',10,20),('Doppelpunkt',20,25),('keine Frage',25,30)]
def colons(t): return len(re.findall(r'(?<!\d):(?!\d)',t))
def regel(texts):
    out=subprocess.run([BIN],input='\n'.join(t.replace('\n',' ') for t in texts)+'\n',capture_output=True,text=True).stdout
    return out.split('\n')[:len(texts)]
def flat(t): return re.sub(r'(?<!\d):(?!\d)', ',', t.replace('?','.'))
for run in sys.argv[1:]:
    d=json.load(open(os.path.join(run,'_roh.json')))
    engines=sorted({e for v in d.values() for e in v})
    print(f'\n== {run} ({len(d)} Diktate) ==')
    for e in engines:
        names=sorted(n for n in d if e in d[n]); idx=[int(n[1:3])-1 for n in names]
        raw=[d[n][e] for n in names]; rr=regel(raw); fl=regel([flat(t) for t in raw])
        line=[e.ljust(6)]
        for g,a,b in groups:
            sel=[k for k,i in enumerate(idx) if a<=i<b]
            want=sum(ref[idx[k]].count('?') if g!='Doppelpunkt' else colons(ref[idx[k]]) for k in sel)
            f=(lambda t: t.count('?')) if g!='Doppelpunkt' else colons
            line.append(f'{g}: roh {sum(f(raw[k]) for k in sel)}/{want} · Regel {sum(f(rr[k]) for k in sel)} · flach+Regel {sum(f(fl[k]) for k in sel)}')
        print('  '+' | '.join(line))
    # Abweichungen flach+Regel, ultra
    if 'ultra' in engines:
        for n in sorted(d):
            if 'ultra' not in d[n]: continue
            i=int(n[1:3])-1; out=regel([flat(d[n]['ultra'])])[0]
            if out.count('?')!=ref[i].count('?') or colons(out)!=colons(ref[i]): print(f'   {n} ultra flach→ {out}')
