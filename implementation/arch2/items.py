# the check's log of a round, short; and its items (kind, function named, the port's method holding the line)
#     python3 -I items.py <piece> <n> [-i: items new against rounds < n only]   (reads logs/check-<piece>-r<n>.log, git show for the line's method)
import re, sys, subprocess, collections, os
D = os.path.dirname(os.path.abspath(__file__))
def short(s):
    s = re.sub(r"TraitWorld\.StandIns\.Opaque_\d+_under_([A-Z][A-Za-z]*?)(?:TraitWorld\w*)?(?=\W|$)", r"°\1", s)
    s = re.sub(r"TraitWorld\.Opaque(Bits)?\{(\d+)\}", r"°\2", s)
    s = re.sub(r"Main\.(Trait\w+|Tier\w*)\.", "", s)
    s = s.replace("not yet: ", "").replace(" (no declaration states it in the variable's terms)", "").replace("an open value, its result at the bound", "open →")
    s = re.sub(r"undeclared (typeof\(([^)]*)\)|Type\{NamedTuple\{\(:lt,\)\}\})", lambda m: "undeclared " + (m[2] or "NamedTuple"), s)
    return s
def fn(kind, w):                       # the function or test a message names
    for p in (r"undeclared (?:Base\.)?(?:typeof\()?([^\s()]+)", r"Tuple\{typeof\(([^)]*)\)", r"Tuple\{Type\{([^{},]*)", r"((?:Base\.)?[\w!.:]+|[-+*/<>=!]+)\("):
        m = re.search(p, w)
        if m: return re.sub(r"^(Base|Core)\.", "", m[1])[:40]
    return re.sub(r"\W+", " ", w)[:40]
def owner(src, line):                  # the method of the source that holds the line: the nearest definition at or above it
    d = re.compile(r"^(?:Base\.)?(?:@\w+ )*(?:function )?\(?(?:Base\.)?([\w!:.+*/<>=-]+?(?:\{[^()]*\})?)\((.*)$")
    for k in range(line - 1, -1, -1):
        l = src[k]
        if l.startswith((" ", "end", "#", "\"", "using", "export", "@warn")) or not l.strip(): continue
        if l.startswith(("struct", "mutable struct", "@trait", "@implement")): return l.split("{")[0].split(" begin")[0].strip()
        m = d.match(l)
        if m: return m[1].split("{")[0] + "/" + str(len([a for a in re.split(r",(?![^{(]*[})])", m[2].split(")::")[0].split(") =")[0]) if a.strip()]))
    return "?"
def load(piece, n):
    f = f"{D}/logs/check-{piece}-r{n}.log"
    txt = open(f, errors="replace").read()
    rev = re.search(r"^sources (\w+)", txt, re.M)[1]
    srcs = {}
    for name, path in (("trait.jl", f"{piece}/trait.jl"), ("tier.jl", "tier.jl")):
        r = subprocess.run(["git", "-C", D, "show", f"{rev}:./{path}"], capture_output=True, text=True)
        srcs[name] = r.stdout.split("\n")
    V = []; cur = None
    for l in txt.split("\n"):
        t = l.split("\t")
        if t[0] == "MODULE": mod = t[1]; print("#", l) if piece == P and n == N else None
        elif t[0] == "V": cur = dict(mod=mod, at=t[1], v=t[2], name=t[3], sig=short(t[4]), f=[]); V.append(cur)
        elif t[0] == "F":
            file, line = t[2].split(":"); w = short(t[3])
            o = owner(srcs[file], int(line)) if file in srcs else file
            cur["f"].append((t[1], file, int(line), w, (t[1] if t[1] != "notyet" else "notyet:" + re.sub(r"\W+", " ", re.split(r"[:(]| at | typeof|undeclared (?=\S)", w)[0]).strip()[:36], fn(t[1], w), o)))
    return V
if __name__ == "__main__":
    P, N = sys.argv[1], int(sys.argv[2])
    V = load(P, N)
    if "-i" not in sys.argv:
        for v in V:
            print(("PASS " if v["v"] == "pass" else "---- ") + v["at"], v["name"], "(" + v["sig"] + ")")
            for f in v["f"]: print("       ", f[0], f[2], f[3][:int(os.environ.get("W", 230))])
    old = set()
    for k in range(1, N):
        if os.path.exists(f"{D}/logs/check-{P}-r{k}.log"):
            for v in load(P, k): old |= {f[4] for f in v["f"]}
    seen = collections.OrderedDict()
    for v in V:
        for f in v["f"]:
            if f[4] not in old: seen.setdefault(f[4], (f[2], f[3]))
    print("\nNEW ITEMS", len(seen))
    for k, (l, w) in seen.items(): print("I", N, *k, l, w[:200], sep="\t")
