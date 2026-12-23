# The engine's lines (`src/bounds.jl`) by where they run: at the stand-ins only, at members too, in no run.   python3 -I split.py <cov directory> <bounds.jl> [-v]
# A block is a top-level definition with the comment above it, to the next one's. Its class: `members` where a line of it ran in some run at members.
import sys, glob, re, collections
C, F = sys.argv[1:3]
src = open(F).read().split("\n"); src = src[:-1] if src[-1] == "" else src
def cov(kind):
    hit, seen = set(), set()
    fs = glob.glob(f"{C}/{kind}-*.info")
    for f in fs:
        for l in open(f):
            if l.startswith("DA:"):
                a, b = l[3:].split(",")[:2]; seen.add(int(a))
                if int(b) > 0: hit.add(int(a))
    return hit, seen, len(fs)
B, sb, nb = cov("bound"); M, sm, nm = cov("members")
code = sb | sm
print(f"files: {nb} runs at the bound, {nm} at members; {len(src)} lines, {len(code)} that make code")
print(f"lines that make code: run at members {len(M)} (also at the bound {len(M & B)}, at members only {len(M - B)}); at the bound only {len(B - M)}; in no run {len(code - B - M)}")
# the blocks: a new one starts at a line in column 0 that opens a definition; the comments and docstrings above go with it
opens = re.compile(r"^(function |struct |mutable struct |const |@\w|macro |module |import |using |let |for |if |\w[\w.!]*(\{.*\})?\(|\(|Base\.|CC\.|[A-Z]\w* =)")
starts = []; k = 0; instr = False
pend = None
for i, l in enumerate(src, 1):
    q = l.count('"""')
    if instr:
        if q % 2: instr = False
        continue
    if q % 2: instr = True; pend = pend or i; continue
    if l.startswith("#") or (l.startswith('"') and l.rstrip().endswith('"')): pend = pend or i; continue
    if not l.strip(): pend = None if pend is None else pend; continue
    if opens.match(l): starts.append((pend or i, i)); pend = None
    else: pend = None if not l.startswith((" ", "end", ")", "]")) else pend
blocks = []
for n, (a, d) in enumerate(starts):
    b = (starts[n + 1][0] if n + 1 < len(starts) else len(src) + 1) - 1
    s = set(range(a, b + 1))
    k = "members" if s & M else "bound" if s & B else "norun" if s & code else "nocode"
    blocks.append((k, a, b, src[d - 1][:110], len(s & code), len(s & M), len(s & (B - M))))
T = collections.Counter(); N = collections.Counter()
for b in blocks: T[b[0]] += b[2] - b[1] + 1; N[b[0]] += 1
print("whole blocks (raw lines, comments and blanks with them):", {k: (T[k], N[k]) for k in T}, "before the first", starts[0][0] - 1)
mx = [b for b in blocks if b[0] == "members"]
print("inside the blocks that run at members: code lines run there", sum(b[5] for b in mx), "of", sum(b[4] for b in mx), "; at the bound only", sum(b[6] for b in mx))
if "-v" in sys.argv:
    for b in blocks: print(*b, sep="\t")
