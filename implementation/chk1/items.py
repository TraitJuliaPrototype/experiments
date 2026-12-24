# chk1: the items (../arch2/items.py: kind of fault, function named, method) that stand at the ports' first round, and which of arch2's false refusals
# of round 1 stand still:   python3 -I items.py <label> <library>
import sys, os, types
H = os.path.dirname(os.path.abspath(__file__)); A = os.path.join(H, "..", "arch2")
src = open(f"{A}/items.py").read().split('if __name__')[0]; m = types.ModuleType("i"); m.__file__ = f"{A}/items.py"; exec(src, m.__dict__)
def load(log, d):
    srcs = {"trait.jl": open(f"{H}/{d}/trait.jl").read().split("\n"), "tier.jl": open(f"{A}/tier.jl").read().split("\n")}; it = {}
    for l in open(f"{H}/logs/{log}", errors="replace"):
        t = l.rstrip("\n").split("\t")
        if t[0] != "F": continue
        file, line = t[2].split(":"); w = m.short(t[3]); o = m.owner(srcs[file], int(line)) if file in srcs else file
        k = t[1] if t[1] != "notyet" else "notyet:" + m.re.sub(r"\W+", " ", m.re.split(r"[:(]| at | typeof|undeclared (?=\S)", w)[0]).strip()[:36]
        it.setdefault((k, m.fn(t[1], w), o), (line, w[:150]))
    return it
for p, d, log in (("containers", "first/containers", "containers"), ("toml", "first/toml", "toml"), ("stats", "first/stats", "stats"), ("stats", "first-r/stats", "statsr")):
    now = load(f"check-{log}-{sys.argv[1]}-{sys.argv[2]}.log", d); old = {}
    for l in open(f"{A}/{p}/items.tsv"):
        t = l.rstrip("\n").split("\t")
        if t[0] == "1": old[tuple(t[1:4])] = (t[5], t[6])
    F = [k for k, c in old.items() if c[0] == "F"]
    print(f"== {d}: items now {len(now)}; arch2's false refusals of round 1: {len(F)}, of them standing {sum(k in now for k in F)}")
    for k, v in now.items(): print("  ", "/".join(old.get(k, ("new",))), "|", *k, "|", *v)
