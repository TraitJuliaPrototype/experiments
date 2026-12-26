# the walker's rows as one table: per method (or membership) of a fully typed module, its refused bindings, in which suite, compiled or only inferred, and who calls it.   python3 -I walk_table.py logs/walk
import sys, glob, os, collections
L = sys.argv[1]; T = collections.OrderedDict(); n = collections.Counter(); inst = collections.Counter()
for f in sorted(glob.glob(L + "/*/*.walk.*")):
    suite = os.path.basename(os.path.dirname(f))
    for r in open(f, encoding="utf-8"):
        c = r.rstrip("\n").split("\t")
        if c[0] == "SUM" and len(c) > 3 and c[2].startswith("mode") and c[2] != "mode 0": inst[(suite, c[1])] += int(c[3])
        if c[0] in ("INST", "WIDE", "ANON<:", "ANONopen") and c[2] != "mode 0":
            if c[1] in ("box",): n[(suite, "boxes, allowed")] += 1; continue
            kind = c[0]; key = (kind, c[4].split(".")[0], c[5], c[6], c[7]); who = c[10]
            e = T.setdefault(key, [set(), set(), set(), set()])
            e[0].add(c[8][:60]); e[1].add(suite); e[2].add(c[3]); e[3].add("not by compiled code (a test, a script, a run-time call)" if who == "(dispatched)" else "a test or script" if "Main." in who else "the package")
            n[(suite, kind + " " + c[3])] += 1
for k in sorted(T): e = T[k]; print("\t".join(k), "|", "; ".join(sorted(e[0])), "|", ",".join(sorted(e[1])), "|", ",".join(sorted(e[2])), "|", "; ".join(sorted(e[3])))
print(); [print("rows", *k, v) for k, v in sorted(n.items())]
print(); [print("all", *k, v) for k, v in sorted(inst.items())]
