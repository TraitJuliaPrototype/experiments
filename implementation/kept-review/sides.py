# sides.py <keep file> <never file>: the answers of two processes, question by question; only seeds both ended
import sys
def read(p):
    q, i, end = {}, {}, set()
    for l in open(p, errors="replace"):
        f = l.rstrip("\n").split("\t")
        if f[0] == "Q" and len(f) == 7: q[(f[1], f[2])] = f[3:]
        elif f[0] == "I" and len(f) == 8: i.setdefault((f[1], f[2]), {})[f[3]] = f[4:]
        elif f[0] == "END": end.add(f[1])
    return q, i, end
(a, ia, ea), (b, ib, eb) = read(sys.argv[1]), read(sys.argv[2]); both = ea & eb
ks = sorted((k for k in set(a) | set(b) if k[0] in both), key=lambda k: (int(k[0]), int(k[1])))
bad = [k for k in ks if k in a and k in b and a[k] != b[k]]; gone = [k for k in ks if (k in a) != (k in b)]; n = m = 0; inst = {}
for k in ks:
    for t, x in ia.get(k, {}).items():
        n += 1; y = ib.get(k, {}).get(t)
        if y is not None:
            m += 1
            if x != y: inst.setdefault(k[0], []).append((k, t, x, y))
print("seeds", len(both), "(ended on one side only:", len(ea ^ eb), ") questions", len(ks), "accepted", sum(k in a and a[k][2] == "true" for k in ks), "asked on one side only", len(gone), "kept", n, "compared", m, "VERDICT", len(bad), "INSTANCE", sum(map(len, inst.values())), "in seeds", sorted(inst, key=int))
for k in bad: print("VERDICT", k, a[k], b.get(k))
for s in inst:
    for k, t, x, y in inst[s][:3]: print("INSTANCE", k, a[k][:2], t, "\n    keep ", x, "\n    never", y)
