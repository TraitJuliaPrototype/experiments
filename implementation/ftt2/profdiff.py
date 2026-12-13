# FT-T2 (E-591): two flat profiles (profside.jl) per function, the self time (Overhead) and the inclusive count summed
# over a function's lines, and their differences, largest first.   python3 profdiff.py <a.txt> <b.txt> [n]
import sys, re, collections
def read(p):
    inc, own = collections.Counter(), collections.Counter()
    for l in open(p):
        m = re.match(r'\s*(\d+)\s+(\d+)\s+(\S+)\s+(-?\d+)\s+(.*)$', l)
        if not m: continue
        f = re.sub(r'\(.*', '', m.group(5)).strip()[:70]
        inc[f] += int(m.group(1)); own[f] += int(m.group(2))
    return inc, own
(ia, oa), (ib, ob) = read(sys.argv[1]), read(sys.argv[2])
n = int(sys.argv[3]) if len(sys.argv) > 3 else 30
for title, a, b in (("self time (Overhead), b - a", oa, ob), ("inclusive, b - a (summed over lines: recursion counts more than once)", ia, ib)):
    print("==", title)
    d = sorted(set(a) | set(b), key=lambda f: -(b[f] - a[f]))
    for f in d[:n]:
        print(f"{b[f]-a[f]:+7d} {a[f]:8d} {b[f]:8d}  {f}")
