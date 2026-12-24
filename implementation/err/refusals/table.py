#!/usr/bin/env python3
"""table.py : per program: the verdict on the base and on the stage, the lines of the report, its entries, and whether the full list of refused calls is the same."""
import os, re, sys
L = os.path.join(os.path.dirname(os.path.dirname(os.path.abspath(__file__))), "logs")
def read(p):
    d = {"sites": []}
    if not os.path.exists(p): return d
    for l in open(p, errors="replace"):
        k, _, v = l.rstrip("\n").partition(" ")
        if k == "SITE": d["sites"].append(v)
        elif k in ("VERDICT", "LINES", "ENTRIES", "WHOLE", "BYNAME"): d[k] = v
        elif k == "TEXT": break
    return d
names = sorted({f[:-4] for s in ("base", "stage") for f in os.listdir(f"{L}/refusals-{s}") if f.endswith(".log")})
print("| Program | Base | Stage | Lines, base to stage | Entries | Every call under one entry | The full list |\n|---|---|---|---|---|---|---|")
for n in names:
    b, s = read(f"{L}/refusals-base/{n}.log"), read(f"{L}/refusals-stage/{n}.log")
    if b.get("VERDICT") == "ok" == s.get("VERDICT"): continue
    lost, new = [x for x in b["sites"] if x not in s["sites"]], [x for x in s["sites"] if x not in b["sites"]]
    print(f"| `{n}` | {b.get('VERDICT', 'no answer')} | {s.get('VERDICT', 'no answer')} | {b.get('LINES')} to {s.get('LINES')} | {s.get('ENTRIES', '')} | {s.get('WHOLE', '')} | {'the same' if not lost and not new else f'{len(lost)} gone, {len(new)} new'} |")
    if "-v" in sys.argv:
        for x in lost: print("    -", x[:220])
        for x in new: print("    +", x[:220])
print(len([n for n in names if read(f'{L}/refusals-base/{n}.log').get('VERDICT') == 'ok' == read(f'{L}/refusals-stage/{n}.log').get('VERDICT')]), "programs fully typed on both")
