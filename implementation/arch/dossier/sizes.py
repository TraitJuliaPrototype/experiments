#!/usr/bin/env python3
"""Added lines of the julia tree against plain v1.13.2, by enclosing top-level definition.
usage: sizes.py <julia tree> [base commit]   -> stdout: added  file  definition  first-line
A line counts for the last definition that starts at column 0 (Julia: also one level of `end`-closed blocks) above it.
Comments and blank lines above a definition count for that definition (a run of them that ends at its first line)."""
import re, subprocess, sys, collections
tree = sys.argv[1]; base = sys.argv[2] if len(sys.argv) > 2 else "45b6d15e34"
def git(*a): return subprocess.run(["git", "-C", tree, *a], capture_output=True, text=True, check=True).stdout
diff = git("diff", "-U0", "--no-color", base, "HEAD", "--", "Compiler/src", "src", "base", "stdlib", "test/trimming")
added = collections.defaultdict(set); f = None
for l in diff.splitlines():
    if l.startswith("+++ "): f = l[6:] if l.startswith("+++ b/") else None
    elif l.startswith("@@") and f:
        m = re.search(r"\+(\d+)(?:,(\d+))?", l); a = int(m[1]); n = int(m[2] or 1)
        added[f].update(range(a, a + n))
jl = re.compile(r"^(?:@\w+(?:\([^)]*\))?\s+)*(?:(?:function|macro|struct|mutable struct|abstract type|const|global)\s+([\w.!⊑⊓]+)|([\w.!]+)\([^=]*\)(?:::[^=]+)?\s*(?:where[^=]*)?=)")
c = re.compile(r"^(?!static_assert|typedef|return|else|if|for|while|#|/|\*|\})(?:[\w\*]+[\s\*]+)+\**(\w+)\s*\(")
cdef = re.compile(r"^(?=[#\w])(?!return|else|goto|case|break|continue)(?:#define\s+(\w+)|(?:typedef )?struct\s+(\w+)|(?:static |extern )?[\w ]+\*?\s+\*?(\w+)(?:\[\w*\])?\s*(?:=|;))")
out = []
for f in added:
    try: L = git("show", "HEAD:" + f).split("\n")
    except subprocess.CalledProcessError: continue
    isj = f.endswith(".jl"); owner = [None] * (len(L) + 2); cur = ("(top)", 1)
    for i, l in enumerate(L, 1):
        name = None
        if isj:
            m = jl.match(l)
            if m: name = m[1] or m[2]
        else:
            m = c.match(l)
            if m and not l.rstrip().endswith(";"): name = m[1]
            else:
                m = cdef.match(l)
                if m: name = m[1] or m[2] or m[3]
        if name:
            cur = (name, i); k = i - 1
            while k >= 1 and (L[k-1].lstrip().startswith(("#", "//", "/*", "*", '"""', "@")) ) and not L[k-1].startswith("#define"): owner[k] = cur; k -= 1
        owner[i] = cur
    n = collections.Counter(owner[i] if i < len(owner) and owner[i] else ("(top)", 1) for i in added[f])
    out += [(k, f, d[0], d[1]) for d, k in n.items()]
for k, f, d, i in sorted(out, key=lambda r: (r[1], -r[0])): print(f"{k}\t{f}\t{d}\t{i}")
