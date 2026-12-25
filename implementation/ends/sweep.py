# sweep.py <julia command> <workers> <chunk> [first last]: sweep.jl over all cases in both orders, a process per chunk; a process that ends
# goes on after the case it ended in. Prints the wrong answers and the counts.
import subprocess, sys, shlex, collections
from concurrent.futures import ThreadPoolExecutor
J, W, K = shlex.split(sys.argv[1]), int(sys.argv[2]), int(sys.argv[3])
n = int(subprocess.run(J + ["-e", 'include("cases.jl"); print(length(allcases()))'], capture_output=True, text=True).stdout)
names = subprocess.run(J + ["-e", 'include("cases.jl"); foreach(c -> println(c.name), allcases())'], capture_output=True, text=True).stdout.splitlines()
lo, hi = (int(sys.argv[4]), int(sys.argv[5])) if len(sys.argv) > 5 else (1, n)
def run(order, ids):
    res, crash = collections.defaultdict(dict), {}
    while ids:
        try: p = subprocess.run(J + ["sweep.jl", order] + [str(i) for i in ids], capture_output=True, text=True, timeout=1800, errors="replace"); rc = p.returncode
        except subprocess.TimeoutExpired as e: rc = "timeout"; p = e; p.stdout = (e.stdout or b"").decode(errors="replace")
        last = None
        for l in p.stdout.splitlines():
            f = l.split("|", 2)
            if len(f) == 3 and f[0].isdigit(): last = int(f[0]); res[last][f[1]] = f[2]
        if rc == 0: break
        if last is None: crash[ids[0]] = f"no output, exit {rc}"; last = ids[0]
        else: crash[last] = f"exit {rc}"
        ids = ids[ids.index(last) + 1:]
    return res, crash
chunks = [list(range(a, min(a + K, hi + 1))) for a in range(lo, hi + 1, K)]
with ThreadPoolExecutor(W) as ex: out = list(ex.map(lambda t: (t[0], *run(*t)), [(o, c) for o in ("late", "first") for c in chunks]))
R, C = {"late": {}, "first": {}}, {"late": {}, "first": {}}
for o, r, c in out: R[o].update(r); C[o].update(c)
tot = collections.Counter(); bycase = collections.Counter(); byq = collections.Counter(); byr = collections.Counter(); byE = collections.Counter(); bym = collections.Counter(); changed = 0
for i in range(lo, hi + 1):
    a, b = R["late"].get(i, {}), R["first"].get(i, {}); nm = names[i-1]
    if "DECL" in a or "DECL" in b:
        tot["cases refused"] += 1; print(f"{i} {nm}: refused: late {a.get('DECL')}; first {b.get('DECL')}"); continue
    if i in C["first"]: tot["cases that end the process with the definition first"] += 1; print(f"{i} {nm}: FIRST {C['first'][i]}")
    bad = [(k, a.get(k, "-"), v) for k, v in b.items() if k not in ("start", "end") and k in a and a[k] != v]
    tot["answers asked"] += len([k for k in b if k not in ("start", "end") and k in a])
    tot["answers a definition changes"] += len([k for k in b if "before " + k in a and a["before " + k] != b[k]])
    if i in C["late"]:
        reached = [k for k in b if k in a]; nxt = [k for k in b if k not in a and k not in ("start", "end")]
        bad.append((nxt[0] if nxt else "?", "PROCESS ENDED " + C["late"][i], b.get(nxt[0]) if nxt else "")); tot["answers that end the process"] += 1
    tot["cases"] += 1; tot["answers wrong"] += len(bad)
    if bad:
        r, E, q = nm.split(" | "); tot["cases wrong"] += 1; byq[q] += 1; byr[r] += 1; byE[E] += 1
        for k, _, _ in bad: bym[k] += 1
        print(f"{i} {nm}: " + "; ".join(f"{k}: {x}, wanted {y}" for k, x, y in bad))
for t, c in (("question", byq), ("route", byr), ("type", byE), ("mode (answers)", bym)): print(f"wrong cases by {t}: " + ", ".join(f"{k} {v}" for k, v in c.most_common()))
print("; ".join(f"{k} {v}" for k, v in sorted(tot.items())))
