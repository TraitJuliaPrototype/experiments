# The items of a piece classed by its rules: python3 -I classes.py <piece>. `<piece>/classes.txt`: regular expression <tab> class <tab> cause; the first
# that matches "round|kind|function|method|text" wins. Writes `<piece>/items.tsv`; prints the counts per class and cause, and what no rule matches.
import re, sys, subprocess, collections, os, glob
D = os.path.dirname(os.path.abspath(__file__)); P = sys.argv[1]
rules = [l.rstrip("\n").split("\t") for l in open(f"{D}/{P}/classes.txt") if l.strip() and not l.startswith("#")]
out, C, A = [], collections.Counter(), collections.defaultdict(collections.Counter)
for n in range(1, 11):
    if not os.path.exists(f"{D}/logs/check-{P}-r{n}.log"): break
    r = subprocess.run([sys.executable, "-I", f"{D}/items.py", P, str(n), "-i"], capture_output=True, text=True).stdout
    for l in r.split("\n"):
        if not l.startswith("I\t"): continue
        _, k, kind, fn, meth, line, text = l.split("\t")[:7]
        s = "|".join((k, kind, fn, meth, text)); c = next(((x[1], x[2]) for x in rules if re.search(x[0], s)), ("?", "?"))
        out.append((k, kind, fn, meth, line, *c, text)); C[c[0]] += 1; A[c[0]][c[1]] += 1
        if c[0] == "?": print("UNCLASSED", s)
open(f"{D}/{P}/items.tsv", "w").write("round\tkind\tfunction\tmethod\tline\tclass\tcause\ttext\n" + "\n".join("\t".join(o) for o in out) + "\n")
print(P, "items", len(out), dict(C), "causes", {c: len(a) for c, a in A.items()})
for c in A:
    for k, v in A[c].most_common(): print(f"  {c}\t{v}\t{k}")
