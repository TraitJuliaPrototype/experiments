# the faults of a log of stat.jl by public method (its line), every reading of it together; -u: the undeclared functions alone
#     python3 -I faults.py logs/stat-<label>.log [-u]
import re, sys, collections
short = lambda s: re.sub(r"TraitWorld\.StandIns\.Opaque_\d+_under_FloatLike", "T°", re.sub(r"TraitWorld\.StandIns\.Opaque_\d+_under_", "°", re.sub(r"TraitWorld\.Opaque\{\d+\}", "°", re.sub(r"TraitWorld(StandIns)?Opaque\d+(\w*?)(TraitWorld)?(?=[^\w])", "", s)))).replace("Main.Statistics.", "").replace("not yet: ", "").replace(" at an open value, its result at the bound", " → bound").replace(" (no declaration states it in the variable's terms)", "").replace("Julia's undeclared ", "UNDECLARED ").replace("no method for some type under the bound", "NOMETHOD").replace("an ambiguity for some type under the bound", "AMBIG")
M = collections.OrderedDict(); cur = None
for l in open(sys.argv[1], errors="replace"):
    f = l.rstrip("\n").split("\t")
    if f[0] == "V": cur = M.setdefault((int(f[1].split(":")[1]), f[3]), dict(v=[], f=collections.OrderedDict())); cur["v"].append(f[2])
    elif f[0] == "F": cur["f"][f[1], f[2].split(":")[-1], short(f[3])] = 1
und = collections.defaultdict(set)
for (line, name), d in sorted(M.items()):
    ok = all(v == "pass" for v in d["v"])
    if "-u" not in sys.argv: print(f"## {line} {name}: {'PASS' if ok else 'no'} ({len(d['v'])} readings)")
    for k, ln, w in d["f"]:
        m = re.match(r"UNDECLARED (?:typeof\((\S+)\)|Type\{([\w.]+))", w)
        if m: und[(m[1] or m[2]).replace("Base.", "").replace("Core.", "")].add(line)
        if "-u" not in sys.argv and not w.startswith("left to dispatch: "): print("  ", k[:9], ln, w[:int(sys.argv[2]) if len(sys.argv) > 2 and sys.argv[2].isdigit() else 200])
print(len(M), "methods;", sum(all(v == "pass" for v in d["v"]) for d in M.values()), "pass in every reading")
print(len(und), "functions undeclared at an open value:", ", ".join(f"{k} ({len(v)})" for k, v in sorted(und.items(), key=lambda x: -len(x[1]))))
