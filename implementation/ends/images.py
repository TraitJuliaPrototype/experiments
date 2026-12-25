# images.py <julia command> <workers>: images.jl over every group and order; the answers compared with the order `first`.
import subprocess, sys, shlex, collections, os
from concurrent.futures import ThreadPoolExecutor
J, W = shlex.split(sys.argv[1]), int(sys.argv[2]); PKD = os.environ["PKD"]
groups = [l.rstrip("\n").split("|") for l in open(PKD + "/groups.txt")]; groups = [(g[0], "|".join(g[1:-1]), [int(x) for x in g[-1].split()]) for g in groups]
names = subprocess.run(J + ["-e", 'include("cases.jl"); foreach(c -> println(c.name), allcases())'], capture_output=True, text=True).stdout.splitlines()
def run(order, k, ids):
    res, crash, notes = collections.defaultdict(dict), {}, []
    while ids:
        try: p = subprocess.run(J + ["images.jl", order, k] + [str(i) for i in ids], capture_output=True, text=True, timeout=1800, errors="replace"); rc, so, se = p.returncode, p.stdout, p.stderr
        except subprocess.TimeoutExpired as e: rc, so, se = "timeout", (e.stdout or b"").decode(errors="replace"), ""
        last = None
        for l in so.splitlines():
            f = l.split("|", 2)
            if len(f) == 3 and f[0].isdigit(): last = int(f[0]); res[last][f[1]] = f[2]
        if rc == 0: break
        if last is None: notes.append(f"group {k} {order}: exit {rc} before the first case: {se[-600:]!r}"); break
        crash[last] = f"exit {rc}"; ids = ids[ids.index(last) + 1:]
    return res, crash, notes
def build(k): p = subprocess.run(J + ["-e", f"using EA{k}, EU{k}, EL{k}"], capture_output=True, text=True, errors="replace"); return "" if p.returncode == 0 else f"build of group {k}: exit {p.returncode} {p.stderr[-1500:]}"
O = ["s-l", "a-s", "u-l", "l-u", "first"]
with ThreadPoolExecutor(max(1, W // 2)) as ex:
    for m in ex.map(lambda g: build(g[0]), groups):
        if m: print(m)
sys.stdout.flush()
with ThreadPoolExecutor(W) as ex: out = list(ex.map(lambda t: (t, *run(t[0], t[1], t[2])), [(o, k, ids) for k, _, ids in groups for o in O]))
R = {o: {} for o in O}; C = {o: {} for o in O}
for (o, k, ids), r, c, notes in out:
    R[o].update(r); C[o].update(c)
    for m in notes: print(m)
tot = collections.Counter(); by = {x: collections.Counter() for x in ("order", "question", "route", "caller")}; casebad = set(); asked = set()
for o in O[:-1]:
    for i in sorted(R[o]):
        a, b = R[o][i], R["first"].get(i, {}); nm = names[i-1]
        if "DECL" in a or "DECL" in b: print(f"{o} {i} {nm}: refused {a.get('DECL')} / {b.get('DECL')}"); tot["refused"] += 1; continue
        asked.add(i); bad = []
        for w, x in a.items():
            if w in ("start", "end"): continue
            y = b.get("session " + w.split(" ", 1)[1]); tot["answers asked"] += 1
            if x != y: bad.append((w, x, y)); by["caller"][w.split()[0]] += 1
        if i in C[o]: bad.append(("after " + (list(a)[-1]), "PROCESS ENDED " + C[o][i], "")); tot["answers that end the process"] += 1
        tot["answers wrong"] += len(bad)
        if bad:
            r, E, q = nm.split(" | "); casebad.add(i); by["order"][o] += 1; by["question"][q] += 1; by["route"][r] += 1
            print(f"{o} {i} {nm}: " + "; ".join(f"{w}: {x}, wanted {y}" for w, x, y in bad))
for t, c in by.items(): print(f"wrong by {t}: " + ", ".join(f"{k} {v}" for k, v in c.most_common()))
print(f"cases {len(asked)}; cases wrong {len(casebad)}; " + "; ".join(f"{k} {v}" for k, v in sorted(tot.items())))
