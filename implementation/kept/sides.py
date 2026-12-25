# sides.py <keep> <never> [<keep> <never>]...: the answers of two processes (sides.jl), question by question: the verdicts that differ, the refused calls, the texts
import sys
def read(p):
    try: rows = [r.split("\x1f") for r in open(p, errors="replace").read().split("\x1e") if r]
    except FileNotFoundError: rows = []
    return {r[0]: r[1:] for r in rows}
n = same = calls = texts = refused = skipped = 0; tk = tn = 0.0; bad = []; other = []; alone = []
for a, b in zip(sys.argv[1::2], sys.argv[2::2]):
    A, B = read(a), read(b)
    alone += [k for k in list(A) + list(B) if (k in A) != (k in B)]
    for k in A:
        if k not in B: continue
        x, y = A[k], B[k]
        if "not asked" in (x[0], y[0]): skipped += 1; (x[0] == y[0]) or alone.append(k); continue
        n += 1; refused += y[0] == "refused"; tk += float(x[3]); tn += float(y[3])
        if x[0] != y[0]: bad.append((k, x, y))
        elif x[1] != y[1]: calls += 1; other.append((k, x, y))
        elif x[2] != y[2]: texts += 1
print(f"questions {n}, refused {refused}; VERDICTS THAT DIFFER {len(bad)}, other refused calls {calls}, another text alone {texts}; not asked {skipped}, asked on one side only {len(alone)}; kept {tk/1000:.1f} s, from nothing {tn/1000:.1f} s")
for k, x, y in bad: print("VERDICT", k, "\n---- kept:", x[0], "\n" + x[2][:1500], "\n---- from nothing:", y[0], "\n" + y[2][:1500])
for k, x, y in other: print("CALLS", k)
for k in alone: print("ONE SIDE", k)
