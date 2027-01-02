# One log from the parts of compare.sh: python3 collect-compare.py <folder of a run>
import collections, glob, sys
d = sys.argv[1]; counts = collections.Counter(); small = collections.defaultdict(list)
done = len(glob.glob(d + "/*.done")); outs = glob.glob(d + "/*.out")
for f in outs:
    cur = None
    for l in open(f, errors="replace"):
        l = l.rstrip("\n")
        if cur is not None:
            if l == "END": cur = None
            else: cur.append(l)
        elif l.startswith("COUNT\t"):
            _, n, k = l.split("\t", 2); counts[k] += int(n)
        elif l.startswith("SMALL\t"):
            _, kind, pid, size, how, path = (l.split("\t") + [""])[:6]
            cur = []; small[kind].append((int(size), pid, how, path, cur))
print(open(d + "/head").read().strip()); print(f"{done} of {len(outs)} parts done")
for k, n in sorted(counts.items()):
    if not k.startswith("DIS "): print(f"{n:9}  {k}")
print("\nDISAGREEMENTS, by kind: how often, then the smallest programs")
for k, n in sorted(((k[4:], n) for k, n in counts.items() if k.startswith("DIS ")), key=lambda x: -x[1]):
    print(f"\n== {n}  {k}")
    for size, pid, how, path, text in sorted(small.get(k, []), key=lambda x: x[0]):
        print(f"   -- program {pid}, {how}, steps {path}"); print("\n".join(text))
