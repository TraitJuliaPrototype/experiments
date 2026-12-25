#!/usr/bin/env python3
"""times.py <arm> <arm…>: medians (ms) of the sessions' inputs over the runs 1 to n, each arm against the first; the whole without its builds."""
import sys, glob, re, os, statistics as st
L = os.path.join(os.path.dirname(os.path.abspath(__file__)), "logs", os.environ.get("SET", "session")); arms = sys.argv[1:]; D = {}
for a in arms:
    for f in sorted(glob.glob(f"{L}/{a}-[1-9].log")):
        tot, seen = 0, {}
        for l in open(f):
            w = l.rstrip("\n").split("\t")
            if len(w) == 4 and re.match(r"^[\d.]+$", w[1]):
                D.setdefault(w[0], {}).setdefault(a, []).append(1000 * float(w[1]))
                if "binary" not in w[0]: tot += 1000 * float(w[1])
            m = re.match(r"(RUN \w+|SIZE) (\d+)( \w+)?", l)
            if m: seen.setdefault((m[1] + (m[3] or "")).strip(), []).append(int(m[2]) / 1000)
        D.setdefault("THE SESSION without its builds", {}).setdefault(a, []).append(tot)
        for k, v in seen.items(): D.setdefault(k, {}).setdefault(a, []).append(st.median(v))
for k, d in D.items():
    if arms[0] not in d: continue
    b = st.median(d[arms[0]]); print(f"{k:45s} {b:9.1f}" + "".join(f"  {st.median(d[a]):9.1f} ({100 * (st.median(d[a]) / b - 1):+5.1f} %)" for a in arms[1:] if a in d) + f"  runs {[len(v) for v in d.values()]}")
