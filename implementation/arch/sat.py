# E-938: the functions of Base (and LinearAlgebra) that the faults name as undeclared at an open value, by package.   python3 -I sat.py
import re
def names(t):
    o = set()
    for l in t.split("\n"):
        if l.startswith("S\t"): continue                       # (a residual is no fault)
        for m in re.finditer(r"undeclared (?:typeof\((\S+?)\)|Type\{([\w.]+))(?=[\s{}])", l): o.add((m[1] or m[2]).replace("Base.", "").replace("Core.", ""))
    return o
t = open("../ne10/logs/cores-c5.log").read(); i = t.index("=== ODECore")
A, B = names(t[:i]), names(t[i:]); C, N = names(open("logs/stat-asis.log").read()), names(open("logs/stat-narrow.log").read())
p = lambda n, X: print(f"{n}: {len(X)}: {' '.join(sorted(X))}")
p("TableCore (first)", A); p("ODECore, new after TableCore", B - A); p("Statistics as it is", C); p("  known from the two cores", C & (A | B)); p("  new", C - A - B)
p("Statistics with the narrow signatures", N); p("  new", N - A - B); p("  new, both copies together", (C | N) - A - B); p("  still undeclared with the narrow signatures and new", N - A - B)
