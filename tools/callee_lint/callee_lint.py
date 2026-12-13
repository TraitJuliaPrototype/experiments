#!/usr/bin/env python3
"""callee_lint: a declared callee read as a function's instance (the Opus review of FT-T1, H1).

A declared signature belongs to a callable: a function, or a type called as a constructor (`IteratorSize(T)`, compiler
§6.8). A reader that takes a declared callee by `F.instance` or names its owner by `typeof(f)` crashes or misreads at a
constructor (`Type{IteratorSize}` has no instance; `typeof(IteratorSize)` is `DataType`, whose module is `Core`). The
library's helpers `_callee_object(F)`, `_callee_type(f)` and `_callee_module(f)` read both.

Usage: callee_lint.py <TraitWorld tree> [--all]
Prints each `.instance` and `typeof(f)` in a function of the library that also reads declarations (`_entries`,
`declared`, `DeclaredVerdict`, `_has_declared`), outside the helpers; with --all every occurrence. Exit 1 where any is
found in such a function.
"""
import re, sys, os

HELPERS = {"_callee_object", "_callee_type", "_callee_module", "_entries_at"}
DECL = re.compile(r"_entries\b|\bdeclared\b|DeclaredVerdict|_has_declared|_declared_cheap|_verdict_message")
# the two shapes that fail at a constructor: an instance read with no `isdefined` guard on its line, and an owner or a
# callee type made by `typeof(f)` (`typeof(f).name`, `Tuple{typeof(f), …}` built to meet a declared signature)
HIT = re.compile(r"\.instance\b|typeof\(f\)\.name|Tuple\{typeof\(f\)")
# reviewed occurrences that are no declared callee, each with its reason
ALLOWED = [("operations.jl", "g.instance"),        # a field named `instance` of the report's group, a trait instance
           ("trait.jl", "Tuple{typeof(f), Type{Dynamic{Z}}}")]   # an equation's function, never a constructor
FUN = re.compile(r"^(?:function\s+([A-Za-z_!][\w!]*)|([A-Za-z_!][\w!]*)\(.*\)\s*=)")

def scan(path, show_all):
    hits = []
    lines = open(path, encoding="utf-8").read().split("\n")
    # the functions: from a top-level definition to the next one
    starts = [(i, (FUN.match(l).group(1) or FUN.match(l).group(2))) for i, l in enumerate(lines) if FUN.match(l)]
    starts.append((len(lines), None))
    for (a, name), (b, _) in zip(starts, starts[1:]):
        if name in HELPERS:
            continue
        body = "\n".join(lines[a:b])
        reads = bool(DECL.search(body))
        for k in range(a, b):
            l = lines[k]
            code = l.split("#", 1)[0]
            if not HIT.search(code):
                continue
            # guarded: an `isdefined(…, :instance)` earlier in the function or on the line, or a function's own test
            near = "\n".join(lines[a:k + 1])
            if re.search(r"isdefined\(\w+, :instance\)", near) or "isa Function" in code:
                continue
            if any(f == os.path.basename(path) and pat in code for (f, pat) in ALLOWED):
                continue
            if reads or show_all:
                hits.append((k + 1, name, reads, l.strip()))
    return hits

def main(argv):
    if len(argv) < 2:
        print(__doc__); return 2
    root = os.path.join(argv[1], "src")
    show_all = "--all" in argv
    n = 0
    for f in sorted(os.listdir(root)):
        if not f.endswith(".jl"):
            continue
        for (line, name, reads, text) in scan(os.path.join(root, f), show_all):
            n += reads
            print(f"{f}:{line} in {name}{'' if reads else ' (reads no declaration)'}: {text[:140]}")
    print(f"callee_lint: {n} in functions that read declarations")
    return 1 if n else 0

if __name__ == "__main__":
    sys.exit(main(sys.argv))
