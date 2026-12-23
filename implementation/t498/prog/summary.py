# summary.py <base files dir> <fix files dir>: raises per reading on each, and the answers that differ
import sys, glob, collections, os, re
# the numbers of the stand-ins differ with the number of variables read; `machinery` asks for the library's path, which differs
num = re.compile(r"Opaque_\d+_under_|Opaque\d+")
SKIP = {"machinery", "sig_alternatives"}
def load(d):
    r = {}
    for f in sorted(glob.glob(d + "/*.tsv")):
        for l in open(f, errors="replace"):
            p = l.rstrip("\n").split("\t")
            if len(p) != 5: continue
            if len(p) == 5 and p[3] in SKIP: continue
            r[(p[0], p[1], p[3])] = (p[2], num.sub("Opaque", p[4]))
    return r
a, b = load(sys.argv[1]), load(sys.argv[2])
def meths(r): return len({k[:2] for k in r})
print(f"methods: {meths(a)} on 4cdd2d5, {meths(b)} on the fix; answers: {len(a)}, {len(b)}; in both: {len(a.keys() & b.keys())}")
cls = collections.Counter(v[0] for (k, v) in b.items() if k[2] == "callform")
print("methods by their variables' bounds (fix):", dict(cls))
rows = collections.defaultdict(lambda: [0, 0, 0])
ex = collections.defaultdict(list)
for k, (c, v) in a.items():
    if v.startswith("RAISED"): rows[k[2]][0] += 1
for k, (c, v) in b.items():
    if v.startswith("RAISED"): rows[k[2]][1] += 1; ex["raises on the fix: " + k[2]].append((k, v, ""))
    if k in a and a[k][1] != v and not a[k][1].startswith("RAISED"): rows[k[2]][2] += 1; ex["changed: " + k[2]].append((k, a[k][1], v))
    if k in a and a[k][1].startswith("RAISED") and not v.startswith("RAISED"): ex["raised on 4cdd2d5: " + k[2]].append((k, a[k][1], v))
print(f"{'reading':22}{'raises 4cdd2d5':>16}{'raises fix':>12}{'answers changed':>17}")
for n in sorted(rows): print(f"{n:22}{rows[n][0]:16}{rows[n][1]:12}{rows[n][2]:17}")
print(f"{'all readings':22}{sum(r[0] for r in rows.values()):16}{sum(r[1] for r in rows.values()):12}{sum(r[2] for r in rows.values()):17}")
ra = {k[:2] for k, (c, v) in a.items() if v.startswith("RAISED")}; rb = {k[:2] for k, (c, v) in b.items() if v.startswith("RAISED")}
print(f"methods that raise in a reading: {len(ra)} on 4cdd2d5, {len(rb)} on the fix")
N = int(sys.argv[3]) if len(sys.argv) > 3 else 6
for t in sorted(ex):
    print(f"\n{t}: {len(ex[t])}")
    texts = collections.Counter(e[1] for e in ex[t]) if not t.startswith("changed") else {}
    if t.startswith("raise") : print("  by text:", dict(collections.Counter(e[1][:100] for e in ex[t]).most_common(5)))
    for (k, x, y) in ex[t][:N]: print("  ", k[0], "|", k[1][:220], "\n      ", x[:260], "\n    =>", y[:260])
