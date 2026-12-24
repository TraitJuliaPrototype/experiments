#!/usr/bin/env python3
# table.py off|on|plain|python …: per input the median of runs 1 to 3, and what the trace run compiled (from logs/)
import sys, statistics as s, os
H = os.path.dirname(os.path.abspath(__file__)) + "/logs/"
def rd(f): return [l.rstrip("\n").split("\t") for l in open(H + f)][1:]
cols, names = {}, []
for k in sys.argv[1:]:
    p = "python" if k == "python" else "final-" + k
    runs = [rd(f"{p}-{i}.tsv") for i in (1, 2, 3)]
    tr = rd(f"{p}-trace.tsv") if k != "python" else [[r[0], 0, "", ""] for r in runs[0]]
    cols[k] = {r[0]: (s.median(float(x[j][1]) for x in runs), tr[j][2]) for j, r in enumerate(runs[0])}
    for r in runs[0]:
        if r[0] not in names: names.append(r[0])
print("| Input | " + " | ".join(sys.argv[1:]) + " |\n|---|" + "---|" * len(cols))
for n in names:
    if all(v.get(n, (0,))[0] < 0.06 and v.get(n, (0, "0"))[1] in ("", "0") for v in cols.values()): continue
    print(f"| {n} | " + " | ".join("" if n not in v else f"{v[n][0]:.2f} s" + (f" ({v[n][1]})" if v[n][1] not in ("",) else "") for v in cols.values()) + " |")
