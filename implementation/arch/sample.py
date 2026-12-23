# E-936: checks classes.txt against the corpus, and draws the sample of 60 real rows (seed 20261223), before any run
import os, random, re, collections
H = os.path.dirname(os.path.abspath(__file__)); D = os.path.join(H, "../must-refuse/rows")
cls = {}
for l in open(os.path.join(H, "classes.txt")):
    if l.startswith("#") or not l.strip(): continue
    f, c, why = l.rstrip("\n").split("|"); assert f not in cls, f; cls[f] = (c, why)
want = sorted(f[:-3] for f in os.listdir(D) if not re.search(r"expect *= *:pass", open(os.path.join(D, f)).read()))
assert sorted(cls) == want, (set(cls) ^ set(want))
for f, (c, _) in cls.items():
    if c.startswith("dup:"): assert cls[c[4:]][0] == "real", (f, c)
real = sorted(f for f, (c, _) in cls.items() if c == "real")
print("rows", len(cls), dict(collections.Counter(c.split(":")[0] for c, _ in cls.values())))
s = sorted(random.Random(20261223).sample(real, 60)) if len(real) > 60 else real
print("real", len(real), "families", len({cls[f][1].split(":")[0] for f in real}), "sampled", len(s), "families", len({cls[f][1].split(":")[0] for f in s}))
print("left out:", " ".join(sorted(set(real) - set(s))))
open(os.path.join(H, "sample.txt"), "w").write("\n".join(s) + "\n")
