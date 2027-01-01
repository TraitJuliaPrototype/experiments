#!/usr/bin/env python3
# The count's tables from the walks: count/table.py <walk dir>            (python3 -I)
import sys, glob, os, collections
W = sys.argv[1]
KINDS = ["instances", "not read", "set", "proved", "unused", "unproved", "outside", "any", "no member"]
for suite in ["ports", "comp", "lib", "session"]:
    n = collections.Counter(); rows = collections.Counter(); files = 0; owners = set()
    for f in sorted(glob.glob(f"{W}/{suite}/*.walk.*")):
        files += os.path.getsize(f) > 0
        for l in open(f):
            p = l.rstrip("\n").split("\t")
            if p[0] == "ERROR": print("ERROR", f, p[1][:300])
            if p[0] == "SUM" and len(p) == 5 and p[1] in ("module", "signature"): n[(p[1], p[2], p[3])] += int(p[4]); owners.add((p[1], p[2]))
            if p[0] == "ROW": rows[(tuple(p[1:-1]))] += 1
    print(f"\n## {suite}: {files} processes\n\n| frame | owner | " + " | ".join(KINDS) + " |\n|" + "---|" * (len(KINDS) + 2))
    group = collections.Counter()
    for (fr, ow) in owners:
        big = ow if (ow in ("Julia", "library") or suite != "lib") else "the tests' own"
        for k in KINDS: group[(fr, big, k)] += n[(fr, ow, k)]
    for (fr, big) in sorted({(a, b) for (a, b, _) in group}): print(f"| {fr} | {big} | " + " | ".join(str(group[(fr, big, k)]) for k in KINDS) + " |")
    if len(sys.argv) > 2:
        for r, c in sorted(rows.items()):
            if r[2] not in ("Julia", "library") or r[0] == "outside": print(c, "\t".join(r))
