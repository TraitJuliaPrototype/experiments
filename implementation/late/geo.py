# geometric means over the groups of a progs.sh summary: base and late to v1.13.2, late+all to base+all.   python3 geo.py logs/final-sum.log
import math, sys
rows, sec = {}, None
for l in open(sys.argv[1]):
    if l.startswith('=='): sec = l.split()[1]; continue
    f = l.rstrip('\n').split('\t')
    if len(f) < 6 or f[0] == 'program': continue
    try: v = [float(x) for x in f[1:6]]
    except ValueError: continue
    if min(v) <= 0: continue
    w = f[0].split()[-1]; rows.setdefault(sec + (', ' + w if sec in ('small', 'real') and w in ('typed', 'global', 'boxed') else ''), []).append(v)
g = lambda r, i, j: math.exp(sum(math.log(v[i] / v[j]) for v in r) / len(r))
print("programs\tnumber\tbase to v1.13.2\tlate to v1.13.2\tlate+all to base+all")
for k, r in rows.items(): print(f"{k}\t{len(r)}\t{g(r,1,0):.3f}\t{g(r,2,0):.3f}\t{g(r,4,3):.3f}")
