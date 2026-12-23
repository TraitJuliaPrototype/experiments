# verdicts.py <build a> <build b>: the cases of prog/verdicts.jl whose outcome differs between two builds
import sys, glob, collections
def load(b):
    r = {}
    for f in glob.glob("out/verdicts-%s/*.txt" % b):
        for l in open(f, errors="replace"):
            p = l.rstrip("\n").split("\t")
            if p[0] == "CASE" and len(p) == 6: r[(p[1], p[2])] = p[3:]
    return r
a, b = load(sys.argv[1]), load(sys.argv[2]); c = collections.Counter(); n = 0
ks = [k for k in sorted(b) if k in a]
print("cases", len(ks), "of", len(a), len(b))
for k in ks:
    if a[k][0] != b[k][0]:
        c[(k[1], a[k][0], b[k][0])] += 1
        if c[(k[1], a[k][0], b[k][0])] <= 3: print(k, "\n   ", b[k][1], "\n    BEFORE", a[k][0], a[k][2][:260], "\n    AFTER ", b[k][0], b[k][2][:260])
for k, v in c.most_common(): print(v, k)
