import sys, os
H = os.path.dirname(os.path.abspath(__file__)); L = sys.argv[1]; E = {}
for w in ("chk1-base", "chk1-snap"):
    for l in open(f"{H}/logs/split-{L}-{w}.log"):
        t = l.rstrip("\n").split("\t")
        if t[0] == "ENTRY": E.setdefault(t[1], {}).setdefault(w, []).append((t[2], float(t[3])))
G = {}
for k, v in E.items():
    a, b = v.get("chk1-base"), v.get("chk1-snap")
    if not a or not b or len(a) != len(b): c = "only in one of them"; x = [(p, q) for p, q in ((sum(i[1] for i in a or []), sum(i[1] for i in b or [])),)]; g = G.setdefault(c, [0, 0, 0]); g[0] += len(b or a); g[1] += x[0][0]; g[2] += x[0][1]; continue
    for (va, ta), (vb, tb) in zip(a, b):
        g = G.setdefault(("passed, passes" if va == vb == "pass" else "passes newly" if vb == "pass" else "passed, does not" if va == "pass" else "neither passes"), [0, 0, 0]); g[0] += 1; g[1] += ta; g[2] += tb
print("entries\tcount\tbefore, ms\tafter, ms")
for c, g in G.items(): print(c, g[0], round(g[1]), round(g[2]), sep="\t")
