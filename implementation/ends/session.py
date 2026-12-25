# session.py <tsv>: medians by input, base and stage, and the sums a round
import sys, collections, statistics as st
v = collections.defaultdict(lambda: collections.defaultdict(list)); s = collections.defaultdict(lambda: collections.defaultdict(float)); names = []; bad = set()
for l in open(sys.argv[1]):
    i, a, n, sec, _, status = l.rstrip("\n").split("\t")
    if n not in names: names.append(n)
    if n != "exit" and status != "ok": bad.add((a, n, status))
    if n != "exit": v[n][a].append(float(sec)); s["implement" if n.startswith("9 implement") else "own trait" if n.startswith("9") else "session"][(a, i)] += float(sec)
for n in names:
    if n in v: print(f"{n:42s} base {st.median(v[n]['base']):.3f}  stage {st.median(v[n]['stage']):.3f}")
for k, d in s.items():
    b, t = [[x for (a, _), x in sorted(d.items()) if a == w] for w in ("base", "stage")]
    print(f"{k}: median of the rounds' sums: base {st.median(b):.3f} s, stage {st.median(t):.3f} s, {100 * (st.median(t) / st.median(b) - 1):+.1f} %   (base {' '.join(f'{x:.3f}' for x in b)}; stage {' '.join(f'{x:.3f}' for x in t)})")
print("inputs with a status other than ok:", sorted(bad) or "none")
