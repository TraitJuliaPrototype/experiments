#!/usr/bin/env python3
# The data of the session: a drug's concentration in the blood after one dose, by dose group.
#   python3 gendata.py data/
# visit1.csv, visit2.csv: 1,000 and 800 rows of group (string), hour (integer), conc (a number, some cells missing).
# wrong.csv: the same without `conc`: its column is called `concentration` and holds text ("4.1 mg/L").
import random, math, sys, os
out = sys.argv[1]
def write(name, n, seed, pars, header="group,hour,conc", cell=lambda c: f"{c:.4f}", gaps=0.04):
    r = random.Random(seed)
    with open(os.path.join(out, name), "w") as f:
        f.write(header + "\n")
        for _ in range(n):
            g = r.choice(list(pars)); c0, k = pars[g]
            h = r.randrange(0, 25)
            c = c0 * math.exp(-k * h) * math.exp(r.gauss(0, 0.12))
            f.write(f"{g},{h},{'' if r.random() < gaps else cell(c)}\n")
write("visit1.csv", 1000, 1, {"low": (2.1, 0.09), "medium": (5.2, 0.13), "high": (9.8, 0.17)})
write("visit2.csv", 800, 2, {"low": (2.4, 0.08), "medium": (4.7, 0.15), "high": (11.0, 0.14)})
write("wrong.csv", 300, 3, {"low": (2.1, 0.09), "high": (9.8, 0.17)}, header="group,hour,concentration", cell=lambda c: f"{c:.1f} mg/L")
# the right names, a wrong type: hours written as text
r = random.Random(4)
with open(os.path.join(out, "wrongtype.csv"), "w") as f:
    f.write("group,hour,conc\n")
    for i in range(300):
        f.write(f"{r.choice(['low','high'])},{r.randrange(0,25)}h,{r.random()*5:.4f}\n")
# the same schema, and no cell happens to be missing
write("full.csv", 400, 5, {"low": (2.2, 0.10), "medium": (5.0, 0.14), "high": (10.1, 0.15)}, gaps=0)
