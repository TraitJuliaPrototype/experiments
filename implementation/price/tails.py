# tails.py LOG: per program and arm the least steady time over the runs (ms), the largest, and the ratios to v1.13.2's and the product setting's least
import sys, re, collections
arm, v, first = None, collections.defaultdict(list), collections.defaultdict(list)
for l in open(sys.argv[1]):
    if m := re.match(r"### (\S+) run", l): arm = m[1]
    elif m := re.match(r"(w_\S+)\s+first\s+(\S+) ms\s+steady\s+(\S+) ms", l): v[m[1], arm].append(float(m[3])); first[m[1], arm].append(float(m[2]))
progs = list(dict.fromkeys(p for p, _ in v)); arms = list(dict.fromkeys(a for _, a in v))
print("SUM steady, ms, least (largest) of the runs\t" + "\t".join(arms) + "".join(f"\t{a} / plain" for a in arms[2:]))
r = lambda p, a: min(v[p, a]) / max(min(v[p, "plain"]), 1e-9)
for p in progs: print("SUM " + p[2:] + "\t" + "\t".join(f"{min(v[p, a]):.3f} ({max(v[p, a]):.3f})" for a in arms) + "".join(f"\t{r(p, a):.2f}" if min(v[p, "plain"]) > 0.001 else "\t-" for a in arms[2:]))
for a in arms[2:]: print(f"ABOVE2 {a}: " + ", ".join(p[2:] for p in progs if min(v[p, "plain"]) > 0.001 and r(p, a) > 2))
print("FIRST call, ms, median\t" + "\t".join(arms))
for p in progs: print("FIRST " + p[2:] + "\t" + "\t".join(f"{sorted(first[p, a])[len(first[p, a]) // 2]:.1f}" for a in arms))
