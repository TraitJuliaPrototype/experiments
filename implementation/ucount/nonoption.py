"""E-1028: over all rows, the methods at a union and those with a union that is not Missing/Nothing beside one type.   python3 -I nonoption.py <rows>"""
import sys, glob, os
STD = set("Base Core Compiler LinearAlgebra Dates Printf Random Logging Unicode".split())
a = {}
for f in glob.glob(os.path.join(sys.argv[1], '*.tsv')):
    for line in open(f):
        new, pkg, mod, name, file, ln, binds, sig = line.rstrip('\n').split('\t')
        if new != 'work': continue
        for b in binds.split('\x1e'):
            v, k, n, nt, t = b.split('\x1f')
            if k in ('option', 'union'):
                key = (pkg in STD, pkg, file, ln); a.setdefault(key, set()).add((k, t))
for std in (True, False):
    ks = [k for k in a if k[0] == std]; o = [k for k in ks if any(x[0] == 'union' for x in a[k])]
    print("Base+stdlib" if std else "packages", len(ks), "lines at a union;", len(o), "with a non-Option union")
    if not std:
        for k in sorted(o): print("  ", k[1], k[3], sorted(t for c, t in a[k] if c == 'union'))
