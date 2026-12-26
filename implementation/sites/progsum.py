# progsum.py <logs/LABEL> what…: per program the least time over the runs in each arm; each arm to the first, and each to the first arm of its setting (+all or product, v1.13.2 left out)
import sys, re, collections
L, whats = sys.argv[1], sys.argv[2:]
rat = lambda a, b: f"{a / b:.2f}" if b else "-"
for w in whats:
    d = collections.defaultdict(dict); order = []; arms = []
    for l in open(f"{L}-{w}.log", errors="replace"):
        m = re.match(r"([\w.-]+(?:\+\w+)*) (\d+)\t(.*)", l.rstrip("\n"))
        if not m: continue
        a, _, r = m.groups(); it = []
        if a not in arms: arms.append(a)
        if w == "tails":
            k = re.match(r"(\w+)\s+first\s+([\d.]+) ms\s+steady\s+([\d.]+) ms", r)
            if k: it = [(k[1], float(k[3]))]
        elif w in ("small", "real"):
            f = r.split("\t")
            if len(f) == 5: it = [(f[0].strip(), float(f[3]))]
        elif w == "solve":
            f = r.split("\t")
            if len(f) > 5: it = [(f"{f[0].strip()} T={T}, us", float(x)) for T, x in zip((50, 500, 5000), f[3:6])]
        elif w == "ode":
            k = re.match(r"us: ODEProblem ([\d.]+), init ([\d.]+)", r)
            if k: it = [("ODEProblem, us", float(k[1])), ("init, us", float(k[2]))]
        for n, t in it:
            if n not in order: order.append(n)
            d[n][a] = min(t, d[n].get(a, 1e18))
    ref = {a: next(b for b in arms if ("+all" in b) == ("+all" in a) and b != "plain") for a in arms if a != "plain"}
    rel = [a for a in arms if a in ref and ref[a] != a]
    print(f"== {w}\nprogram\t" + "\t".join(arms) + "\t| to " + arms[0] + ": " + " ".join(arms[1:]) + "\t| " + ", ".join(f"{a} to {ref[a]}" for a in rel))
    for n in order:
        x = {a: d[n].get(a, float("nan")) for a in arms}
        print(f"{n}\t" + "\t".join(f"{x[a]:.4g}" for a in arms) + "\t| " + " ".join(rat(x[a], x[arms[0]]) for a in arms[1:]) + "\t| " + " ".join(rat(x[a], x[ref[a]]) for a in rel))
